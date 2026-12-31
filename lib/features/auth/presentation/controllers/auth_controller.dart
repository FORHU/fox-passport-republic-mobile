import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/cookie_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flutter_template/features/auth/data/datasources/consent_remote_datasource.dart';
import 'package:flutter_template/features/auth/data/datasources/social_credential_source.dart';
import 'package:flutter_template/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/domain/usecases/login_usecase.dart';
import 'package:flutter_template/features/auth/domain/usecases/refresh_auth_usecase.dart';
import 'package:fpdart/fpdart.dart';

// --- Dependency wiring (Riverpod providers) ---

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(
    storage: ref.watch(storageServiceProvider),
    cookieService: ref.watch(cookieServiceProvider),
    onUnauthenticated: () {
      unawaited(ref.read(authControllerProvider.notifier).onUnauthenticated());
    },
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = AuthRemoteDataSourceImpl(ref.watch(apiServiceProvider));
  return AuthRepositoryImpl(
    remote,
    ref.watch(storageServiceProvider),
    cookieService: ref.watch(cookieServiceProvider),
    social: PlatformSocialCredentialSource(AppConfig.instance),
  );
});

final consentRemoteDataSourceProvider = Provider<ConsentRemoteDataSource>(
  (ref) => ConsentRemoteDataSource(ref.watch(apiServiceProvider)),
);

/// Whether to render the Google / Facebook buttons at all.
final socialSignInSupportedProvider = Provider<bool>(
  (ref) => ref.watch(authRepositoryProvider).isSocialSignInSupported,
);

final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);

final refreshAuthUseCaseProvider = Provider<RefreshAuthUseCase>(
  (ref) => RefreshAuthUseCase(ref.watch(authRepositoryProvider)),
);

// --- State ---

class AuthState extends Equatable {
  const AuthState({
    this.isLoading = false,
    this.user,
    this.error,
    this.pendingVerificationEmail,
    this.socialAccountNotLinked = false,
  });

  final bool isLoading;
  final UserEntity? user;
  final String? error;

  /// Set after sign-up, or after a login refused for an unverified email, so
  /// the OTP screen knows which account to verify.
  final String? pendingVerificationEmail;

  /// The last Google/Facebook sign-in matched an account whose email isn't
  /// verified; the UI explains how to verify instead of showing [error].
  /// Like [error], cleared by the next state change.
  final bool socialAccountNotLinked;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    bool? isLoading,
    UserEntity? user,
    String? error,
    String? pendingVerificationEmail,
  }) =>
      AuthState(
        isLoading: isLoading ?? this.isLoading,
        user: user ?? this.user,
        // Intentionally not `error ?? this.error`: passing null clears it.
        error: error,
        pendingVerificationEmail:
            pendingVerificationEmail ?? this.pendingVerificationEmail,
      );

  @override
  List<Object?> get props => [
        isLoading,
        user,
        error,
        pendingVerificationEmail,
        socialAccountNotLinked,
      ];
}

// --- Controller ---

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Hydrate state from local cache (instant startup, no flicker).
    final cachedUser = ref.read(storageServiceProvider).readUserModel();
    if (cachedUser != null) {
      // Background refresh to re-validate the cached user. The launch
      // animation waits for it (mobile#684).
      _startupCheck = Future.microtask(refreshAuth);
    } else {
      _startupCheck = Future.value();
    }
    return AuthState(user: cachedUser);
  }

  Future<Failure?> _startupCheck = Future.value();

  /// The check of the saved session made when the app opens: null once it is
  /// done (signed in or out), or a [NetworkFailure] when the server could
  /// not be reached.
  Future<Failure?> get startupCheck => _startupCheck;

  /// Checks the saved session again, after the launch screen's Try again.
  Future<Failure?> retryStartupCheck() => _startupCheck = refreshAuth();

  /// Called by the ApiService interceptor when a 401 cannot be recovered.
  Future<void> onUnauthenticated() async {
    await ref.read(storageServiceProvider).clearSession();
    state = const AuthState();
  }

  /// The profile step is answered once per account, not once per device: a
  /// profile with a city was set up already (here or on another device or
  /// browser), so the router must not send that user back to it.
  Future<void> _markProfileSetUp() async {
    final storage = ref.read(storageServiceProvider);
    if (storage.onboardingSeen) return;
    try {
      final body = await ref.read(apiServiceProvider).get(ApiEndpoints.profile);
      final data = body is Map ? (body['data'] ?? body) : null;
      final city = data is Map ? data['city'] : null;
      if (city is String && city.trim().isNotEmpty) {
        await storage.setOnboardingSeen();
      }
    } on Object {
      // Offline or refused: the local flag decides, as before.
    }
  }

  /// Silent background re-validation of the stored token. Returns a
  /// [NetworkFailure] when the server could not be reached, and null
  /// otherwise.
  Future<Failure?> refreshAuth() async {
    final result = await ref.read(refreshAuthUseCaseProvider).execute();
    if (result.isRight()) await _markProfileSetUp();
    return result.fold(
      (failure) {
        // Offline is not signed out: the cached user stays, and the launch
        // screen offers Try again (mobile#684).
        if (failure is NetworkFailure) return failure;
        // Otherwise (e.g. token expired), sign out silently.
        state = const AuthState();
        return null;
      },
      (user) {
        state = AuthState(user: user);
        return null;
      },
    );
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true);

    final result = await ref.read(loginUseCaseProvider)(email, password);
    // Before the signed-in state reaches the router, so it can skip the
    // profile step for an account that has one.
    if (result.isRight()) await _markProfileSetUp();

    return result.fold(
      (failure) {
        state = AuthState(
          error: failure.message,
          pendingVerificationEmail:
              failure is EmailNotVerifiedFailure ? email.trim() : null,
        );
        return false;
      },
      (user) {
        state = AuthState(user: user);
        return true;
      },
    );
  }

  /// Google / Facebook sign-in. A user dismissing the provider's UI returns
  /// false with no error set, so the form stays quiet.
  Future<bool> loginWithSocial(SocialProvider provider) async {
    state = state.copyWith(isLoading: true);

    final result =
        await ref.read(authRepositoryProvider).loginWithSocial(provider);
    if (result.isRight()) await _markProfileSetUp();

    return result.fold(
      (failure) {
        state = AuthState(
          error:
              failure is SocialSignInCancelledFailure ? null : failure.message,
          socialAccountNotLinked: failure is SocialAccountNotLinkedFailure,
        );
        return false;
      },
      (user) {
        state = AuthState(user: user);
        return true;
      },
    );
  }

  /// Sign-up step 1 (api#817): mails a code to [email]. No account exists
  /// until [completeSignUp]. Also sends a new code.
  Future<bool> startSignUp(String email) => _run(
        () => ref.read(authRepositoryProvider).startSignUp(email.trim()),
      );

  /// Sign-up step 2: the token [completeSignUp] takes, or null when the code
  /// was refused (the reason in [AuthState.error]).
  Future<String?> verifySignUpEmail(String email, String otpCode) async {
    state = const AuthState(isLoading: true);
    final result = await ref
        .read(authRepositoryProvider)
        .verifySignUpEmail(email.trim(), otpCode);
    return result.fold(
      (failure) {
        state = AuthState(error: failure.message);
        return null;
      },
      (token) {
        state = const AuthState();
        return token;
      },
    );
  }

  /// Sign-up step 3: creates the account and signs in. It has no username
  /// yet, so the router opens account setup next.
  Future<bool> completeSignUp({
    required String email,
    required String token,
    required String firstName,
    required String lastName,
    required String password,
    String? middleName,
  }) async {
    state = const AuthState(isLoading: true);
    final result = await ref.read(authRepositoryProvider).completeSignUp(
          email: email.trim(),
          token: token,
          firstName: firstName,
          middleName: middleName,
          lastName: lastName,
          password: password,
        );
    return result.fold(
      (failure) {
        state = AuthState(error: failure.message);
        return false;
      },
      (user) {
        state = AuthState(user: user);
        return true;
      },
    );
  }

  /// Confirms the 6-digit email code. On success the user can sign in.
  Future<bool> verifyEmail(String email, String otpCode) => _run(
        () => ref.read(authRepositoryProvider).verifyEmail(email, otpCode),
        clearPendingOnSuccess: true,
      );

  Future<bool> resendVerificationOtp(String email) => _run(
        () => ref.read(authRepositoryProvider).resendVerificationOtp(email),
      );

  Future<bool> forgotPassword(String email) => _run(
        () => ref.read(authRepositoryProvider).forgotPassword(email),
      );

  /// Step 2 of 3 of password recovery: the code alone (mobile#704).
  Future<bool> checkResetCode(String email, String otpCode) => _run(
        () => ref.read(authRepositoryProvider).checkResetCode(email, otpCode),
      );

  Future<bool> resetPassword(
    String email,
    String otpCode,
    String newPassword,
  ) =>
      _run(
        () => ref
            .read(authRepositoryProvider)
            .resetPassword(email, otpCode, newPassword),
      );

  /// Whether nobody else uses [username], or null when that couldn't be
  /// checked (api#419).
  Future<bool?> isUsernameAvailable(String username) async {
    final result =
        await ref.read(authRepositoryProvider).isUsernameAvailable(username);
    return result.fold((_) => null, (free) => free);
  }

  /// Sets the username and password the Google account lacks (api#419). On
  /// success the user no longer needs setup, and the router moves on.
  Future<bool> setUpCredentials({String? username, String? password}) async {
    final user = state.user;
    state = AuthState(isLoading: true, user: user);

    final result = await ref
        .read(authRepositoryProvider)
        .setUpCredentials(username: username, password: password);

    return result.fold(
      (failure) {
        state = AuthState(user: user, error: failure.message);
        return false;
      },
      (fresh) {
        state = AuthState(user: fresh);
        return true;
      },
    );
  }

  /// Shared loading/error handling for the void OTP and recovery calls.
  Future<bool> _run(
    Future<Either<Failure, void>> Function() call, {
    bool clearPendingOnSuccess = false,
  }) async {
    final pending = state.pendingVerificationEmail;
    state = AuthState(isLoading: true, pendingVerificationEmail: pending);

    final result = await call();

    return result.fold(
      (failure) {
        state = AuthState(
          error: failure.message,
          pendingVerificationEmail: pending,
        );
        return false;
      },
      (_) {
        state = AuthState(
          pendingVerificationEmail: clearPendingOnSuccess ? null : pending,
        );
        return true;
      },
    );
  }

  /// Shows a new display name everywhere the session user is read, once the
  /// server has accepted it.
  void setSessionName(String name) => setSessionProfile(name: name);

  /// Shows a changed name, username or photo everywhere the session user is
  /// read, once the server has accepted it.
  void setSessionProfile({String? name, String? username, String? imageUrl}) {
    final user = state.user;
    if (user == null) return;
    state = state.copyWith(
      user: user.withProfile(
        name: name,
        username: username,
        imageUrl: imageUrl,
      ),
    );
  }

  Future<bool> logout() async {
    final result = await ref.read(authRepositoryProvider).logout();
    return result.fold(
      // Keep the user signed in on failure — server session was not revoked.
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = const AuthState();
        return true;
      },
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// The signed-in user's id, or null. Providers that hold one person's data
/// watch this, so a different account never sees the previous one's.
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authControllerProvider.select((s) => s.user?.id)),
);
