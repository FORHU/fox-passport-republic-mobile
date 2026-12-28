import 'package:flutter_template/shared/roles/role_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('labels current and historical Event Coordinator applications', () {
    expect(roleTitleFor('eventCoordinator'), 'Event Coordinator');
    expect(roleTitleFor('organizer'), 'Event Coordinator');
  });
}
