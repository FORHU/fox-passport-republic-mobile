import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/validators.dart';
import 'package:flutter_template/features/auth/data/datasources/consent_remote_datasource.dart';
import 'package:flutter_template/features/auth/data/models/consent_document_model.dart';
import 'package:flutter_template/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/register_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/reset_password_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/verify_email_page.dart';
import 'package:flutter_template/features/auth/presentation/widgets/auth_flow_widgets.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/widgets/brand_logo.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/modern_text_field.dart';
import 'package:flutter_template/shared/widgets/nightfall_background.dart';
import 'package:flutter_template/shared/widgets/provider_logo.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The restyled auth screens (docs/mobile-design.md §5) must lay out cleanly
/// on a small phone and a roomy one, with and without the keyboard's inset.
void main() {
  authValidationTests();
  late SharedPreferences prefs;

  setUp(() async {
    AppConfig.instance = const AppConfig.dev();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    required Size size,
    double keyboard = 0,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const small = Size(320, 568);
  const large = Size(412, 915);

  final pages = <String, Widget>{
    'login': const LoginPage(),
    'register': const RegisterPage(),
    'verify': const VerifyEmailPage(email: 'ada@example.com'),
    'forgot': const ForgotPasswordPage(),
    'reset': const ResetPasswordPage(email: 'ada@example.com'),
  };

  for (final entry in pages.entries) {
    for (final (label, size, keyboard) in [
      ('small', small, 0.0),
      ('large', large, 0.0),
      ('small with keyboard', small, 260.0),
    ]) {
      testWidgets('${entry.key} lays out on $label', (tester) async {
        await pump(tester, entry.value, size: size, keyboard: keyboard);

        expect(tester.takeException(), isNull);
        expect(find.byType(FoxLogo), findsOneWidget);
        expect(find.byType(NightfallBackground), findsOneWidget);
      });
    }
  }

  testWidgets('login follows the spec copy and has no card or badge',
      (tester) async {
    await pump(tester, const LoginPage(), size: large);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Pick up where you left off.'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
    // The divider and the two social buttons; Apple is not offered.
    expect(find.text('OR'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Facebook'), findsOneWidget);
    // Each shows its provider's real logo, not a stand-in Material icon.
    for (final kind in ProviderLogoKind.values) {
      expect(
        find.byWidgetPredicate((w) => w is ProviderLogo && w.kind == kind),
        findsOneWidget,
        reason: kind.name,
      );
    }
    expect(find.byIcon(Icons.g_mobiledata_rounded), findsNothing);
    expect(find.byIcon(Icons.facebook_rounded), findsNothing);
    // The old white card and ink badge icon are gone; the brand mark is the
    // fox logo, not a placeholder paw icon.
    expect(find.byIcon(Icons.flutter_dash), findsNothing);
    expect(find.byIcon(Icons.pets_rounded), findsNothing);
    expect(find.byType(FoxLogo), findsOneWidget);
  });

  testWidgets('Google and Facebook are enabled', (tester) async {
    await pump(tester, const LoginPage(), size: large);

    SecondaryButton button(String label) => tester.widget<SecondaryButton>(
          find.widgetWithText(SecondaryButton, label),
        );

    expect(button('Continue with Google').onPressed, isNotNull);
    expect(button('Continue with Facebook').onPressed, isNotNull);
  });

  testWidgets('the form sits clear of the bottom edge, not pushed to it',
      (tester) async {
    await pump(tester, const LoginPage(), size: const Size(412, 915));

    // The sheet scrolls only when it must: on a roomy phone the last link
    // sits clear of the bottom edge.
    final linkBottom = tester.getBottomLeft(find.text('Create an account')).dy;
    expect(linkBottom, lessThan(915 - 100));
  });

  testWidgets('register shows its own copy and a back arrow', (tester) async {
    await pump(tester, const RegisterPage(), size: large);

    expect(find.text('Join FoxPassport'), findsOneWidget);
    expect(find.text('Plan, book and live your next event.'), findsOneWidget);
    expect(find.text('First name'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
  });

  testWidgets('Nightfall covers the top, ending just under the sheet',
      (tester) async {
    await pump(tester, const LoginPage(), size: large);

    // Over the whole screen its dark end would sit behind the sheet and the
    // top would read as flat coral.
    final nightfall = tester.getRect(find.byType(NightfallBackground));
    final field = tester.getRect(find.byType(TextField).first);
    expect(nightfall.top, 0);
    expect(nightfall.height, lessThan(large.height / 2));
    expect(nightfall.bottom, lessThan(field.top));
  });

  testWidgets('the Nightfall top shrinks to one row with the keyboard open',
      (tester) async {
    await pump(tester, const LoginPage(), size: large);
    expect(tester.widget<FoxLogo>(find.byType(FoxLogo)).size, 72);
    expect(find.text('Pick up where you left off.'), findsOneWidget);

    await pump(tester, const LoginPage(), size: large, keyboard: 300);
    expect(tester.widget<FoxLogo>(find.byType(FoxLogo)).size, 34);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Pick up where you left off.'), findsNothing);
  });
}

/// Field validation on the forms: live as the user types, and on submit.
/// The rules and messages are the web app's (see validators_test.dart for the
/// exhaustive parity check); these tests prove the forms wire them up.
class MockAuthRepository extends Mock implements AuthRepository {}

class _MockConsentRemoteDataSource extends Mock
    implements ConsentRemoteDataSource {}

void authValidationTests() {
  late SharedPreferences prefs;

  setUp(() async {
    AppConfig.instance = const AppConfig.dev();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> show(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(412, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // A field by its label or its placeholder.
  Finder field(String text) => find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is ModernTextField && (w.label == text || w.hint == text),
          skipOffstage: false,
        ),
        matching: find.byType(TextFormField),
        skipOffstage: false,
      );

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  const termsMessage =
      'Please accept the Terms of Service and Privacy Policy to continue';

  Future<void> tapText(WidgetTester tester, String text) async {
    await scrollTo(tester, find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
    // Runs the zero-delay timers the last frame left (moving to the
    // password step leaves one), so a test may end on that frame.
    await tester.pump(Duration.zero);
  }

  Future<void> tapRichText(WidgetTester tester, String text) async {
    final finder = find.byWidgetPredicate(
      (widget) =>
          widget is RichText && widget.text.toPlainText().contains(text),
    );
    await scrollTo(tester, finder);
    final richText = tester.widget<RichText>(finder);
    final paragraph = tester.renderObject<RenderParagraph>(finder);
    final index = richText.text.toPlainText().indexOf(text);
    final caret = paragraph.getOffsetForCaret(
      TextPosition(offset: index + 1),
      Rect.zero,
    );
    await tester.tapAt(tester.getTopLeft(finder) + caret + const Offset(2, 8));
    await tester.pumpAndSettle();
  }

  late MockAuthRepository repo;
  late _MockConsentRemoteDataSource consent;

  setUp(() {
    repo = MockAuthRepository();
    consent = _MockConsentRemoteDataSource();
    when(() => consent.registrationDocuments()).thenAnswer(
      (_) async => const [
        ConsentDocumentModel(
          type: 'terms',
          version: 'draft-1',
          sha256: 'a',
          status: 'draft',
          canonicalMarkdown: 'test terms body',
        ),
        ConsentDocumentModel(
          type: 'privacy',
          version: 'draft-1',
          sha256: 'b',
          status: 'draft',
          canonicalMarkdown: 'test privacy body',
        ),
      ],
    );
    when(
      () => consent.recordRegistrationAcceptance(
        userId: any(named: 'userId'),
        documents: any(named: 'documents'),
      ),
    ).thenAnswer((_) async {});
    when(() => repo.startSignUp(any()))
        .thenAnswer((_) async => const Right(null));
    when(() => repo.verifySignUpEmail(any(), any())).thenAnswer(
      (inv) async => inv.positionalArguments[1] == '123456'
          ? const Right('sign-up-token')
          : const Left(
              ServerFailure("That code isn't right. Check it and try again."),
            ),
    );
    when(
      () => repo.completeSignUp(
        email: any(named: 'email'),
        token: any(named: 'token'),
        firstName: any(named: 'firstName'),
        middleName: any(named: 'middleName'),
        lastName: any(named: 'lastName'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => const Right(
        UserEntity(
          id: 'u1',
          email: 'ada@example.com',
          name: 'Ada Byron Lovelace',
          needsCredentialSetup: true,
        ),
      ),
    );
  });

  /// Create account, with the sign-up calls answered by [repo].
  Future<void> showRegister(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(412, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(repo),
          consentRemoteDataSourceProvider.overrideWithValue(consent),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RegisterPage(),
        ),
      ),
    );
    // Newer Flutter sends a system-fonts message while the first test runs;
    // let it land and draw its frame now, not after the test has ended.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  /// Fills step 1 with valid details and moves on to the code step.
  Future<void> toCodeStep(WidgetTester tester) async {
    await tester.enterText(field('First name'), 'Ada');
    await tester.enterText(field('Middle name (optional)'), 'Byron');
    await tester.enterText(field('Last name'), 'Lovelace');
    await tester.enterText(field('Email address'), ' Ada@Example.com ');
    await tapText(tester, 'Continue');
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tapText(tester, 'Verify');
  }

  /// Steps 1 and 2 with valid input, on to the password step.
  Future<void> toPasswordStep(WidgetTester tester) async {
    await toCodeStep(tester);
    await enterCode(tester, '123456');
  }

  PrimaryButton createButton(WidgetTester tester) =>
      tester.widget<PrimaryButton>(
        find.widgetWithText(PrimaryButton, 'Create account'),
      );

  group('Create account in three steps (api#817)', () {
    testWidgets('step 1 asks for the names and email, no username',
        (tester) async {
      await showRegister(tester);

      expect(find.text('STEP 1 OF 3'), findsOneWidget);
      for (final label in [
        'First name',
        'Middle name (optional)',
        'Last name',
        'Email address',
      ]) {
        expect(field(label), findsOneWidget, reason: label);
      }
      expect(field('Username'), findsNothing);
      expect(field('Full name'), findsNothing);
      expect(field('Password'), findsNothing);
      expect(find.text('Sign up with Google'), findsOneWidget);
      expect(find.text('Sign up with Facebook'), findsOneWidget);
      expect(find.byType(ProviderLogo), findsNWidgets(2));
      expect(find.text('OR'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Sign up with Google')).dy,
        greaterThan(tester.getTopLeft(find.text('Continue')).dy),
      );
    });

    testWidgets(
        'Continue on an empty step 1 lists every problem, middle '
        'name aside', (tester) async {
      await showRegister(tester);

      await tapText(tester, 'Continue');

      expect(find.text('First name is required'), findsOneWidget);
      expect(find.text('Last name is required'), findsOneWidget);
      expect(find.text('Invalid email address'), findsOneWidget);
      expect(find.text('STEP 1 OF 3'), findsOneWidget);
      verifyNever(() => repo.startSignUp(any()));
    });

    testWidgets(
        'stays quiet while the user types, and flags bad input on '
        'Continue', (tester) async {
      await showRegister(tester);

      await tester.enterText(field('First name'), 'R2D2');
      await tester.enterText(field('Last name'), 'x' * 33);
      await tester.enterText(field('Email address'), 'not-an-email');
      await tester.pumpAndSettle();

      expect(find.text('Name can only contain letters'), findsNothing);
      expect(find.text('Use 32 characters or fewer'), findsNothing);
      expect(find.text('Invalid email address'), findsNothing);

      await tapText(tester, 'Continue');

      expect(find.text('Name can only contain letters'), findsOneWidget);
      expect(find.text('Use 32 characters or fewer'), findsOneWidget);
      expect(find.text('Invalid email address'), findsOneWidget);
    });

    testWidgets('valid details email a code and show the code step',
        (tester) async {
      await showRegister(tester);
      await toCodeStep(tester);

      verify(() => repo.startSignUp('ada@example.com')).called(1);
      expect(find.text('STEP 2 OF 3'), findsOneWidget);
      expect(find.text('Check your email'), findsOneWidget);
      expect(
        find.text('We sent a 6-digit code to ada@example.com'),
        findsOneWidget,
      );
      expect(find.byType(CodeBoxes), findsOneWidget);
      expect(find.text('Resend code in 0:30'), findsOneWidget);
      expect(field('Password'), findsNothing);
    });

    testWidgets('an email that has an account stays on step 1, saying so',
        (tester) async {
      when(() => repo.startSignUp(any())).thenAnswer(
        (_) async => const Left(ServerFailure('User already exists')),
      );
      await showRegister(tester);
      await toCodeStep(tester);

      expect(find.text('STEP 1 OF 3'), findsOneWidget);
      expect(find.text('User already exists'), findsOneWidget);
    });

    testWidgets('a wrong code stays on the code step; the right one moves on',
        (tester) async {
      await showRegister(tester);
      await toCodeStep(tester);

      await enterCode(tester, '654321');
      expect(find.text('STEP 2 OF 3'), findsOneWidget);
      expect(
        find.text("That code isn't right. Check it and try again."),
        findsOneWidget,
      );

      await enterCode(tester, '123456');
      expect(find.text('STEP 3 OF 3'), findsOneWidget);
      expect(find.text('Set a password'), findsOneWidget);
      expect(field('Password'), findsOneWidget);
      expect(field('Confirm password'), findsOneWidget);
      expect(find.byType(Checkbox), findsOneWidget);
    });

    testWidgets('resend sends a new code after the countdown', (tester) async {
      await showRegister(tester);
      await toCodeStep(tester);

      await tester.pump(const Duration(seconds: 30));
      await tapText(tester, 'Resend code');

      verify(() => repo.startSignUp('ada@example.com')).called(2);
      expect(find.text('A new code is on its way.'), findsOneWidget);
      expect(find.text('Resend code in 0:30'), findsOneWidget);
    });

    testWidgets('shows the fetched document version and text before signup',
        (tester) async {
      await showRegister(tester);
      await toPasswordStep(tester);

      await tapRichText(tester, 'Terms of Service');
      expect(find.text('Version draft-1 · draft'), findsOneWidget);
      expect(find.text('test terms body'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tapRichText(tester, 'Privacy Policy');
      expect(find.text('test privacy body'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      verify(() => consent.registrationDocuments()).called(1);
    });

    testWidgets('back from the code keeps the details and sends no new code',
        (tester) async {
      await showRegister(tester);
      await toCodeStep(tester);

      await tapText(tester, 'Change email');
      expect(find.text('Join FoxPassport'), findsOneWidget);
      expect(find.text('Byron'), findsOneWidget);

      await tapText(tester, 'Continue');
      expect(find.text('STEP 2 OF 3'), findsOneWidget);
      verify(() => repo.startSignUp(any())).called(1);
    });

    testWidgets('a different email sends a code to it', (tester) async {
      await showRegister(tester);
      await toCodeStep(tester);

      await tapText(tester, 'Change email');
      await tester.enterText(field('Email address'), 'ada@other.com');
      await tapText(tester, 'Continue');

      verify(() => repo.startSignUp('ada@other.com')).called(1);
      expect(
        find.text('We sent a 6-digit code to ada@other.com'),
        findsOneWidget,
      );
    });

    testWidgets(
        'back from the password goes to the details, and Continue '
        'returns to it without a new code', (tester) async {
      await showRegister(tester);
      await toPasswordStep(tester);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Join FoxPassport'), findsOneWidget);
      expect(find.text('Lovelace'), findsOneWidget);

      await tapText(tester, 'Continue');
      expect(find.text('STEP 3 OF 3'), findsOneWidget);
      verify(() => repo.startSignUp(any())).called(1);
    });

    testWidgets('Create account sends the names, the token and the password',
        (tester) async {
      await showRegister(tester);
      await toPasswordStep(tester);
      await tester.enterText(field('Password'), 'Abcdefghijklmn1!');
      await tester.enterText(field('Confirm password'), 'Abcdefghijklmn1!');
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      await tapText(tester, 'Create account');

      verify(
        () => repo.completeSignUp(
          email: 'ada@example.com',
          token: 'sign-up-token',
          firstName: 'Ada',
          middleName: 'Byron',
          lastName: 'Lovelace',
          password: 'Abcdefghijklmn1!',
        ),
      ).called(1);
      verify(
        () => consent.recordRegistrationAcceptance(
          userId: 'u1',
          documents: any(named: 'documents'),
        ),
      ).called(1);
      verify(() => consent.registrationDocuments()).called(1);
      expect(
        find.text('Account created! Now pick a username.'),
        findsOneWidget,
      );
    });

    testWidgets('an empty consent registry still shows account created',
        (tester) async {
      when(() => consent.registrationDocuments()).thenAnswer(
        (_) async => const [],
      );
      await showRegister(tester);
      await toPasswordStep(tester);
      await tester.enterText(field('Password'), 'Abcdefghijklmn1!');
      await tester.enterText(field('Confirm password'), 'Abcdefghijklmn1!');
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      await tapText(tester, 'Create account');

      expect(
        find.text('Account created! Now pick a username.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Account created, but the acceptance record could not be saved.',
        ),
        findsNothing,
      );
      verifyNever(
        () => consent.recordRegistrationAcceptance(
          userId: any(named: 'userId'),
          documents: any(named: 'documents'),
        ),
      );
    });

    testWidgets('a consent registry read failure keeps the warning',
        (tester) async {
      when(() => consent.registrationDocuments()).thenThrow(
        Exception('offline'),
      );
      await showRegister(tester);
      await toPasswordStep(tester);
      await tester.enterText(field('Password'), 'Abcdefghijklmn1!');
      await tester.enterText(field('Confirm password'), 'Abcdefghijklmn1!');
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      await tapText(tester, 'Create account');

      expect(
        find.text(
          'Account created, but the acceptance record could not be saved.',
        ),
        findsOneWidget,
      );
      verifyNever(
        () => consent.recordRegistrationAcceptance(
          userId: any(named: 'userId'),
          documents: any(named: 'documents'),
        ),
      );
    });

    testWidgets('the rules tick off as the password meets them',
        (tester) async {
      await showRegister(tester);
      await toPasswordStep(tester);

      bool ticked(String rule) => find
          .descendant(
            of: find
                .ancestor(of: find.text(rule), matching: find.byType(Row))
                .first,
            matching: find.byIcon(Icons.check_rounded),
          )
          .evaluate()
          .isNotEmpty;

      await tester.enterText(field('Password'), 'abc');
      await tester.pumpAndSettle();
      expect(ticked('A lowercase letter'), isTrue);
      expect(ticked('An uppercase letter'), isFalse);
      expect(ticked('12+ characters'), isFalse);

      await tester.enterText(field('Password'), 'Abcdefghijklmn1!');
      await tester.pumpAndSettle();
      for (final rule in [
        '12+ characters',
        'An uppercase letter',
        'A lowercase letter',
        'A number',
        'A symbol, like ! or #',
      ]) {
        expect(ticked(rule), isTrue, reason: rule);
      }
    });

    testWidgets('Create account turns on only with every rule and a match',
        (tester) async {
      await showRegister(tester);
      await toPasswordStep(tester);

      expect(createButton(tester).onPressed, isNull);
      expect(
        find.text(
          'Turns on when every rule is ticked and both passwords match.',
        ),
        findsOneWidget,
      );

      await tester.enterText(field('Password'), 'Abcdefghijklmn1!');
      await tester.enterText(field('Confirm password'), 'Abcdefghijklmn1?');
      await tester.pumpAndSettle();
      expect(createButton(tester).onPressed, isNull);
      expect(find.text('Match'), findsNothing);

      await tester.enterText(field('Confirm password'), 'Abcdefghijklmn1!');
      await tester.pumpAndSettle();
      expect(createButton(tester).onPressed, isNotNull);
      expect(find.text('Match'), findsOneWidget);
    });

    testWidgets('the terms checkbox is required and clears when ticked',
        (tester) async {
      await showRegister(tester);
      await toPasswordStep(tester);
      await tester.enterText(field('Password'), 'Abcdefghijklmn1!');
      await tester.enterText(field('Confirm password'), 'Abcdefghijklmn1!');
      await tester.pumpAndSettle();

      await tapText(tester, 'Create account');
      expect(find.text(termsMessage), findsOneWidget);
      verifyNever(
        () => repo.completeSignUp(
          email: any(named: 'email'),
          token: any(named: 'token'),
          firstName: any(named: 'firstName'),
          middleName: any(named: 'middleName'),
          lastName: any(named: 'lastName'),
          password: any(named: 'password'),
        ),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(find.text(termsMessage), findsNothing);
    });

    test('the checklist follows the password policy, rule by rule', () {
      expect(PasswordRules.check('abcdefghijklmn1!'), [
        true,
        false,
        true,
        true,
        true,
      ]);
      expect(PasswordRules.check('ABCDEFGHIJKLMN1!'), [
        true,
        true,
        false,
        true,
        true,
      ]);
      expect(PasswordRules.allMet('Abcdefghijklmn1!'), isTrue);
      for (final p in ['Abcdefghij1!', 'Abcdefghijklmno', 'Short1!a']) {
        expect(
          PasswordRules.allMet(p),
          Validators.signupPassword(p) == null,
          reason: p,
        );
      }
    });
  });

  group('Verify and password recovery', () {
    testWidgets('verify takes the code in six boxes', (tester) async {
      await show(tester, const VerifyEmailPage(email: 'ada@example.com'));

      expect(find.text('Check your email'), findsOneWidget);
      expect(
        find.text('We sent a 6-digit code to ada@example.com'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), '4829');
      await tester.pumpAndSettle();
      for (final d in ['4', '8', '2', '9']) {
        expect(find.text(d), findsOneWidget, reason: d);
      }
      expect(find.text('Wrong email?'), findsOneWidget);

      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();
      expect(find.text('Code must be 6 digits'), findsOneWidget);
    });

    testWidgets('resend waits out a countdown, since a code was just sent',
        (tester) async {
      await show(tester, const VerifyEmailPage(email: 'ada@example.com'));

      expect(find.text('Resend code in 0:30'), findsOneWidget);
      TextButton resend() => tester.widget<TextButton>(
            find.ancestor(
              of: find.textContaining('Resend code'),
              matching: find.byType(TextButton),
            ),
          );
      expect(resend().onPressed, isNull);

      await tester.pump(const Duration(seconds: 6));
      expect(find.text('Resend code in 0:24'), findsOneWidget);

      await tester.pump(const Duration(seconds: 24));
      expect(find.text('Resend code'), findsOneWidget);
      expect(resend().onPressed, isNotNull);
    });

    testWidgets('with no email to send to, there is no countdown',
        (tester) async {
      await show(tester, const VerifyEmailPage());
      expect(find.textContaining('Resend code in'), findsNothing);
    });

    testWidgets('a pasted code fills every box and drops anything else',
        (tester) async {
      await show(tester, const VerifyEmailPage(email: 'ada@example.com'));

      await tester.enterText(find.byType(TextField), '48 29-13 77');
      await tester.pumpAndSettle();
      for (final d in ['4', '8', '2', '9', '1', '3']) {
        expect(find.text(d), findsOneWidget, reason: d);
      }
      expect(find.text('7'), findsNothing);
    });

    testWidgets('forgot password links back to log in', (tester) async {
      await show(tester, const ForgotPasswordPage());

      expect(
        find.text("No worries. We'll email you a reset code."),
        findsOneWidget,
      );
      expect(find.text('Send code'), findsOneWidget);
      expect(find.text('Back to log in'), findsOneWidget);
      expect(find.text('STEP 1 OF 3'), findsOneWidget);
    });

    testWidgets('reset asks for the email only when the link lacks it',
        (tester) async {
      await show(tester, const ResetPasswordPage(email: 'ada@example.com'));
      expect(
        find.text('Enter the code we sent to ada@example.com'),
        findsOneWidget,
      );
      expect(field('Email address'), findsNothing);
      // The code alone: the password comes on step 3 (mobile#704).
      expect(find.text('12+ characters'), findsNothing);
      expect(find.text('STEP 2 OF 3'), findsOneWidget);
      expect(find.text('Resend code'), findsOneWidget);

      await show(tester, const ResetPasswordPage());
      expect(field('Email address'), findsOneWidget);
    });

    testWidgets('log in after a reset says so, with the email filled in',
        (tester) async {
      await show(
        tester,
        const LoginPage(email: 'ada@example.com', passwordUpdated: true),
      );

      expect(
        find.text('Password updated. Log in with your new password.'),
        findsOneWidget,
      );
      expect(find.text('ada@example.com'), findsOneWidget);
    });
  });

  group('Login validation (web loginSchema)', () {
    testWidgets("requires both fields on submit, with the web's messages",
        (tester) async {
      await show(tester, const LoginPage());

      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter a valid email address'),
        findsOneWidget,
      );
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('does not apply sign-up strength rules to sign-in',
        (tester) async {
      await show(tester, const LoginPage());

      // A short, simple password is a perfectly fine thing to *enter*.
      await tester.enterText(field('Password'), 'abc');
      await tester.pumpAndSettle();

      expect(find.textContaining('Password must'), findsNothing);
      expect(find.text('Please enter your password'), findsNothing);
    });

    testWidgets(
        'does not flag an email while it is typed, only after Log in is tapped',
        (tester) async {
      await show(tester, const LoginPage());

      await tester.enterText(field('Email address'), 'ada@');
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address'), findsNothing);

      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(
        find.text('Please enter a valid email address'),
        findsOneWidget,
      );
    });

    testWidgets('clears the email error once the email is corrected',
        (tester) async {
      await show(tester, const LoginPage());

      await tester.enterText(field('Email address'), 'ada@');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(
        find.text('Please enter a valid email address'),
        findsOneWidget,
      );

      await tester.enterText(field('Email address'), 'ada@example.com');
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address'), findsNothing);
    });
  });
}
