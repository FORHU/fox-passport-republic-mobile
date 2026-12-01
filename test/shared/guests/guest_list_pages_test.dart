import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements GuestsRepository {}

const _mika = Guest(
  id: 'a1',
  firstName: 'Mika',
  lastName: 'Santos',
  email: 'mika@example.com',
);

Widget _app(Widget home, [GuestsRepository? repo]) => ProviderScope(
      retry: (_, __) => null,
      overrides: [
        guestsRepositoryProvider.overrideWithValue(repo ?? _MockRepo()),
        currentUserIdProvider.overrideWithValue('me'),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void _size(WidgetTester tester, {double width = 400, double text = 1}) {
  tester.view
    ..physicalSize = Size(width, 1600)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

final Finder _openAdd = find.widgetWithText(OutlinedButton, 'Add a guest');
final Finder _submit = find.widgetWithText(ElevatedButton, 'Add a guest');

Future<void> _fill(
  WidgetTester tester,
  String first,
  String last, [
  String email = '',
]) async {
  await tester.enterText(find.byKey(const Key('guest-first-name')), first);
  await tester.enterText(find.byKey(const Key('guest-last-name')), last);
  await tester.enterText(find.byKey(const Key('guest-email')), email);
}

void main() {
  setUpAll(
    () => registerFallbackValue(const Guest(firstName: '', lastName: '')),
  );

  group('while booking', () {
    late List<Guest> saved;

    Future<void> open(
      WidgetTester tester, {
      List<Guest> guests = const [],
      int capacity = 3,
    }) async {
      saved = guests;
      await tester.pumpWidget(
        _app(
          GuestDraftPage(
            guests: guests,
            capacity: capacity,
            onChanged: (g) => saved = g,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('adds a guest with no email, and removes them', (tester) async {
      _size(tester);
      await open(tester);
      expect(find.text('No guests added yet'), findsOneWidget);
      await tester.tap(_openAdd);
      await tester.pumpAndSettle();
      await _fill(tester, ' Jo ', 'Reyes');
      await tester.tap(_submit);
      await tester.pumpAndSettle();

      expect(saved, [const Guest(firstName: 'Jo', lastName: 'Reyes')]);
      expect(find.text('Jo Reyes'), findsOneWidget);
      expect(find.text('1 OF 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove Jo Reyes'));
      await tester.pumpAndSettle();
      expect(saved, isEmpty);
    });

    testWidgets('asks for both names, a real email, and not the same twice', (
      tester,
    ) async {
      _size(tester);
      await open(tester, guests: [_mika]);
      await tester.tap(_openAdd);
      await tester.pumpAndSettle();

      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(find.text('Enter a name'), findsNWidgets(2));

      await _fill(tester, 'Jo', 'Reyes', 'not an email');
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email'), findsOneWidget);

      await _fill(tester, 'Jo', 'Reyes', 'MIKA@example.com');
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(
        find.text('This email is already on your list'),
        findsOneWidget,
      );
      expect(saved, [_mika]);
    });

    testWidgets('adds one after another until the list is full', (
      tester,
    ) async {
      _size(tester);
      await open(tester, guests: [_mika]);
      await tester.tap(_openAdd);
      await tester.pumpAndSettle();
      await _fill(tester, 'Jo', 'Reyes', 'jo@example.com');
      await tester.tap(find.text('Save and add another'));
      await tester.pumpAndSettle();

      // Still open, cleared, and one place left: no "add another".
      expect(_submit, findsOneWidget);
      expect(find.text('Save and add another'), findsNothing);
      // The one just added counts as taken too.
      await _fill(tester, 'Al', 'Lim', 'jo@example.com');
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(
        find.text('This email is already on your list'),
        findsOneWidget,
      );
      await _fill(tester, 'Al', 'Lim');
      await tester.tap(_submit);
      await tester.pumpAndSettle();

      expect(saved, hasLength(3));
      expect(find.text('3 OF 3'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(_openAdd).onPressed, isNull);
      expect(
        find.text('Your list is full: you booked for 3 guests.'),
        findsOneWidget,
      );
    });

    testWidgets('fits a narrow phone with large text', (tester) async {
      _size(tester, width: 320, text: 2);
      await open(
        tester,
        guests: [
          const Guest(
            firstName: 'Maria Concepcion',
            lastName: 'Villanueva de los Santos',
            email: 'maria.concepcion.villanueva@example.com',
          ),
        ],
      );
      expect(tester.takeException(), isNull);
      await tester.tap(_openAdd);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('from a booking', () {
    late _MockRepo repo;

    void serve({
      List<Guest> guests = const [_mika],
      bool locked = false,
      bool isMine = true,
    }) =>
        when(() => repo.fetch('b1')).thenAnswer(
          (_) async => BookingGuests(
            guests: guests,
            capacity: 3,
            locked: locked,
            isMine: isMine,
          ),
        );

    setUp(() => repo = _MockRepo());

    Future<void> open(WidgetTester tester) async {
      _size(tester);
      await tester
          .pumpWidget(_app(const BookingGuestsPage(bookingId: 'b1'), repo));
      await tester.pumpAndSettle();
    }

    testWidgets('saves a guest and shows the new list', (tester) async {
      serve(guests: const []);
      when(() => repo.add('b1', any())).thenAnswer((_) async => serve());
      await open(tester);
      await tester.tap(_openAdd);
      await tester.pumpAndSettle();
      await _fill(tester, 'Mika', 'Santos', 'mika@example.com');
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(find.text('Mika Santos'), findsOneWidget);
      expect(_submit, findsNothing);
    });

    testWidgets('keeps what was typed when the server refuses', (tester) async {
      serve(guests: const []);
      when(() => repo.add('b1', any())).thenThrow(
        const ServerException('Guest list is locked', statusCode: 409),
      );
      await open(tester);
      await tester.tap(_openAdd);
      await tester.pumpAndSettle();
      await _fill(tester, 'Jo', 'Reyes');
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(find.text('Guest list is locked'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Jo'), findsOneWidget);
    });

    testWidgets('removes a guest, or says it could not', (tester) async {
      serve();
      when(() => repo.remove('a1')).thenThrow(StateError('x'));
      await open(tester);
      await tester.tap(find.byTooltip('Remove Mika Santos'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text("We couldn't remove this guest. Try again."),
        findsOneWidget,
      );
      expect(find.text('Mika Santos'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      when(() => repo.remove('a1'))
          .thenAnswer((_) async => serve(guests: const []));
      await tester.tap(find.byTooltip('Remove Mika Santos'));
      await tester.pumpAndSettle();
      expect(find.text('Mika Santos'), findsNothing);
    });

    testWidgets('a closed list can be read, not changed', (tester) async {
      serve(locked: true);
      await open(tester);
      expect(find.text('Mika Santos'), findsOneWidget);
      expect(
        find.text("This guest list is closed and can't be changed."),
        findsOneWidget,
      );
      expect(_openAdd, findsNothing);
      expect(find.byTooltip('Remove Mika Santos'), findsNothing);
    });

    testWidgets('only the person who booked gets the controls', (tester) async {
      serve(isMine: false);
      await open(tester);
      expect(_openAdd, findsNothing);
      expect(find.byTooltip('Remove Mika Santos'), findsNothing);
      expect(find.textContaining('closed'), findsNothing);
    });

    testWidgets('a failed load can be tried again', (tester) async {
      when(() => repo.fetch('b1')).thenThrow(const NetworkException());
      await open(tester);
      expect(find.text("We couldn't load the guest list"), findsOneWidget);
      serve();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Mika Santos'), findsOneWidget);
    });

    testWidgets('guests left unsaved by the booking can be saved here', (
      tester,
    ) async {
      serve(guests: const []);
      const jo = Guest(firstName: 'Jo', lastName: 'Reyes');
      when(() => repo.addAll('b1', [jo])).thenThrow(const NetworkException());
      await open(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BookingGuestsPage)),
      );
      await container.read(unsavedGuestsProvider.notifier).save('b1', [jo]);
      await tester.pumpAndSettle();
      expect(find.text("1 guest isn't saved yet"), findsOneWidget);

      when(() => repo.addAll('b1', [jo], retry: true)).thenAnswer(
        (_) async => serve(
          guests: const [Guest(id: 'a2', firstName: 'Jo', lastName: 'Reyes')],
        ),
      );
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text("1 guest isn't saved yet"), findsNothing);
      expect(find.text('Jo Reyes'), findsOneWidget);
    });
  });
}
