// An invitation link (mobile#569) is for someone who may have no account:
// signed out, it opens as it is, without the welcome carousel or the login.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/app.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/routes/app_routes.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/navigation/return_after_sign_in.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut extends AuthController {
  @override
  AuthState build() => const AuthState();

  void signIn() => state = const AuthState(
        user: UserEntity(id: 'u1', email: 'a@example.com', name: 'Gavi'),
      );
}

void main() {
  late GoRouter router;
  late ProviderContainer container;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> boot(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
  }) async {
    AppConfig.instance = const AppConfig.dev(useMock: true);
    // By default a first launch: the welcome carousel has not been seen.
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(_SignedOut.new),
        realtimeServiceProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    router = container.read(goRouterProvider);
    await settle(tester);
  }

  String where() => router.routerDelegate.currentConfiguration.uri.path;

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 60));
  }

  testWidgets('signed out, the email link opens the invitation',
      (tester) async {
    await boot(tester);

    router.go(RouteNames.invitationByToken('tok'));
    await settle(tester);

    expect(where(), '/invite/tok');
    await finish(tester);
  });

  testWidgets('signed out, the in-app route asks to sign in first',
      (tester) async {
    await boot(tester);

    router.go(RouteNames.invitationByGuest('g1'));
    await settle(tester);

    expect(where(), isNot('/invitation/g1'));
    await finish(tester);
  });

  testWidgets('signing in from an invitation comes back to it, once',
      (tester) async {
    await boot(
      tester,
      saved: {
        'welcome_seen': true,
        'onboarding_seen': true,
        'location_prompt_seen': true,
      },
    );
    container.read(returnAfterSignInProvider).path = '/invite/tok';
    router.go(RouteNames.login);
    await settle(tester);
    expect(where(), RouteNames.login);

    (container.read(authControllerProvider.notifier) as _SignedOut).signIn();
    await settle(tester);
    expect(where(), '/invite/tok');

    router.go(RouteNames.home);
    await settle(tester);
    expect(where(), isNot('/invite/tok'));
    await finish(tester);
  });
}
