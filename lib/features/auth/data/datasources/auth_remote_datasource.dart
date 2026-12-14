import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/data/models/user_model.dart';

/// Talks to the remote API. Knows nothing about storage or UI.
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<void> register(
    String email,
    String password, {
    String? name,
    String? username,
    String? countryCode,
    String roleName,
  });
  Future<void> logout();
  Future<UserModel> checkAuth(String token);
  Future<UserModel> loginWithSocialCode(String code);
  Future<void> verifyEmail(String email, String otpCode);
  Future<void> resendVerificationOtp(String email);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String email, String otpCode, String newPassword);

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
  Future<void> register(
    String email,
    String password, {
    String? name,
    String? username,
    String? countryCode,
    String roleName = 'CITIZEN',
  }) async {
    final computedName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : email.split('@').first;
    // The web sign-up form asks for a username; fall back to the email
    // local-part only for callers that don't supply one.
    final computedUsername = (username != null && username.trim().isNotEmpty)
        ? username.trim()
        : email.split('@').first;

    final payload = <String, dynamic>{
      'email': email.trim(),
      'password': password,
      'name': computedName,
      'username': computedUsername,
    };

    await _api.post(ApiEndpoints.register, payload);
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

  /// Browser flow (api#766): the one-time code the API gave the browser,
  /// swapped for the session. Response is `{ token, user }`, which
  /// [UserModel.fromJson] already reads.
  @override
  Future<UserModel> loginWithSocialCode(String code) async {
    final data = await _api.post(ApiEndpoints.socialExchange, {'code': code});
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
}
