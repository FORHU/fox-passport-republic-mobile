import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/public_agreements/public_agreement.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';

/// The venue owner's agreement before an event goes public (api#578): the
/// requests waiting for this person, their answers, and the citizen's view.
class PublicAgreementsRepository {
  PublicAgreementsRepository(this._api);

  final ApiService _api;

  Future<List<AgreementRequest>> mine() async {
    final data = _data(await _api.get(ApiEndpoints.publicAgreements));
    if (data is! List) {
      throw const FormatException('Agreements response is not a list');
    }
    return [
      for (final row in data)
        if (row is Map) AgreementRequest.fromJson(row.cast<String, dynamic>()),
    ];
  }

  Future<void> agree(String id) =>
      _api.post(ApiEndpoints.publicAgreementAct(id, 'agree'));

  Future<void> decline(String id, {String? reason}) => _api.post(
        ApiEndpoints.publicAgreementAct(id, 'decline'),
        {if (reason != null && reason.trim().isNotEmpty) 'reason': reason},
      );

  Future<void> counter(String id, {int? openSpots, String? notes}) =>
      _api.post(ApiEndpoints.publicAgreementAct(id, 'counter'), {
        if (openSpots != null) 'openSpots': openSpots,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      });

  Future<AgreementView> forBooking(String bookingId) async {
    final data = _data(
      await _api.get(ApiEndpoints.publicAgreementOfBooking(bookingId)),
    );
    if (data is! Map) {
      throw const FormatException('Agreement response is not an object');
    }
    return AgreementView.fromJson(data.cast<String, dynamic>());
  }

  Future<void> accept(String bookingId) =>
      _api.post(ApiEndpoints.publicAgreementAccept(bookingId));

  /// The booking's name, date, total and whether it is paid.
  Future<AgreementBooking> booking(String bookingId) async {
    final data = _data(await _api.get(ApiEndpoints.bookingById(bookingId)));
    if (data is! Map) {
      throw const FormatException('Booking response is not an object');
    }
    final event = data['event'];
    final total = data['totalAmount'];
    final status = data['status'];
    final lines = data['venueTransactions'];
    final line = lines is List && lines.isNotEmpty ? lines.first : null;
    final currency = line is Map ? line['currency'] : null;
    return AgreementBooking(
      id: bookingId,
      eventName: event is Map ? '${event['name'] ?? ''}' : '',
      startAt:
          DateTime.tryParse('${data['startAt']}')?.toLocal() ?? DateTime.now(),
      totalAmount: total is num ? total : num.tryParse('$total') ?? 0,
      paid:
          status == 'confirmed' || status == 'active' || status == 'completed',
      currency: currency is String && currency.isNotEmpty ? currency : 'PHP',
    );
  }

  static Object? _data(Object? body) => body is Map ? body['data'] : null;
}

final publicAgreementsRepositoryProvider = Provider<PublicAgreementsRepository>(
  (ref) => PublicAgreementsRepository(ref.watch(apiServiceProvider)),
);

/// Requests waiting for this person's answer; none while public events are
/// off.
final FutureProvider<List<AgreementRequest>> publicRequestsProvider =
    FutureProvider.autoDispose<List<AgreementRequest>>((ref) async {
  ref.watch(currentUserIdProvider);
  if (!ref.watch(publicEventsEnabledProvider)) return const [];
  return ref.watch(publicAgreementsRepositoryProvider).mine();
});

/// Where one booking's agreement stands, with the booking and its open
/// spots, for the citizen who booked.
// The family type has no public name to write; as elsewhere in the app.
// ignore: specify_nonobvious_property_types
final publicAgreementProvider = FutureProvider.autoDispose
    .family<({AgreementView view, AgreementBooking booking}), String>(
  (ref, bookingId) async {
    ref.watch(currentUserIdProvider);
    final repo = ref.watch(publicAgreementsRepositoryProvider);
    final results = await Future.wait<Object>([
      repo.forBooking(bookingId),
      repo.booking(bookingId),
      ref
          .watch(visibilityRepositoryProvider)
          .fetch(bookingId)
          .then<Object>((v) => v, onError: (_) => const EventVisibility()),
    ]);
    final booking = results[1] as AgreementBooking;
    final visibility = results[2] as EventVisibility;
    return (
      view: results[0] as AgreementView,
      booking: AgreementBooking(
        id: booking.id,
        eventName: booking.eventName,
        startAt: booking.startAt,
        totalAmount: booking.totalAmount,
        paid: booking.paid,
        currency: booking.currency,
        openSpots: visibility.openSpots,
      ),
    );
  },
);

/// Answers and changes, with the server's refusal as the message.
class PublicAgreementActions {
  PublicAgreementActions(this._ref);

  final Ref _ref;

  PublicAgreementsRepository get _repo =>
      _ref.read(publicAgreementsRepositoryProvider);

  Future<String?> agree(String id) => _run(() => _repo.agree(id));

  Future<String?> decline(String id, {String? reason}) =>
      _run(() => _repo.decline(id, reason: reason));

  Future<String?> counter(String id, {int? openSpots, String? notes}) =>
      _run(() => _repo.counter(id, openSpots: openSpots, notes: notes));

  Future<String?> accept(String bookingId) =>
      _run(() => _repo.accept(bookingId), bookingId: bookingId);

  /// Books it as private instead: the owners are no longer asked.
  Future<String?> makePrivate(String bookingId) => _run(
        () => _ref
            .read(visibilityRepositoryProvider)
            .save(bookingId, const EventVisibility()),
        bookingId: bookingId,
      );

  /// After a request ran out, asks the venue owner (and the Event Foxer)
  /// again: the API dropped the old terms, and saving a public listing sends
  /// a fresh request with [terms].
  Future<String?> askAgain(String bookingId, EventVisibility terms) => _run(
        () => _ref
            .read(visibilityRepositoryProvider)
            .save(bookingId, terms.copyWith(isPublic: true)),
        bookingId: bookingId,
      );

  /// null when it worked, '' for a general failure, else the server's words.
  Future<String?> _run(
    Future<void> Function() call, {
    String? bookingId,
  }) async {
    try {
      await call();
      return null;
    } on AppException catch (e) {
      return e.message;
    } on Object {
      return '';
    } finally {
      _ref.invalidate(publicRequestsProvider);
      if (bookingId != null) {
        _ref.invalidate(publicAgreementProvider(bookingId));
      }
    }
  }
}

final publicAgreementActionsProvider =
    Provider<PublicAgreementActions>(PublicAgreementActions.new);
