import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/services/cookie_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flutter_template/features/auth/data/datasources/social_credential_source.dart';
import 'package:flutter_template/features/auth/data/models/user_model.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:fpdart/fpdart.dart';

/// The API's message when a Google/Facebook email matches an account whose
/// email isn't verified (Better Auth `requireLocalEmailVerified`).
const _accountNotLinked = 'account not linked';

/// Repository contract (the abstraction the domain layer depends on).
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);

  /// Mails a sign-up code to [email] (api#817).
  Future<Either<Failure, void>> startSignUp(String email);

  /// Checks the code; answers with the token [completeSignUp] takes.
  Future<Either<Failure, String>> verifySignUpEmail(
    String email,
    String otpCode,
  );

  /// Creates the account and keeps its session, as a sign-in does.
  Future<Either<Failure, UserEntity>> completeSignUp({
    required String email,
    required String token,
    required String firstName,
    required String lastName,
    required String password,
    String? middleName,
  });
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, UserEntity>> refreshAuth();

  /// True where the platform can run Google/Facebook sign-in at all.
  bool get isSocialSignInSupported;
  Future<Either<Failure, UserEntity>> loginWithSocial(SocialProvider provider);
  Future<Either<Failure, void>> verifyEmail(String email, String otpCode);
  Future<Either<Failure, void>> resendVerificationOtp(String email);
  Future<Either<Failure, void>> forgotPassword(String email);
  Future<Either<Failure, void>> resetPassword(
    String email,
    String otpCode,
    String newPassword,
  );

  /// Checks the reset code before the new password is asked (mobile#704).
  Future<Either<Failure, void>> checkResetCode(String email, String otpCode);

  /// Whether nobody else uses [username] (api#419).
  Future<Either<Failure, bool>> isUsernameAvailable(String username);

  /// Sets the username and password a Google account lacks (api#419) and
  /// keeps the fresh user, which no longer needs setup.
  Future<Either<Failure, UserEntity>> setUpCredentials({
    String? username,
    String? password,
  });
}

/// Coordinates the remote data source and local token storage. Catches the
/// data layer's typed exceptions and maps them to typed [Failure] values.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remote,
    this._storage, {
    CookieService? cookieService,
    SocialCredentialSource? social,
  })  : _cookieService = cookieService,
        _social = social;

  final AuthRemoteDataSource _remote;
  final StorageService _storage;
  final CookieService? _cookieService;
  final SocialCredentialSource? _social;

  @override
  bool get isSocialSignInSupported => _social?.isSupported ?? false;

  /// Stores tokens and the cached user — shared by every sign-in path.
  Future<void> _persistSession(UserModel user) async {
    await _storage.saveToken(user.token);
    // Save full user model to local cache for instant offline startup.
    await _storage.saveUserModel(user);
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithSocial(
    SocialProvider provider,
  ) async {
    final social = _social;
    if (social == null || !social.isSupported) {
      return const Left(
        ServerFailure('Social sign-in is not available on this platform.'),
      );
    }

    try {
      final credential = await social.obtain(provider);
      final UserModel user;
      try {
        user = switch (credential) {
          SocialToken(:final value) =>
            await _remote.loginWithSocialToken(provider, value),
        };
      } on Object {
        // The API refused this account (or couldn't be reached). Forget it on
        // the device, or the next tap silently picks the same account again.
        await social.signOut();
        rethrow;
      }
      await _persistSession(user);
      // The sign-in payload doesn't say whether the account still needs a
      // username or password (api#419); /profile does.
      final full = await _withProfile(user);
      return Right(full);
    } on SocialSignInCancelled {
      return const Left(SocialSignInCancelledFailure());
    } on UnauthorizedException catch (e) {
      // Better Auth's message (code OAUTH_LINK_ERROR) when the email belongs
      // to an account whose email isn't verified yet.
      if (e.message.trim().toLowerCase() == _accountNotLinked) {
        return const Left(SocialAccountNotLinkedFailure());
      }
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } on Object catch (e) {
      return Left(ServerFailure.unexpected(e));
    }
  }

  /// [user] as /profile describes them now, kept on the device. When that
  /// read fails the sign-in still stands with [user]; the next refresh reads
  /// it again.
  Future<UserModel> _withProfile(UserModel user) async {
    try {
      final profile = (await _remote.checkAuth(user.token)).withToken(
        user.token,
      );
      await _storage.saveUserModel(profile);
      return profile;
    } on AppException {
      return user;
    }
  }

  @override
  Future<Either<Failure, bool>> isUsernameAvailable(String username) async {
    try {
      return Right(await _remote.isUsernameAvailable(username));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } on Object catch (e) {
      return Left(ServerFailure.unexpected(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> setUpCredentials({
    String? username,
    String? password,
  }) async {
    try {
      final token = await _storage.readToken() ?? '';
      final user = (await _remote.setUpCredentials(
        username: username,
        password: password,
      ))
          .withToken(token);
      await _storage.saveUserModel(user);
      return Right(user);
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } on Object catch (e) {
      return Left(ServerFailure.unexpected(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login(
    String email,
    String password,
  ) async {
    try {
      final user = await _remote.login(email, password);
      await _persistSession(user);
      // The sign-in payload leaves out identityVerifiedAt; /profile has it.
      return Right(await _withProfile(user));
    } on UnauthorizedException catch (e) {
      // The API answers 403 for correct credentials on an unverified account.
      if (e.statusCode == 403) return Left(EmailNotVerifiedFailure(e.message));
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } on Object catch (e) {
      return Left(ServerFailure.unexpected(e));
    }
  }

  @override
  Future<Either<Failure, void>> startSignUp(String email) =>
      _guard(() => _remote.startSignUp(email));

  @override
  Future<Either<Failure, String>> verifySignUpEmail(
    String email,
    String otpCode,
  ) =>
      _guardValue(() => _remote.verifySignUpEmail(email, otpCode));

  @override
  Future<Either<Failure, UserEntity>> completeSignUp({
    required String email,
    required String token,
    required String firstName,
    required String lastName,
    required String password,
    String? middleName,
  }) =>
      _guardValue(() async {
        final user = await _remote.completeSignUp(
          email: email,
          token: token,
          firstName: firstName,
          middleName: middleName,
          lastName: lastName,
          password: password,
        );
        await _persistSession(user);
        // The sign-up payload doesn't say the account still needs a
        // username; /profile does, and the router opens account setup.
        return _withProfile(user);
      });

  @override
  Future<Either<Failure, void>> logout() async {
    // Revoke the session server-side and only clear the local session once the
    // server confirms. A network/server failure is surfaced (session kept) so
    // we never sign the user out locally while their session lives on the
    // server. A 401 is the exception: the session is already invalid
    // server-side (interceptor cleared tokens), so we treat it as logged out.
    try {
      await _remote.logout();
    } on UnauthorizedException catch (_) {
      // Session already gone server-side — fall through and clear local state.
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }

    try {
      await _storage.clearSession();
      await _cookieService?.clearCookies();
      // So the next Google/Facebook sign-in asks which account to use.
      await _social?.signOut();
      return const Right(null);
    } on Object catch (e) {
      return Left(CacheFailure('Failed to clear local session: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> verifyEmail(String email, String otpCode) =>
      _guard(() => _remote.verifyEmail(email, otpCode));

  @override
  Future<Either<Failure, void>> resendVerificationOtp(String email) =>
      _guard(() => _remote.resendVerificationOtp(email));

  @override
  Future<Either<Failure, void>> forgotPassword(String email) =>
      _guard(() => _remote.forgotPassword(email));

  @override
  Future<Either<Failure, void>> resetPassword(
    String email,
    String otpCode,
    String newPassword,
  ) =>
      _guard(() => _remote.resetPassword(email, otpCode, newPassword));

  @override
  Future<Either<Failure, void>> checkResetCode(String email, String otpCode) =>
      _guard(() => _remote.checkResetCode(email, otpCode));

  /// Runs a void remote call and maps the data layer's exceptions to Failures.
  Future<Either<Failure, void>> _guard(Future<void> Function() call) =>
      _guardValue(call);

  /// Runs a remote call and maps the data layer's exceptions to Failures.
  Future<Either<Failure, T>> _guardValue<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } on Object catch (e) {
      return Left(ServerFailure.unexpected(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> refreshAuth() async {
    try {
      final token = await _storage.readToken();
      if (token == null || token.isEmpty) {
        return const Left(UnauthorizedFailure('No token found'));
      }
      final user = await _remote.checkAuth(token);
      // Update local cache with fresh background fetch.
      await _storage.saveUserModel(user);
      return Right(user);
    } on UnauthorizedException catch (e) {
      await _storage.clearSession(); // Clear stale tokens.
      await _cookieService?.clearCookies();
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } on Object catch (e) {
      return Left(ServerFailure.unexpected(e));
    }
  }
}
