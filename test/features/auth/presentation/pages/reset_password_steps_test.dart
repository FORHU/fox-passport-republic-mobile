import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/pages/reset_password_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/modern_text_field.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

/// Password recovery checks the code on its own step before the new password
/// is asked (mobile#704).
void main() {
  const email = 'ada@example.com';
  const code = '482913';
  const password = 'Str0ng!Passw0rd';
  late SharedPreferences prefs;
  late MockAuthRepository repo;

  setUp(() async {
    AppConfig.instance = const AppConfig.dev();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = MockAuthRepository();
  });

  Future<void> show(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(412, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/reset',
      routes: [
        GoRoute(
          path: '/reset',
          builder: (_, __) => const ResetPasswordPage(email: email),
        ),
        GoRoute(
          path: RouteNames.login,
          builder: (_, state) =>
              Text('login ${state.uri.queryParameters['email']}'),
        ),
        GoRoute(
          path: RouteNames.forgotPassword,
          builder: (_, __) => const Text('forgot page'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    // Newer Flutter sends a system-fonts message while the first test runs;
    // let it land and draw its frame now, not after the test has ended.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is ModernTextField && w.label == label,
        ),
        matching: find.byType(TextFormField),
      );

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  // An error shows a top toast for 3 s; let it slide away before the test
  // ends, or newer Flutter reports its animation as still running.
  Future<void> letToastGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  Future<void> enterCode(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.pumpAndSettle();
  }

  testWidgets('a wrong code is refused on step 2, before any password',
      (tester) async {
    when(() => repo.checkResetCode(email, code)).thenAnswer(
      (_) async => const Left(ServerFailure('Invalid OTP')),
    );
    await show(tester);

    await enterCode(tester);
    await tapText(tester, 'Verify');

    verify(() => repo.checkResetCode(email, code)).called(1);
    expect(find.text('STEP 2 OF 3'), findsOneWidget);
    expect(field('New password'), findsNothing);
    verifyNever(() => repo.resetPassword(any(), any(), any()));
    await letToastGo(tester);
  });

  testWidgets('an empty code is not sent', (tester) async {
    await show(tester);

    await tapText(tester, 'Verify');

    verifyNever(() => repo.checkResetCode(any(), any()));
    expect(find.text('STEP 2 OF 3'), findsOneWidget);
  });

  testWidgets('a checked code leads to the password, then to log in',
      (tester) async {
    when(() => repo.checkResetCode(email, code))
        .thenAnswer((_) async => const Right(null));
    when(() => repo.resetPassword(email, code, password))
        .thenAnswer((_) async => const Right(null));
    await show(tester);

    await enterCode(tester);
    await tapText(tester, 'Verify');

    expect(find.text('STEP 3 OF 3'), findsOneWidget);
    expect(find.text('Choose a new password'), findsOneWidget);
    expect(find.text('12+ characters'), findsOneWidget);

    await tester.enterText(field('New password'), password);
    await tester.enterText(field('Confirm password'), password);
    await tapText(tester, 'Update password');

    verify(() => repo.resetPassword(email, code, password)).called(1);
    expect(find.text('login $email'), findsOneWidget);
  });

  testWidgets('a code that runs out before the reset goes back to step 2',
      (tester) async {
    when(() => repo.checkResetCode(email, code))
        .thenAnswer((_) async => const Right(null));
    when(() => repo.resetPassword(email, code, password)).thenAnswer(
      (_) async => const Left(ServerFailure('OTP expired')),
    );
    await show(tester);

    await enterCode(tester);
    await tapText(tester, 'Verify');
    await tester.enterText(field('New password'), password);
    await tester.enterText(field('Confirm password'), password);
    await tapText(tester, 'Update password');

    expect(find.text('STEP 2 OF 3'), findsOneWidget);
    expect(field('New password'), findsNothing);
    await letToastGo(tester);
  });

  testWidgets('back on the password step returns to the code', (tester) async {
    when(() => repo.checkResetCode(email, code))
        .thenAnswer((_) async => const Right(null));
    await show(tester);

    await enterCode(tester);
    await tapText(tester, 'Verify');
    expect(find.text('STEP 3 OF 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 OF 3'), findsOneWidget);
  });

  testWidgets('change email goes back to step 1', (tester) async {
    await show(tester);

    await tapText(tester, 'Change email');

    expect(find.text('forgot page'), findsOneWidget);
  });
}
