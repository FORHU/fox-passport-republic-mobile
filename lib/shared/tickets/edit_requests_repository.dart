import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';

/// The change was refused because it no longer costs what was shown. Nothing
/// was asked for: load the price again and show it.
bool isChangePriceMoved(Object error) =>
    error is ServerException &&
    error.statusCode == 409 &&
    switch (error.body) {
      {'code': 'PRICE_CHANGED'} => true,
      _ => false,
    };

/// Asking the host to change a booking you hold, and the host's answer.
///
/// The kind is `booking` (an event or venue booking), `asset` or `service`.
class EditRequestsRepository {
  EditRequestsRepository(this._api);

  final ApiService _api;

  /// The latest request on [bookingId], or null when there never was one.
  Future<EditRequest?> latest(
    String bookingId, {
    String kind = 'booking',
  }) async {
    final body = await _api.get(
      ApiEndpoints.bookingEditRequests,
      query: {'bookingKind': kind, 'bookingId': bookingId},
    );
    final data = body is Map ? body['data'] : null;
    return data is Map
        ? EditRequest.fromJson(data.cast<String, dynamic>())
        : null;
  }

  /// The booking a change is asked on, as its venue's owner may see it.
  Future<ChangedBooking> booking(String bookingId) async {
    final body = await _api.get(ApiEndpoints.bookingById(bookingId));
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const FormatException('No booking in the response');
    return ChangedBooking.fromJson(data.cast<String, dynamic>());
  }

  static Map<String, Object> _change(
    String bookingId,
    int? guests,
    DateTime? start,
    DateTime? end,
  ) =>
      {
        'bookingKind': 'booking',
        'bookingId': bookingId,
        if (guests != null) 'proposedGuestCount': guests,
        if (start != null) 'proposedStartDate': start.toUtc().toIso8601String(),
        if (end != null) 'proposedEndDate': end.toUtc().toIso8601String(),
      };

  /// What a change would cost, without asking for it. Null from an API that
  /// can't say yet (from before api#851): the price then shows once it is sent.
  Future<BookingChangePrice?> preview(
    String bookingId, {
    int? guests,
    DateTime? start,
    DateTime? end,
  }) async {
    try {
      final body = await _api.post(
        ApiEndpoints.bookingEditRequestPreview,
        _change(bookingId, guests, start, end),
      );
      final price =
          BookingChangePrice.fromJson(body is Map ? body['data'] : null);
      if (price == null) throw const FormatException('No price in response');
      return price;
    } on ServerException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Sends a request. Only what changes is sent; the API prices it and
  /// refuses what a booking cannot take. [quotedDelta] is the difference that
  /// was shown: if it has moved, nothing is sent ([isChangePriceMoved]).
  Future<EditRequest> create(
    String bookingId, {
    int? guests,
    DateTime? start,
    DateTime? end,
    String? reason,
    num? quotedDelta,
  }) async {
    final note = reason?.trim() ?? '';
    final body = await _api.post(ApiEndpoints.bookingEditRequests, {
      ..._change(bookingId, guests, start, end),
      if (quotedDelta != null) 'quotedDelta': quotedDelta,
      if (note.isNotEmpty) 'reason': note,
    });
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const FormatException('No request in the response');
    return EditRequest.fromJson(data.cast<String, dynamic>());
  }

  Future<void> withdraw(String requestId) async {
    await _api.patch(ApiEndpoints.bookingEditRequestWithdraw(requestId));
  }

  /// The host agrees. A dearer change then waits for the citizen to pay the
  /// difference; a cheaper one is refunded.
  Future<void> approve(String requestId) =>
      _api.patch('${ApiEndpoints.bookingEditRequests}/$requestId/approve');

  Future<void> decline(String requestId, String reason) => _api.patch(
        '${ApiEndpoints.bookingEditRequests}/$requestId/decline',
        {if (reason.trim().isNotEmpty) 'declineReason': reason.trim()},
      );

  /// After the citizen paid the difference: the change takes effect.
  Future<void> confirmDeltaPayment(String requestId) => _api.post(
        '${ApiEndpoints.bookingEditRequests}/$requestId/confirm-delta-payment',
      );
}

final editRequestsRepositoryProvider = Provider<EditRequestsRepository>(
  (ref) => EditRequestsRepository(ref.watch(apiServiceProvider)),
);

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final editRequestProvider =
    FutureProvider.autoDispose.family<EditRequest?, String>((ref, bookingId) {
  ref.watch(currentUserIdProvider);
  return ref.watch(editRequestsRepositoryProvider).latest(bookingId);
});

/// The booking a change is asked on, for its venue's owner.
/// The booking a change is asked on, for its venue's owner. Type left inferred.
// ignore: specify_nonobvious_property_types
final changedBookingProvider =
    FutureProvider.autoDispose.family<ChangedBooking, String>((ref, bookingId) {
  ref.watch(currentUserIdProvider);
  return ref.watch(editRequestsRepositoryProvider).booking(bookingId);
});

/// The latest change request on a gear or service booking, keyed by
/// (kind, booking id).
// ignore: specify_nonobvious_property_types
final itemEditRequestProvider = FutureProvider.autoDispose
    .family<EditRequest?, (String, String)>((ref, key) {
  ref.watch(currentUserIdProvider);
  return ref.watch(editRequestsRepositoryProvider).latest(key.$2, kind: key.$1);
});
