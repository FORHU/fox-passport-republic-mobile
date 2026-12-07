import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';

/// Every step of a match request (`/v1/match-requests`, mobile#534), for the
/// Citizen who asks, the Event Foxer who answers and the venue's Mayor.
class MatchRequestsRepository {
  MatchRequestsRepository(this._api, this._gateway);

  final ApiService _api;
  final PaymentGateway _gateway;

  static Object? _data(Object? body) => body is Map ? body['data'] : null;

  static List<MatchRequest> _list(Object? body) {
    final rows = _data(body);
    if (rows is! List) return const [];
    final out = <MatchRequest>[];
    for (final row in rows) {
      if (row is! Map) continue;
      try {
        out.add(MatchRequest.fromJson(row.cast<String, dynamic>()));
      } on FormatException {
        // A row the app can't read is left out rather than failing the list.
      }
    }
    return out;
  }

  static MatchRequestDetail _detail(Object? body) {
    final data = _data(body);
    if (data is! Map) throw const FormatException('No match request returned');
    return MatchRequestDetail.fromJson(data.cast<String, dynamic>());
  }

  /// Sends a new request; returns it. Nothing is charged.
  Future<MatchRequest> submit(Map<String, dynamic> body) async {
    final data = _data(await _api.post(ApiEndpoints.matchRequests, body));
    if (data is! Map) throw const FormatException('No match request returned');
    return MatchRequest.fromJson(data.cast<String, dynamic>());
  }

  /// The requests the person sent, newest first.
  Future<List<MatchRequest>> mine() async =>
      _list(await _api.get(ApiEndpoints.matchRequestsMine));

  /// The requests the person must answer, as Event Foxer or as Mayor.
  Future<List<MatchRequest>> inbox() async =>
      _list(await _api.get(ApiEndpoints.matchRequestsInbox));

  Future<MatchRequestDetail> get(String id) async =>
      _detail(await _api.get(ApiEndpoints.matchRequest(id)));

  Future<void> respond(
    String id, {
    required bool asMayor,
    required bool accept,
    String reason = '',
  }) async {
    final trimmed = reason.trim();
    await _api.post(
      asMayor
          ? ApiEndpoints.matchRequestMayorResponse(id)
          : ApiEndpoints.matchRequestFoxerResponse(id),
      {'accept': accept, if (!accept && trimmed.isNotEmpty) 'reason': trimmed},
    );
  }

  Future<void> sendQuote(
    String id, {
    required List<QuoteLineInput> lines,
    String note = '',
  }) async {
    final trimmed = note.trim();
    await _api.post(ApiEndpoints.matchRequestQuote(id), {
      'lines': [for (final l in lines) l.toJson()],
      if (trimmed.isNotEmpty) 'note': trimmed,
    });
  }

  Future<void> acceptQuote(String id) =>
      _api.post(ApiEndpoints.matchRequestQuoteAccept(id), <String, dynamic>{});

  Future<void> declineQuote(String id, {String reason = ''}) {
    final trimmed = reason.trim();
    return _api.post(ApiEndpoints.matchRequestQuoteDecline(id), {
      if (trimmed.isNotEmpty) 'reason': trimmed,
    });
  }

  Future<void> cancel(String id) =>
      _api.post(ApiEndpoints.matchRequestCancel(id), <String, dynamic>{});

  /// Books the accepted request and takes the payment.
  ///
  /// The API makes the event and booking and a payment intent for what is
  /// due; the card sheet takes it; `/bookings/:id/confirm` hands the intent
  /// id back, which the API checks with Stripe before it settles the booking
  /// (api#587). Nothing due: no card, and the booking already exists.
  ///
  /// Throws [PaymentsUnavailable] or [PaymentCancelled] from the gateway.
  Future<void> pay(String id) async {
    final data = _data(await _api.post(ApiEndpoints.matchRequestPay(id), {}));
    if (data is! Map) throw const FormatException('No payment returned');
    final payment = MatchPayment(
      bookingId: '${data['bookingId'] ?? ''}',
      total: data['total'] is num
          ? data['total'] as num
          : num.tryParse('${data['total']}') ?? 0,
      clientSecret: data['clientSecret']?.toString(),
    );
    final secret = payment.clientSecret;
    if (secret == null || secret.isEmpty || payment.total <= 0) return;
    final intentId = await _gateway.pay(
      clientSecret: secret,
      amount: payment.total,
      currency: '',
    );
    await _api.post(ApiEndpoints.bookingConfirm(payment.bookingId), {
      'amount': payment.total,
      'method': 'stripe',
      'transactionId': intentId,
    });
  }

  /// The Citizen's Places, for an own-idea request.
  Future<List<MyPlace>> myPlaces() async {
    final rows = _data(await _api.get(ApiEndpoints.placesMine));
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (MyPlace.tryParse(row) case final p?) p,
    ];
  }

  /// The Event Foxer's own services and gear that can be quoted now. The API
  /// checks again when the quotation is sent.
  Future<List<QuotableListing>> quotableListings(String ownerId) async {
    Future<List<QuotableListing>> read(String path, String key, String kind) =>
        _api.get(path, query: {'ownerId': ownerId, 'limit': 50}).then((body) {
          final rows = body is Map ? body[key] ?? body['data'] : body;
          if (rows is! List) return const <QuotableListing>[];
          return [
            for (final row in rows)
              if (row is Map &&
                  row['id'] != null &&
                  row['status'] == 'available')
                QuotableListing(
                  kind: kind,
                  id: '${row['id']}',
                  name: '${row['name'] ?? ''}',
                  price: row['price'] is num
                      ? row['price'] as num
                      : num.tryParse('${row['price']}') ?? 0,
                ),
          ];
        });
    final lists = await Future.wait([
      read(ApiEndpoints.services, 'services', 'service'),
      read(ApiEndpoints.assets, 'assets', 'asset'),
    ]);
    return [...lists[0], ...lists[1]];
  }
}

final matchRequestsRepositoryProvider = Provider<MatchRequestsRepository>(
  (ref) => MatchRequestsRepository(
    ref.watch(apiServiceProvider),
    ref.watch(paymentGatewayProvider),
  ),
);

/// The match requests the person sent, newest first.
final FutureProvider<List<MatchRequest>> myMatchRequestsV2Provider =
    FutureProvider.autoDispose<List<MatchRequest>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(matchRequestsRepositoryProvider).mine();
});

/// The match requests the person must answer, as Event Foxer or Mayor.
final FutureProvider<List<MatchRequest>> matchRequestInboxProvider =
    FutureProvider.autoDispose<List<MatchRequest>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(matchRequestsRepositoryProvider).inbox();
});

/// One request with its history and quotations.
// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final matchRequestDetailProvider =
    FutureProvider.autoDispose.family<MatchRequestDetail, String>(
  (ref, id) {
    ref.watch(currentUserIdProvider);
    return ref.watch(matchRequestsRepositoryProvider).get(id);
  },
);

/// The signed-in Citizen's Places.
final FutureProvider<List<MyPlace>> myPlacesProvider =
    FutureProvider.autoDispose<List<MyPlace>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(matchRequestsRepositoryProvider).myPlaces();
});

/// The signed-in Event Foxer's own services and gear that can be quoted.
final FutureProvider<List<QuotableListing>> quotableListingsProvider =
    FutureProvider.autoDispose<List<QuotableListing>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const <QuotableListing>[];
  return ref.watch(matchRequestsRepositoryProvider).quotableListings(userId);
});

/// After any step: the lists and this request are read again.
void refreshMatchRequests(WidgetRef ref, String id) {
  ref
    ..invalidate(myMatchRequestsV2Provider)
    ..invalidate(matchRequestInboxProvider)
    ..invalidate(matchRequestDetailProvider(id));
}
