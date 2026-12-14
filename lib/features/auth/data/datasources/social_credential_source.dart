import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

enum SocialProvider { google, facebook }

/// What the browser handed back: a one-time code the API swaps for the
/// session (api#766). The provider's own sign-in ran in the browser, so no
/// token from the provider ever reaches the app.
sealed class SocialCredential {
  const SocialCredential();
}

class SocialCode extends SocialCredential {
  const SocialCode(this.value);
  final String value;
}

/// The user closed the browser or refused at the provider. Not an error
/// worth showing.
class SocialSignInCancelled implements Exception {
  const SocialSignInCancelled();
}

/// The only seam to the browser, so repositories and controllers stay
/// testable without a device. It never talks to the Fox Passport API itself.
abstract class SocialCredentialSource {
  /// Always true now: the phone's browser returns through the app's URL
  /// scheme, Flutter web through its own `auth.html` page.
  bool get isSupported;

  /// Throws [SocialSignInCancelled] on cancel, [UnauthorizedException] when
  /// the account can't be linked, [ServerException] otherwise.
  Future<SocialCredential> obtain(SocialProvider provider);

  /// Nothing is kept on the device: the browser's session is cleared by the
  /// API once the code is issued. Never throws.
  Future<void> signOut();
}

/// Where the browser sign-in starts, for [provider]: the API's
/// `mobile-social/start`, asking to come back to this app's redirect origin.
Uri socialStartUrl(
  AppConfig config,
  SocialProvider provider, {
  String? redirectOrigin,
}) {
  return Uri.parse(
    '${config.baseUrl}/auth/mobile-social/start/${provider.name}',
  ).replace(
    queryParameters: {
      'redirect': redirectOrigin ?? config.socialRedirectOrigin,
    },
  );
}

/// The code in the callback the browser came back with, or the error it
/// carries as the exception to throw.
SocialCredential credentialFromCallback(Uri callback) {
  final code = callback.queryParameters['xc'];
  if (code != null && code.isNotEmpty) return SocialCode(code);
  final error = (callback.queryParameters['error'] ?? '').toLowerCase();
  switch (error) {
    case 'access_denied' || 'user_cancelled_login' || 'user_cancelled':
      throw const SocialSignInCancelled();
    case 'account_not_linked' || 'unable_to_link_account':
      throw const UnauthorizedException('Account not linked');
    case 'not_set_up':
      throw const ServerException('This sign-in is not set up yet.');
    default:
      throw const ServerException('Sign-in failed. Please try again.');
  }
}

class PlatformSocialCredentialSource implements SocialCredentialSource {
  PlatformSocialCredentialSource(this._config);

  final AppConfig _config;

  @override
  bool get isSupported => true;

  @override
  Future<SocialCredential> obtain(SocialProvider provider) async {
    final String callback;
    try {
      // On the web the browser comes back to this site's own `auth.html`,
      // which passes the address to the window that opened it.
      final origin = kIsWeb ? Uri.base.origin : null;
      callback = await FlutterWebAuth2.authenticate(
        url: socialStartUrl(
          _config,
          provider,
          redirectOrigin: origin,
        ).toString(),
        callbackUrlScheme:
            kIsWeb ? Uri.base.scheme : _config.socialRedirectScheme,
      );
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') throw const SocialSignInCancelled();
      throw ServerException(e.message ?? 'Sign-in failed. Please try again.');
    }
    return credentialFromCallback(Uri.parse(callback));
  }

  @override
  Future<void> signOut() async {}
}
