import 'package:flutter_template/features/booking/presentation/widgets/event_place_field.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_test/flutter_test.dart';

Ticket _t(String id, DateTime start, DateTime end, {bool sample = false}) =>
    Ticket(
      id: id,
      eventName: 'Party $id',
      startAt: start,
      endAt: end,
      status: 'confirmed',
      isSample: sample,
    );

void main() {
  group('bookingsOnDays (mobile#787)', () {
    final first = DateTime(2027, 1, 10);
    final last = DateTime(2027, 1, 12);

    test('a booking sharing any day counts, by calendar day', () {
      final found = bookingsOnDays(
        [
          _t('late', DateTime(2027, 1, 12, 23), DateTime(2027, 1, 13, 2)),
          _t('long', DateTime(2027, 1, 5), DateTime(2027, 1, 10, 1)),
          _t('before', DateTime(2027, 1, 8), DateTime(2027, 1, 9, 23)),
          _t('after', DateTime(2027, 1, 13), DateTime(2027, 1, 14)),
          _t(
            'demo',
            DateTime(2027, 1, 11),
            DateTime(2027, 1, 11, 5),
            sample: true,
          ),
        ],
        first,
        last,
      );
      // Soonest first; the demo ticket is never offered.
      expect(found.map((t) => t.id), ['long', 'late']);
    });
  });

  group('EventPlace (mobile#787)', () {
    test('a booking without a venue name uses the event name and city', () {
      final p = EventPlace.booking(
        Ticket(
          id: 'b1',
          eventName: 'Ana and Ben',
          startAt: DateTime(2027),
          endAt: DateTime(2027),
          status: 'confirmed',
          city: 'Tagaytay',
        ),
      );
      expect(p.key, 'booking:b1');
      expect(p.location, 'Ana and Ben, Tagaytay');
    });

    test('a saved Place sends its street and city', () {
      final place = MyPlace.tryParse({
        'id': 'p1',
        'name': "Lola's house",
        'city': 'Silang',
        'addressLine': '5 Acacia Street',
      })!;
      expect(place.addressLine, '5 Acacia Street');
      expect(
        EventPlace.place(place).location,
        "Lola's house, 5 Acacia Street, Silang",
      );
      // Without the address (someone else's view) the city is enough.
      expect(
        EventPlace.place(const MyPlace(id: 'p2', name: 'Hall', city: 'Pasig'))
            .location,
        'Hall, Pasig',
      );
    });
  });
}
