import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';

/// Server response to cancelling a standalone item booking.
class ItemBookingCancellationResult {
  const ItemBookingCancellationResult({
    required this.bookingStatus,
    this.refundStatus,
    this.refundAmount,
  });

  factory ItemBookingCancellationResult.fromJson(Map<String, dynamic> json) {
    final booking = json['booking'];
    if (booking is! Map || booking['status'] is! String) {
      throw const FormatException('No cancelled booking in the response');
    }
    final refund = json['refund'];
    if (refund is! Map) {
      return ItemBookingCancellationResult(
        bookingStatus: booking['status'] as String,
      );
    }
    return ItemBookingCancellationResult(
      bookingStatus: booking['status'] as String,
      refundStatus: refund['status'] as String?,
      refundAmount: num.tryParse('${refund['amount']}'),
    );
  }

  final String bookingStatus;
  final String? refundStatus;
  final num? refundAmount;
}

/// Gear and service bookings: the citizen's own, and those on a Supplier's
/// listings, with what each side can do once it is paid.
class ItemBookingsRepository {
  ItemBookingsRepository(this._api);

  final ApiService _api;

  static String _base(String kind) => kind == 'asset'
      ? ApiEndpoints.assetBookings
      : ApiEndpoints.serviceBookings;

  Future<List<ItemBookingRecord>> _list(Map<String, String> query) async {
    final lists = await Future.wait([
      for (final kind in const ['asset', 'service'])
        _api.get(_base(kind), query: query).then((body) {
          final data = body is Map ? body['data'] : body;
          return [
            for (final b in data is List ? data : const [])
              if (b is Map<String, dynamic>)
                ItemBookingRecord.fromJson(kind, b),
          ];
        }),
    ]);
    return [...lists.expand((l) => l)]
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  /// What the citizen booked.
  Future<List<ItemBookingRecord>> mine(String userId) =>
      _list({'userId': userId});

  /// What was booked on the Supplier's listings.
  Future<List<ItemBookingRecord>> received(String ownerId) =>
      _list({'ownerId': ownerId});

  Future<ItemBookingRecord> byId(String kind, String id) async {
    final body = await _api.get('${_base(kind)}/$id');
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const FormatException('No booking in the response');
    return ItemBookingRecord.fromJson(kind, data.cast<String, dynamic>());
  }

  /// The citizen says the gear arrived or the service was done.
  Future<void> confirmArrival(String kind, String id) =>
      _api.patch('${_base(kind)}/$id/confirm-arrival');

  /// The citizen reports a problem or a no-show; admin then looks at it.
  Future<void> reportProblem(String kind, String id, String reason) =>
      _api.patch('${_base(kind)}/$id/dispute', {
        if (reason.trim().isNotEmpty) 'reason': reason.trim(),
      });

  /// The Supplier can't deliver: the citizen gets all their money back.
  Future<void> cancelBySupplier(String kind, String id, String reason) => _api
      .patch('${_base(kind)}/$id/provider-cancel', {'reason': reason.trim()});

  /// Cancels the citizen's own gear or service booking. The API decides the
  /// refund from its saved policy snapshot; the client only presents its
  /// result. Sent once: after a lost answer, read the booking again instead.
  Future<ItemBookingCancellationResult> cancel(String kind, String id) async {
    final body = await _api.deleteOnce('${_base(kind)}/$id');
    final data = body is Map ? (body['data'] ?? body) : null;
    if (data is! Map) {
      throw const FormatException('No cancellation result in the response');
    }
    return ItemBookingCancellationResult.fromJson(data.cast<String, dynamic>());
  }
}

final itemBookingsRepositoryProvider = Provider<ItemBookingsRepository>(
  (ref) => ItemBookingsRepository(ref.watch(apiServiceProvider)),
);

/// The signed-in citizen's gear and service bookings.
final FutureProvider<List<ItemBookingRecord>> myItemBookingsProvider =
    FutureProvider.autoDispose<List<ItemBookingRecord>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const [];
  return ref.watch(itemBookingsRepositoryProvider).mine(userId);
});

/// Bookings on the signed-in Supplier's gear and services.
final FutureProvider<List<ItemBookingRecord>> receivedItemBookingsProvider =
    FutureProvider.autoDispose<List<ItemBookingRecord>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const [];
  return ref.watch(itemBookingsRepositoryProvider).received(userId);
});

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final itemBookingProvider = FutureProvider.autoDispose
    .family<ItemBookingRecord, (String, String)>((ref, key) {
  ref.watch(currentUserIdProvider);
  return ref.watch(itemBookingsRepositoryProvider).byId(key.$1, key.$2);
});
