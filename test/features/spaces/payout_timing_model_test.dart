import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements ApiService {}

void main() {
  test('loads upcoming bookings from the API endpoint', () async {
    final api = _Api();
    when(() => api.get(ApiEndpoints.payoutsUpcoming)).thenAnswer(
      (_) async => {
        'success': true,
        'data': [
          {
            'kind': 'service',
            'bookingId': 'b1',
            'name': 'Photo session',
            'amount': '2500.00',
            'currency': 'PHP',
            'endsAt': '2030-02-03T14:00:00.000Z',
            'eligibleAt': '2030-02-06T14:00:00.000Z',
            'delayReason': 'protection_period',
          },
        ],
      },
    );

    final rows = await SpacesRepository(api, 'u1').upcomingPayouts();

    expect(rows, hasLength(1));
    expect(rows.single.name, 'Photo session');
    expect(rows.single.delayReason, 'protection_period');
    verify(() => api.get(ApiEndpoints.payoutsUpcoming)).called(1);
  });

  test('payout rows read timing and hold fields from the API', () {
    final row = PayoutRow.tryParse({
      'id': 'p1',
      'payoutAmount': '1000',
      'status': 'pending',
      'eligibleAt': '2030-02-03T14:00:00.000Z',
      'delayReason': 'agreement_disputed',
      'onHold': true,
    });

    expect(
      row?.eligibleAt,
      DateTime.utc(2030, 2, 3, 14).toLocal(),
    );
    expect(row?.delayReason, 'agreement_disputed');
    expect(row?.onHold, isTrue);
  });

  test('a converted payout keeps what was sent and the rate (D20)', () {
    final json = {
      'id': 'p1',
      'payoutAmount': '100',
      'currency': 'PHP',
      'status': 'paid',
      'settledAmount': '1.55',
      'settledCurrency': 'USD',
    };

    final sent = PayoutRow.tryParse(json)?.sent;
    expect(sent?.amount, 1.55);
    expect(sent?.currency, 'USD');
    expect(sent?.from, 'PHP');
    expect(sent?.rate, closeTo(64.52, 0.01));
    expect(PayoutRow.tryParse({...json, 'status': 'pending'})?.sent, isNull);
    expect(
      PayoutRow.tryParse(
        {...json, 'settledAmount': null, 'settledCurrency': null},
      )?.sent,
      isNull,
    );
  });

  test('upcoming rows keep the API eligibility and delay unchanged', () {
    final row = UpcomingPayout.tryParse({
      'kind': 'asset',
      'bookingId': 'b1',
      'name': 'Camera',
      'amount': 1000,
      'currency': 'PHP',
      'endsAt': '2030-02-03T14:00:00.000Z',
      'eligibleAt': '2030-02-06T14:00:00.000Z',
      'delayReason': 'protection_period',
    });

    expect(
      row?.eligibleAt,
      DateTime.utc(2030, 2, 6, 14).toLocal(),
    );
    expect(row?.delayReason, 'protection_period');
  });
}
