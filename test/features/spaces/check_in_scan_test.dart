import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/pages/check_in_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/ticket_scanner_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockRepo extends Mock implements SpacesRepository {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: 'u1',
          email: 'a@b.co',
          name: 'Ada',
          roleType: ['venueFoxer', 'eventFoxer'],
        ),
      );
}

const _code = 'abababababababababababababababab';

void main() {
  late _MockRepo repo;
  String? scanned;
  var scans = 0;

  setUp(() {
    repo = _MockRepo();
    scanned = 'https://site.test/u/$_code';
    scans = 0;
  });

  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          spacesRepositoryProvider.overrideWithValue(repo),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(_Session.new),
          ticketScannerProvider.overrideWithValue((_) async {
            scans++;
            return scanned;
          }),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CheckInPage(),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> scan(WidgetTester tester) async {
    await tester.tap(find.text('Scan a guest'));
    await tester.pumpAndSettle();
  }

  testWidgets('offers the camera and no typing', (tester) async {
    await pump(tester);

    expect(find.text('Scan a guest'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('a scanned personal QR is checked in straight away', (
    tester,
  ) async {
    when(() => repo.checkInPerson(_code)).thenAnswer(
      (_) async => const DoorCheckedIn(name: 'Ada Reyes', eventName: 'Launch'),
    );
    await pump(tester);

    await scan(tester);

    verify(() => repo.checkInPerson(_code)).called(1);
    expect(find.text('Ada Reyes is checked in at Launch.'), findsOneWidget);
  });

  testWidgets('a QR that is not a personal one is not sent', (tester) async {
    scanned = 'TKT-001';
    await pump(tester);

    await scan(tester);

    verifyNever(
      () => repo.checkInPerson(
        any(),
        eventId: any(named: 'eventId'),
        changeAnswer: any(named: 'changeAnswer'),
      ),
    );
    expect(find.textContaining("isn't a Fox Passport QR"), findsOneWidget);
  });

  testWidgets('backing out of the camera checks nobody in', (tester) async {
    scanned = null;
    await pump(tester);

    await scan(tester);

    expect(scans, 1);
    verifyNever(
      () => repo.checkInPerson(
        any(),
        eventId: any(named: 'eventId'),
        changeAnswer: any(named: 'changeAnswer'),
      ),
    );
  });

  testWidgets('says why when the server turns a scan away', (tester) async {
    when(() => repo.checkInPerson(any())).thenThrow(
      const ServerException('Already checked in'),
    );
    await pump(tester);

    await scan(tester);

    expect(find.text('Already checked in'), findsOneWidget);
  });

  testWidgets('asks which event, then sends the scan again with it', (
    tester,
  ) async {
    when(() => repo.checkInPerson(_code)).thenAnswer(
      (_) async => const DoorChoose(
        name: 'Jo',
        choices: [
          DoorEventChoice(eventId: 'e1', eventName: 'Launch'),
          DoorEventChoice(eventId: 'e2', eventName: 'Party'),
        ],
      ),
    );
    when(() => repo.checkInPerson(_code, eventId: 'e2')).thenAnswer(
      (_) async => const DoorCheckedIn(name: 'Jo', eventName: 'Party'),
    );
    await pump(tester);

    await scan(tester);
    expect(find.text('Which event?'), findsOneWidget);
    await tester.tap(find.text('Party'));
    await tester.pumpAndSettle();

    verify(() => repo.checkInPerson(_code, eventId: 'e2')).called(1);
    expect(find.text('Jo is checked in at Party.'), findsOneWidget);
  });

  group('a guest who said no', () {
    setUp(() {
      when(() => repo.checkInPerson(_code)).thenAnswer(
        (_) async => const DoorDeclined(name: 'Jo', eventId: 'e1'),
      );
    });

    testWidgets('is stopped, and "not now" checks nobody in', (tester) async {
      await pump(tester);

      await scan(tester);
      expect(find.text('Jo said no to this invitation'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      verify(() => repo.checkInPerson(_code)).called(1);
      verifyNever(
        () => repo.checkInPerson(
          any(),
          eventId: any(named: 'eventId'),
          changeAnswer: true,
        ),
      );
    });

    testWidgets('is checked in once they say yes', (tester) async {
      when(
        () => repo.checkInPerson(_code, eventId: 'e1', changeAnswer: true),
      ).thenAnswer((_) async => const DoorCheckedIn(name: 'Jo'));
      await pump(tester);

      await scan(tester);
      await tester.tap(find.text('Yes, check them in'));
      await tester.pumpAndSettle();

      verify(
        () => repo.checkInPerson(_code, eventId: 'e1', changeAnswer: true),
      ).called(1);
      expect(find.text('Jo is checked in.'), findsOneWidget);
    });
  });
}
