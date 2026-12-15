import 'package:flutter_template/shared/personal_code/personal_code_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('personalCodeFromScan', () {
    const code = 'cccccccccccccccccccccccccccccccc';

    test('reads the code from a personal QR link', () {
      expect(personalCodeFromScan('https://site.test/u/$code'), code);
      expect(personalCodeFromScan(' https://site.test/u/$code/ '), code);
    });

    test('ignores anything that is not a personal QR link', () {
      for (final other in [
        'TKT-123',
        'https://site.test/event/$code',
        'https://site.test/u/not-a-code',
        'https://site.test/u/${code.toUpperCase()}',
        'ftp://site.test/u/$code',
        code,
        '',
      ]) {
        expect(personalCodeFromScan(other), isNull, reason: other);
      }
    });
  });
}
