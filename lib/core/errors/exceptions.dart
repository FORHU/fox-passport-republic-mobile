/// Low-level exceptions thrown by the data layer (ApiService and data sources).
///
/// Repositories catch these and translate them into typed `Failure` values, so
/// exceptions never escape the data layer into controllers or the UI.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// No connectivity, DNS failure, or timeout.
class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

/// The request was rejected for authentication/authorization reasons (401/403).
class UnauthorizedException extends AppException {
  const UnauthorizedException(
    super.message, {
    this.statusCode,
    this.code,
  });

  /// 401 or 403 — the API uses 403 on login for an unverified email.
  final int? statusCode;

  /// The server's error code, such as `VOICE_REQUEST_REQUIRED`, if it sent one.
  final String? code;
}

/// Any other non-success response (4xx/5xx) or an unexpected server error.
class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode, this.body});

  final int? statusCode;

  /// The response body, for the few errors that carry more than a message.
  final Object? body;
}
