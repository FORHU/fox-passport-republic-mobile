import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements ApiService {}

void main() {
  late _Api api;
  late ItemBookingsRepository repository;

  setUp(() {
    api = _Api();
    repository = ItemBookingsRepository(api);
  });

  test(
    'mine merges gear and service bookings, ordered by start date',
    () async {
      when(
        () => api.get(ApiEndpoints.assetBookings, query: {'userId': 'citizen'}),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              'id': 'gear-late',
              'userId': 'citizen',
              'startDate': '2030-05-10T00:00:00.000Z',
              'endDate': '2030-05-11T00:00:00.000Z',
              'status': 'confirmed',
              'totalAmount': 10,
              'asset': {'name': 'Late gear', 'ownerId': 'supplier'},
            },
            {
              'id': 'gear-early',
              'userId': 'citizen',
              'startDate': '2030-05-01T00:00:00.000Z',
              'endDate': '2030-05-02T00:00:00.000Z',
              'status': 'confirmed',
              'totalAmount': 10,
              'asset': {'name': 'Early gear', 'ownerId': 'supplier'},
            },
          ],
        },
      );
      when(
        () =>
            api.get(ApiEndpoints.serviceBookings, query: {'userId': 'citizen'}),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              'id': 'service-middle',
              'userId': 'citizen',
              'scheduledDate': '2030-05-05T00:00:00.000Z',
              'status': 'confirmed',
              'totalAmount': 10,
              'service': {'name': 'Middle service', 'ownerId': 'supplier'},
            },
          ],
        },
      );

      final bookings = await repository.mine('citizen');

      expect(bookings.map((booking) => booking.id), [
        'gear-early',
        'service-middle',
        'gear-late',
      ]);
      expect(bookings.map((booking) => booking.kind), [
        'asset',
        'service',
        'asset',
      ]);
    },
  );

  test(
    'cancel calls the kind endpoint and parses server refund outcome',
    () async {
      when(() => api.deleteOnce('${ApiEndpoints.assetBookings}/a1')).thenAnswer(
        (_) async => {
          'data': {
            'booking': {'id': 'a1', 'status': 'cancelled'},
            'refund': {'status': 'failed', 'amount': '50.00'},
          },
        },
      );

      final result = await repository.cancel('asset', 'a1');

      expect(result.bookingStatus, 'cancelled');
      expect(result.refundStatus, 'failed');
      expect(result.refundAmount, 50);
      verify(() => api.deleteOnce('${ApiEndpoints.assetBookings}/a1'))
          .called(1);
    },
  );

  test('cancel preserves cancellation when there is no refund object',
      () async {
    when(() => api.deleteOnce('${ApiEndpoints.serviceBookings}/s1')).thenAnswer(
      (_) async => {
        'data': {
          'booking': {'id': 's1', 'status': 'cancelled'},
          'refund': null,
        },
      },
    );

    final result = await repository.cancel('service', 's1');

    expect(result.bookingStatus, 'cancelled');
    expect(result.refundStatus, isNull);
    expect(result.refundAmount, isNull);
    verify(() => api.deleteOnce('${ApiEndpoints.serviceBookings}/s1'))
        .called(1);
  });
}
