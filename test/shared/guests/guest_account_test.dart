import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_test/flutter_test.dart';

/// A yes without an account is told apart from one with (api#651).
void main() {
  Guest guest(Map<String, dynamic> extra) => Guest.fromJson({
        'firstName': 'A',
        'lastName': 'B',
        'inviteStatus': 'accepted',
        ...extra,
      });

  test('an explicit null account is a guest who has not signed up', () {
    expect(guest({'userId': null}).hasAccount, isFalse);
  });

  test('an account, or a list that leaves it out, counts as signed up', () {
    expect(guest({'userId': 'u2'}).hasAccount, isTrue);
    expect(guest({}).hasAccount, isTrue);
  });
}
