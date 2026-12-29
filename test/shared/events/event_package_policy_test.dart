import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // mobile#829: the policy a refund follows, found as the API stamps it.
  group('EventPackage.cancellationPolicyId', () {
    Map<String, dynamic> json(String? own, String? venue, String? service) => {
          'id': 'p1',
          'name': 'Social Night',
          'cancellationPolicyId': own,
          'templateVenues': [
            {
              'id': 'tv1',
              'venue': {'name': 'Sky Hall', 'cancellationPolicyId': venue},
            },
          ],
          'templateServices': [
            {
              'id': 'ts1',
              'service': {'name': 'DJ', 'cancellationPolicyId': service},
            },
          ],
        };

    test("is the package's own first", () {
      final p = EventPackage.fromJson(
        json('pkg', 'ven', 'svc'),
      );
      expect(p.cancellationPolicyId, 'pkg');
    });

    test("is the venue's, then the service's, when the package has none", () {
      expect(
        EventPackage.fromJson(json(null, 'ven', 'svc')).cancellationPolicyId,
        'ven',
      );
      expect(
        EventPackage.fromJson(json(null, null, 'svc')).cancellationPolicyId,
        'svc',
      );
    });

    test('reads only the first venue and the first service', () {
      Map<String, dynamic> row(String key, String? policy) => {
            'id': 't-$key',
            key: {'name': key, 'cancellationPolicyId': policy},
          };
      final second = EventPackage.fromJson({
        'id': 'p1',
        'name': 'Social Night',
        'templateVenues': [row('venue', null), row('venue', 'ven2')],
        'templateServices': [row('service', 'svc')],
      });
      expect(second.cancellationPolicyId, 'svc');
      final none = EventPackage.fromJson({
        'id': 'p1',
        'name': 'Social Night',
        'templateVenues': [row('venue', null), row('venue', 'ven2')],
        'templateServices': [row('service', null), row('service', 'svc2')],
      });
      expect(none.cancellationPolicyId, isNull);
    });

    test('is null when nothing names one', () {
      expect(
        EventPackage.fromJson(json(null, null, null)).cancellationPolicyId,
        isNull,
      );
    });
  });
}
