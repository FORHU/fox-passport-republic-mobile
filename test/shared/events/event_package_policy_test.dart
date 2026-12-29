import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // mobile#829: the policy a refund follows, found as the API stamps it.
  group('EventPackage.cancellationPolicyId', () {
    Map<String, dynamic> json({
      String? own,
      String? venue,
      String? service,
    }) =>
        {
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
        json(own: 'pkg', venue: 'ven', service: 'svc'),
      );
      expect(p.cancellationPolicyId, 'pkg');
    });

    test("is the venue's, then the service's, when the package has none", () {
      expect(
        EventPackage.fromJson(json(venue: 'ven', service: 'svc'))
            .cancellationPolicyId,
        'ven',
      );
      expect(
        EventPackage.fromJson(json(service: 'svc')).cancellationPolicyId,
        'svc',
      );
    });

    test('is null when nothing names one', () {
      expect(EventPackage.fromJson(json()).cancellationPolicyId, isNull);
    });
  });
}
