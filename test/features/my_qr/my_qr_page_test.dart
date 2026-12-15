import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/my_qr/data/my_qr_repository.dart';
import 'package:flutter_template/features/my_qr/domain/personal_code.dart';
import 'package:flutter_template/features/my_qr/presentation/pages/my_qr_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_flutter/qr_flutter.dart';

class _MockRepo extends Mock implements MyQrRepository {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'u1', email: 'a@b.co', name: 'Ada Cruz'),
      );
}

const _first = PersonalCode(
  code: 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  url: 'https://site.test/u/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
);
const _second = PersonalCode(
  code: 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
  url: 'https://site.test/u/bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
);

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            myQrRepositoryProvider.overrideWithValue(repo),
            authControllerProvider.overrideWith(_Session.new),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MyQrPage(),
          ),
        ),
      );

  Finder qrFor(PersonalCode p) => find.byKey(ValueKey(p.url));

  testWidgets("shows the citizen's name and a QR of their link", (
    tester,
  ) async {
    when(() => repo.load()).thenAnswer((_) async => _first);
    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('Ada Cruz'), findsOneWidget);
    expect(qrFor(_first), findsOneWidget);
  });

  testWidgets('says so and offers a retry when it cannot load', (tester) async {
    when(() => repo.load()).thenAnswer((_) async => throw Exception('down'));
    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('Try again'), findsOneWidget);

    when(() => repo.load()).thenAnswer((_) async => _first);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(qrFor(_first), findsOneWidget);
  });

  testWidgets('asks first, and keeping it changes nothing', (tester) async {
    when(() => repo.load()).thenAnswer((_) async => _first);
    await pump(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace my QR'));
    await tester.pumpAndSettle();
    expect(find.text('Replace your QR?'), findsOneWidget);

    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();

    verifyNever(() => repo.replace());
    expect(qrFor(_first), findsOneWidget);
  });

  testWidgets('replaces the QR once confirmed', (tester) async {
    when(() => repo.load()).thenAnswer((_) async => _first);
    when(() => repo.replace()).thenAnswer((_) async => _second);
    await pump(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace my QR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();

    verify(() => repo.replace()).called(1);
    expect(qrFor(_second), findsOneWidget);
    expect(qrFor(_first), findsNothing);
    expect(find.text('Your QR was replaced.'), findsOneWidget);
  });

  testWidgets('keeps the current QR and says so when replacing fails', (
    tester,
  ) async {
    when(() => repo.load()).thenAnswer((_) async => _first);
    when(() => repo.replace()).thenAnswer((_) async => throw Exception('no'));
    await pump(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace my QR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();

    expect(qrFor(_first), findsOneWidget);
    expect(find.textContaining('current one still works'), findsOneWidget);
  });
}
