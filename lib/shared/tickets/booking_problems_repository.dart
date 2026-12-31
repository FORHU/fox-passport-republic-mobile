import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_template/shared/tickets/booking_problem_report.dart';

class BookingProblemsRepository {
  const BookingProblemsRepository(this._api);

  final ApiService _api;

  Future<List<BookingProblemReport>?> mine(String bookingId) async {
    try {
      final body = await _api.get(ApiEndpoints.bookingProblems(bookingId));
      final data = body is Map ? body['data'] : null;
      if (data is! List) {
        throw const FormatException('No booking reports in the response');
      }
      return [
        for (final row in data)
          if (row is Map)
            BookingProblemReport.fromJson(row.cast<String, dynamic>()),
      ];
    } on ServerException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> report(String bookingId, String details) async {
    await _api.post(ApiEndpoints.bookingProblems(bookingId), {
      'details': details.trim(),
    });
  }
}

final Provider<BookingProblemsRepository> bookingProblemsRepositoryProvider =
    Provider<BookingProblemsRepository>(
  (ref) => BookingProblemsRepository(ref.watch(apiServiceProvider)),
);

// ignore: specify_nonobvious_property_types -- Riverpod family type is verbose.
final bookingProblemsProvider =
    FutureProvider.autoDispose.family<List<BookingProblemReport>?, String>(
  (ref, bookingId) =>
      ref.watch(bookingProblemsRepositoryProvider).mine(bookingId),
);

// ignore: specify_nonobvious_property_types -- autoDispose family type is verbose.
final bookingProblemsRealtimeProvider =
    Provider.autoDispose.family<void, String>((ref, bookingId) {
  final service = ref.watch(realtimeServiceProvider);
  if (service == null) return;
  final subscription = service.events.listen((event) {
    if (event.name == RealtimeEvents.dataInvalidate &&
        event.payload['topic'] == 'bookings') {
      ref.invalidate(bookingProblemsProvider(bookingId));
    }
  });
  ref.onDispose(subscription.cancel);
});
