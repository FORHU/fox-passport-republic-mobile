import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/auth/data/datasources/social_credential_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Uri cb(String query) =>
      Uri.parse('foxpassport://app/auth/google/callback$query');

  group('socialStartUrl', () {
    test('asks the API to start the provider and come back to the app', () {
      final url =
          socialStartUrl(const AppConfig.dev(), SocialProvider.facebook);
      expect(
        url.toString(),
        'http://localhost:6002/api/v1/auth/mobile-social/start/facebook'
        '?redirect=foxpassport%3A%2F%2Fapp',
      );
    });
  });

  group('credentialFromCallback', () {
    test('takes the one-time code', () {
      final c = credentialFromCallback(cb('?xc=abc'));
      expect((c as SocialCode).value, 'abc');
    });

    test('a refusal at the provider is a cancel', () {
      expect(
        () => credentialFromCallback(cb('?error=access_denied')),
        throwsA(isA<SocialSignInCancelled>()),
      );
    });

    test('an account that cannot be linked says so', () {
      expect(
        () => credentialFromCallback(cb('?error=account_not_linked')),
        throwsA(
          isA<UnauthorizedException>().having(
            (e) => e.message.toLowerCase(),
            'message',
            'account not linked',
          ),
        ),
      );
    });

    test('anything else is a failed sign-in', () {
      expect(
        () => credentialFromCallback(cb('?error=no_session')),
        throwsA(isA<ServerException>()),
      );
      expect(
        () => credentialFromCallback(cb('')),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
