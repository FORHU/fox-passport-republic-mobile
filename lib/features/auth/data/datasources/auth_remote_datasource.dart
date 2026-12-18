import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/data/datasources/social_credential_source.dart';
import 'package:flutter_template/features/auth/data/models/user_model.dart';

/// Talks to the remote API. Knows nothing about storage or UI.
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);

  /// Mails a sign-up code to [email]; no account exists yet (api#817).
  Future<void> startSignUp(String email);

  /// Trades the emailed code for the one-time token [completeSignUp] takes.
  Future<String> verifySignUpEmail(String email, String otpCode);

  /// Creates the account, its email verified, and signs in.
  Future<UserModel> completeSignUp({
    required String email,
    required String token,
    required String firstName,
    required String lastName,
    required String password,
    String? middleName,
  });
  Future<void> logout();
  Future<UserModel> checkAuth(String token);
  Future<UserModel> loginWithSocialToken(SocialProvider provider, String token);
  Future<void> verifyEmail(String email, String otpCode);
  Future<void> resendVerificationOtp(String email);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String email, String otpCode, String newPassword);

  /// Checks the emailed reset code without using it up (mobile#704); it is
  /// sent again with the new password.
  Future<void> checkResetCode(String email, String otpCode);

  /// Whether nobody else uses [username] (api#419).
  Future<bool> isUsernameAvailable(String username);

  /// Sets the username and password a Google account lacks; answers with the
  /// fresh profile (api#419).
  Future<UserModel> setUpCredentials({String? username, String? password});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._api);

  final ApiService _api;

  @override
  Future<UserModel> login(String email, String password) async {
    final data = await _api.post(ApiEndpoints.login, {
      'email': email,
      'password': password,
    });
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<void> startSignUp(String email) async {
    await _api.post(ApiEndpoints.signUpStart, {'email': email.trim()});
  }

  @override
  Future<String> verifySignUpEmail(String email, String otpCode) async {
    final data = await _api.post(ApiEndpoints.signUpVerifyEmail, {
      'email': email.trim(),
      'otp': otpCode.trim(),
    });
    final token = data is Map ? data['token'] : null;
    if (token is! String || token.isEmpty) {
      throw const ServerException('The server sent no sign-up token.');
    }
    return token;
  }

  @override
  Future<UserModel> completeSignUp({
    required String email,
    required String token,
    required String firstName,
    required String lastName,
    required String password,
    String? middleName,
  }) async {
    final middle = middleName?.trim() ?? '';
    final data = await _api.post(ApiEndpoints.signUpComplete, {
      'email': email.trim(),
      'token': token,
      'firstName': firstName.trim(),
      if (middle.isNotEmpty) 'middleName': middle,
      'lastName': lastName.trim(),
      'password': password,
    });
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<void> logout() async {
    // Better Auth's sign-out reads the session from the bearer token.
    await _api.post(ApiEndpoints.logout, <String, dynamic>{});
  }

  @override
  Future<UserModel> checkAuth(String token) async {
    final data = await _api.get(ApiEndpoints.me);
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  /// Native flow: a Google ID token / Facebook access token from the SDK,
  /// signed in through Better Auth. Response is `{ token, user }`, which
  /// [UserModel.fromJson] already reads.
  @override
  Future<UserModel> loginWithSocialToken(
    SocialProvider provider,
    String token,
  ) async {
    final data = await _api.post(ApiEndpoints.socialSignIn, {
      'provider': provider.name,
      // Facebook's is an access token, which Better Auth checks with
      // Facebook's debug_token; it reads it from `accessToken`.
      'idToken': {
        'token': token,
        if (provider == SocialProvider.facebook) 'accessToken': token,
      },
    });
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    final body = await _api.get(
      ApiEndpoints.usernameAvailability,
      query: {'username': username},
    );
    final data = body is Map ? body['data'] : null;
    return data is Map && data['available'] == true;
  }

  @override
  Future<UserModel> setUpCredentials({
    String? username,
    String? password,
  }) async {
    final data = await _api.post(ApiEndpoints.credentials, {
      if (username != null) 'username': username,
      if (password != null) ...{
        'password': password,
        // The form already checked the two match; the API asks for both.
        'confirmPassword': password,
      },
    });
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<void> verifyEmail(String email, String otpCode) async {
    await _api.post(ApiEndpoints.verifyEmail, {
      'email': email.trim(),
      'otp': otpCode.trim(),
    });
  }

  @override
  Future<void> resendVerificationOtp(String email) async {
    await _api.post(ApiEndpoints.resendVerificationOtp, {
      'email': email.trim(),
      'type': 'email-verification',
    });
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _api.post(ApiEndpoints.forgotPassword, {'email': email.trim()});
  }

  @override
  Future<void> resetPassword(
    String email,
    String otpCode,
    String newPassword,
  ) async {
    await _api.post(ApiEndpoints.resetPassword, {
      'email': email.trim(),
      'otp': otpCode.trim(),
      'password': newPassword,
    });
  }

  @override
  Future<void> checkResetCode(String email, String otpCode) async {
    await _api.post(ApiEndpoints.checkResetCode, {
      'email': email.trim(),
      'type': 'forget-password',
      'otp': otpCode.trim(),
    });
  }
}
