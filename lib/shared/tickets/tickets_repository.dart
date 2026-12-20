import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/invited_events/invited_events_repository.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_template/shared/tickets/cancel_quote.dart';
import 'package:flutter_template/shared/tickets/event_edit_proposals_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_cache.dart';

/// The signed-in user's bookings, as [Ticket]s.
class TicketsRepository {
  TicketsRepository(this._api, this._userId, [this._cache]);

  final ApiService _api;
  final String? _userId;

  /// Where upcoming tickets are kept for when there is no signal.
  final TicketsCache? _cache;

  /// Upcoming bookings, soonest first. Demo tickets are only shown when
  /// mock mode is explicitly enabled.
  ///
  /// Each answer from the server is saved. With no connection, or while the
  /// server is down, the saved tickets are returned instead (marked with when
  /// they were saved), so a code can still be shown at the door. Any other
  /// failure, such as being signed out, is not hidden.
  Future<List<Ticket>> upcoming() async {
    final List<Ticket> tickets;
    try {
      final body = await _api.get(ApiEndpoints.bookingsUpcoming);
      tickets = _parse(body);
    } on AppException catch (e) {
      final saved = _cannotReach(e) ? _cache?.read() : null;
      if (saved == null) rethrow;
      return saved;
    }
    if (tickets.isEmpty && AppConfig.instance.useMock) {
      return [Ticket.sample()];
    }
    await _cache?.save(tickets);
    return tickets;
  }

  /// The server could not be reached, or is failing: the saved copy is better
  /// than nothing. A refusal (signed out, not allowed) is not.
  static bool _cannotReach(AppException e) =>
      e is NetworkException ||
      (e is ServerException && (e.statusCode ?? 0) >= 500);

  /// Bookings that have ended or been closed out, newest first.
  Future<List<Ticket>> past() async {
    final id = _userId;
    if (id == null) return const [];
    final body = await _api.get(ApiEndpoints.bookingsOfUser(id));
    final now = DateTime.now();
    final tickets = _parse(body)
        .where(
          (t) =>
              t.endAt.isBefore(now) ||
              t.status == 'completed' ||
              t.status == 'cancelled',
        )
        .toList()
      ..sort((a, b) => b.startAt.compareTo(a.startAt));
    return tickets;
  }

  /// What cancelling this booking would return, before anything happens.
  Future<CancelQuote> cancelQuote(String bookingId) async {
    final body = await _api.post(ApiEndpoints.bookingCancelCheck(bookingId));
    final data = body is Map ? (body['data'] ?? body) : null;
    if (data is! Map) throw const FormatException('No quote in the response');
    return CancelQuote.fromJson(data.cast<String, dynamic>());
  }

  /// Cancels the booking; the API starts any refund.
  Future<void> cancel(String bookingId) async {
    await _api.post(ApiEndpoints.bookingCancel(bookingId));
  }

  Future<SupplierWithdrawalPriceReview?> supplierWithdrawalPriceReview(
    String bookingId,
  ) async {
    final body = await _api.get(
      ApiEndpoints.bookingSupplierWithdrawalPriceReview(bookingId),
    );
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    return SupplierWithdrawalPriceReview.fromJson(
      data.cast<String, dynamic>(),
    );
  }

  Future<void> acceptSupplierWithdrawalPriceReview(String bookingId) async {
    await _api.post(
      ApiEndpoints.bookingSupplierWithdrawalPriceReviewAccept(bookingId),
    );
  }

  static List<Ticket> _parse(Object? body) {
    final list = body is Map ? body['data'] : body;
    if (list is! List) return const [];
    return [
      for (final row in list)
        if (row is Map) Ticket.fromBooking(row.cast<String, dynamic>()),
    ];
  }
}

class SupplierWithdrawalPriceReview {
  const SupplierWithdrawalPriceReview({
    required this.previousTotal,
    required this.revisedTotal,
    required this.currency,
    required this.itemName,
  });

  factory SupplierWithdrawalPriceReview.fromJson(Map<String, dynamic> json) =>
      SupplierWithdrawalPriceReview(
        previousTotal: (json['previousTotal'] as num?)?.toDouble() ?? 0,
        revisedTotal: (json['revisedTotal'] as num?)?.toDouble(),
        currency: '${json['currency'] ?? 'PHP'}',
        itemName: '${json['itemName'] ?? 'A package item'}',
      );

  final double previousTotal;
  final double? revisedTotal;
  final String currency;
  final String itemName;
}

final ticketsRepositoryProvider = Provider<TicketsRepository>((ref) {
  final userId = ref.watch(authControllerProvider.select((s) => s.user?.id));
  return TicketsRepository(
    ref.watch(apiServiceProvider),
    userId,
    TicketsCache(ref.watch(storageServiceProvider), userId),
  );
});

final FutureProvider<List<Ticket>> upcomingTicketsProvider =
    FutureProvider.autoDispose<List<Ticket>>(
  (ref) => ref.watch(ticketsRepositoryProvider).upcoming(),
);

final FutureProvider<List<Ticket>> pastTicketsProvider =
    FutureProvider.autoDispose<List<Ticket>>(
  (ref) => ref.watch(ticketsRepositoryProvider).past(),
);

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final cancelQuoteProvider =
    FutureProvider.autoDispose.family<CancelQuote, String>(
  (ref, bookingId) =>
      ref.watch(ticketsRepositoryProvider).cancelQuote(bookingId),
);

// This family type is long; inference keeps the declaration readable.
// ignore: specify_nonobvious_property_types
final supplierWithdrawalPriceReviewProvider =
    FutureProvider.autoDispose.family<SupplierWithdrawalPriceReview?, String>(
  (ref, bookingId) => ref
      .watch(ticketsRepositoryProvider)
      .supplierWithdrawalPriceReview(bookingId),
);

/// Refreshes booking-derived state when the server announces a booking change.
/// In particular, a supplier withdrawal can pause payment while a ticket is
/// already open, so its price-review card must refetch without navigation.
final ticketsRealtimeProvider = Provider<void>((ref) {
  final service = ref.watch(realtimeServiceProvider);
  if (service == null) return;

  final subscription = service.events.listen((event) {
    if (event.name != RealtimeEvents.dataInvalidate ||
        event.payload['topic'] != 'bookings') {
      return;
    }
    ref
      ..invalidate(upcomingTicketsProvider)
      ..invalidate(pastTicketsProvider)
      ..invalidate(invitedEventsProvider)
      ..invalidate(replacementStatusProvider)
      ..invalidate(supplierWithdrawalPriceReviewProvider);
  });
  ref.onDispose(subscription.cancel);
});
