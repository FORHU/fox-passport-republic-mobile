import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _booking({
  Object? snapshot,
  bool includeSnapshot = true,
}) =>
    {
      'id': 'a1',
      'userId': 'citizen',
      'startDate': '2030-05-10T00:00:00.000Z',
      'endDate': '2030-05-11T00:00:00.000Z',
      'status': 'confirmed',
      'totalAmount': 100,
      if (includeSnapshot) 'cancellationPolicySnapshot': snapshot,
      'asset': {
        'name': 'PA system',
        'ownerId': 'supplier',
        'cancellationPolicy': {
          'name': 'Current listing policy',
          'rules': [
            {'hoursBeforeEvent': 12, 'refundPercent': 25},
          ],
        },
      },
    };

void main() {
  test('uses the saved snapshot instead of a changed listing policy', () {
    final booking = ItemBookingRecord.fromJson(
      'asset',
      _booking(
        snapshot: {
          'name': 'Agreed policy',
          'rules': [
            {'hoursBeforeEvent': 48, 'refundPercent': 100},
            {'hoursBeforeEvent': 24, 'refundPercent': 50},
          ],
        },
      ),
    );

    expect(booking.cancellationTerms.hasSnapshot, isTrue);
    expect(booking.cancellationTerms.name, 'Agreed policy');
    expect(
      booking.cancellationTerms.rules
          .map((rule) => (rule.hoursBeforeEvent, rule.refundPercent)),
      <(num, num)>[(48, 100), (24, 50)],
    );
  });

  test('legacy booking without a snapshot falls back to the current listing',
      () {
    final booking = ItemBookingRecord.fromJson(
      'asset',
      _booking(includeSnapshot: false),
    );

    expect(booking.cancellationTerms.hasSnapshot, isFalse);
    expect(booking.cancellationTerms.name, 'Current listing policy');
    expect(booking.cancellationTerms.rules.single.hoursBeforeEvent, 12);
    expect(booking.cancellationTerms.rules.single.refundPercent, 25);
  });

  test('explicit empty snapshot does not fall back to the listing policy', () {
    final booking = ItemBookingRecord.fromJson(
      'asset',
      _booking(snapshot: {'name': null, 'rules': <Map<String, dynamic>>[]}),
    );

    expect(booking.cancellationTerms.hasSnapshot, isTrue);
    expect(booking.cancellationTerms.hasNoPolicy, isTrue);
    expect(booking.cancellationTerms.name, isNull);
  });

  test("adds up a cancellation's refunds, without a change's", () {
    ItemBookingRefund? read(List<Object> refunds) =>
        ItemBookingRecord.fromJson('asset', {
          ..._booking(),
          'refunds': refunds,
        }).refund;
    const change = {
      'status': 'succeeded',
      'amount': '1575.00',
      'editRequestId': 'change-1',
    };

    final done = read([
      {'status': 'succeeded', 'amount': '525.00', 'editRequestId': null},
      {'status': 'succeeded', 'amount': '1575.00', 'editRequestId': null},
      change,
    ]);
    expect(done?.status, 'succeeded');
    expect(done?.amount, 2100);

    final onItsWay = read([
      {'status': 'succeeded', 'amount': '525.00'},
      {'status': 'pending', 'amount': '1575.00'},
    ]);
    expect(onItsWay?.status, 'pending');
    expect(onItsWay?.amount, 2100);
    expect(read([change]), isNull);
  });

  test('tells the failed refund, and none from a list without refunds', () {
    final withRefunds = ItemBookingRecord.fromJson('asset', {
      ..._booking(),
      'refunds': [
        {'status': 'failed', 'amount': '50.00'},
        {'status': 'succeeded', 'amount': '10.00'},
      ],
    });

    expect(withRefunds.refund?.status, 'failed');
    expect(withRefunds.refund?.amount, 50);
    expect(ItemBookingRecord.fromJson('asset', _booking()).refund, isNull);
    expect(
      ItemBookingRecord.fromJson('asset', {
        ..._booking(),
        'refunds': <Object>[],
      }).refund,
      isNull,
    );
  });

  group('what the pass shows (mobile#766)', () {
    test('gear: photo, Provider, pickup city and note', () {
      final booking = ItemBookingRecord.fromJson('asset', {
        ..._booking(),
        'fulfillmentType': 'pickup',
        'deliveryAddress': null,
        'notes': ' Ring the bell ',
        'asset': {
          'name': 'PA system',
          'ownerId': 'supplier',
          'city': 'Tagaytay',
          'images': [
            {'url': 'https://example.com/pa.jpg'},
            {'url': 'https://example.com/pa-2.jpg'},
          ],
          'owner': {'id': 'supplier', 'name': 'Sound Co'},
        },
      });
      expect(booking.photoUrl, 'https://example.com/pa.jpg');
      expect(booking.ownerName, 'Sound Co');
      expect(booking.delivery, isFalse);
      expect(booking.place, 'Tagaytay');
      expect(booking.note, 'Ring the bell');
    });

    test('delivered gear shows the delivery address', () {
      final booking = ItemBookingRecord.fromJson('asset', {
        ..._booking(),
        'fulfillmentType': 'delivery',
        'deliveryAddress': '12 Mabini St, Silang',
      });
      expect(booking.delivery, isTrue);
      expect(booking.place, '12 Mabini St, Silang');
    });

    test('a service happens at its location', () {
      final booking = ItemBookingRecord.fromJson('service', {
        'id': 's1',
        'userId': 'citizen',
        'scheduledDate': '2030-05-10T00:00:00.000Z',
        'status': 'confirmed',
        'totalAmount': 100,
        'location': 'Casa Verde, Tagaytay',
        'service': {'name': 'Host & DJ', 'ownerId': 'dj', 'images': <Object>[]},
      });
      expect(booking.place, 'Casa Verde, Tagaytay');
      expect(booking.delivery, isFalse);
      expect(booking.photoUrl, isNull);
      expect(booking.ownerName, isNull);
      expect(booking.note, isNull);
    });
  });
}
