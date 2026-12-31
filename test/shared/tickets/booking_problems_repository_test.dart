import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/shared/tickets/booking_problems_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements ApiService {}

void main() {
  late _Api api;
  late BookingProblemsRepository repository;

  setUp(() {
    api = _Api();
    repository = BookingProblemsRepository(api);
  });

  test('loads the booker reports and their answers', () async {
    when(() => api.get('/bookings/booking-1/problems')).thenAnswer(
      (_) async => {
        'data': [
          {
            'id': 'problem-1',
            'details': 'The venue was closed.',
            'status': 'dismissed',
            'decision': 'The venue was open at the agreed time.',
            'createdAt': '2026-12-29T10:00:00.000Z',
          },
        ],
      },
    );

    final reports = await repository.mine('booking-1');

    expect(reports, hasLength(1));
    expect(reports!.single.status, 'dismissed');
    expect(reports.single.decision, 'The venue was open at the agreed time.');
  });

  test('returns null when the API says the booking is not available', () async {
    when(
      () => api.get(ApiEndpoints.bookingProblems('booking-1')),
    ).thenThrow(const ServerException('Booking not found.', statusCode: 404));

    expect(await repository.mine('booking-1'), isNull);
  });

  test(
    'sends trimmed report details to the booking problems endpoint',
    () async {
      when(
        () => api.post(ApiEndpoints.bookingProblems('booking-1'), {
          'details': 'The venue was closed.',
        }),
      ).thenAnswer((_) async => {'success': true});

      await repository.report('booking-1', '  The venue was closed.  ');

      verify(
        () => api.post(ApiEndpoints.bookingProblems('booking-1'), {
          'details': 'The venue was closed.',
        }),
      ).called(1);
    },
  );
}
