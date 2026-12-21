import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/errors/failure.dart' as shared_errors;
import 'package:flutter_template/core/services/adapter_config/adapter_config.dart';
import 'package:flutter_template/core/services/cookie_service.dart';
import 'package:flutter_template/core/services/interceptors/auth_interceptor.dart';
import 'package:flutter_template/core/services/interceptors/mock_interceptor.dart';
import 'package:flutter_template/core/services/interceptors/redacting_log_interceptor.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/logger.dart';

/// Thin, typed wrapper around [Dio]. Every network call in the app goes through
/// here. Methods return decoded JSON and throw [AppException] subtypes on
/// failure — repositories translate those into `Failure` values.
///
/// Point it at your backend by setting `BASE_URL` (see `.env.*`).
class ApiService {
  ApiService({
    required StorageService storage,
    CookieService? cookieService,
    void Function()? onUnauthenticated,
    Dio? dio,
  }) : client = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.instance.baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                sendTimeout: const Duration(seconds: 10),
                contentType: Headers.jsonContentType,
              ),
            ) {
    // 0. On web the browser keeps the cookies (and sends `Origin`). Native
    //    sends no cookies: the session travels as `Authorization: Bearer`
    //    (AuthInterceptor). Replaying Better Auth's session cookie from a
    //    native jar, which sends no `Origin`, made its CSRF check refuse
    //    every auth POST with 403 "Missing or null Origin" (mobile#284).
    configureWebCredentials(client);

    if (AppConfig.instance.useMock) {
      client.interceptors.add(MockInterceptor(readToken: storage.readToken));
    }

    // 1. Attach the session token; a 401 ends the session.
    client.interceptors.add(
      AuthInterceptor(
        storage,
        cookieService: cookieService,
        onUnauthenticated: onUnauthenticated,
      ),
    );

    // 2. Retry transient failures on unstable networks
    //    (skip 4xx client errors).
    client.interceptors.add(
      RetryInterceptor(
        dio: client,
        logPrint: appLogger.w,
        retryEvaluator: (error, attempt) {
          final status = error.response?.statusCode;
          if (status != null && status >= 400 && status < 500) {
            return false;
          }
          return error.type != DioExceptionType.cancel &&
              error.type != DioExceptionType.badResponse;
        },
        retryDelays: const [
          Duration(seconds: 1),
          Duration(seconds: 2),
          Duration(seconds: 3),
        ],
      ),
    );

    // 3. Request/response logging (dev only), with secrets redacted.
    if (AppConfig.instance.enableLogging) {
      client.interceptors.add(RedactingLogInterceptor(appLogger.d));
    }
  }

  /// Exposed so interceptors/tests can configure or replace the client.
  final Dio client;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => client.get<dynamic>(path, queryParameters: query));

  Future<dynamic> post(String path, [Object? body]) =>
      _send(() => client.post<dynamic>(path, data: body));

  /// A POST the server does only once for [key], however often it arrives
  /// (the retry below sends it again after a timeout).
  Future<dynamic> postOnce(String path, String key, [Object? body]) => _send(
        () => client.post<dynamic>(
          path,
          data: body,
          options: Options(headers: {'Idempotency-Key': key}),
        ),
      );

  /// Sends a file. A video takes far longer than the ten seconds an ordinary
  /// call is given, so it gets [timeout] to send and to be answered, and
  /// [onProgress] hears how much has gone.
  Future<dynamic> upload(
    String path,
    FormData form, {
    Duration timeout = const Duration(minutes: 10),
    void Function(int sent, int total)? onProgress,
  }) =>
      _send(
        () => client.post<dynamic>(
          path,
          data: form,
          options: Options(sendTimeout: timeout, receiveTimeout: timeout),
          onSendProgress: onProgress,
        ),
      );

  Future<dynamic> put(String path, [Object? body]) =>
      _send(() => client.put<dynamic>(path, data: body));

  Future<dynamic> patch(String path, [Object? body]) =>
      _send(() => client.patch<dynamic>(path, data: body));

  Future<dynamic> delete(String path, [Object? body]) =>
      _send(() => client.delete<dynamic>(path, data: body));

  /// A DELETE sent at most once. After a timeout the server may already have
  /// done it, and the retry's refusal would hide the real answer.
  Future<dynamic> deleteOnce(String path) => _send(
        () => client.delete<dynamic>(
          path,
          options: Options()..disableRetry = true,
        ),
      );

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// Normalizes Dio's transport-level errors into the app's typed exceptions.
  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401 || status == 403) {
      return UnauthorizedException(
        _messageFrom(e) ?? 'Unauthorized access',
        statusCode: status,
        code: switch (e.response?.data) {
          {'code': final String code} => code,
          _ => null,
        },
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return ServerException(
          // A 5xx is the server's own failure: whatever its body says is for
          // developers, so people get a plain sentence. A 4xx keeps the
          // server's message, which is written to be read ("User already
          // exists").
          status != null && status >= 500
              ? serverErrorMessage
              : _messageFrom(e) ?? serverErrorMessage,
          statusCode: status,
          body: e.response?.data,
        );
    }
  }

  /// What a person sees when a request failed on the server's side, or failed
  /// without the server saying why.
  static const String serverErrorMessage = shared_errors.serverErrorMessage;

  /// Pulls a human-readable message from a `{ "message": "..." }` error body.
  /// Null when there is none. Never Dio's own message: it is a paragraph about
  /// `validateStatus` and MDN for developers, and it was reaching screens.
  String? _messageFrom(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      final message = (data['message'] as String).trim();
      if (message.isNotEmpty) return message;
    }
    return null;
  }
}
