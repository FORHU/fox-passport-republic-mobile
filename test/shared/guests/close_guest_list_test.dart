import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockRepo extends Mock implements GuestsRepository {}

const _mika = Guest(
  id: 'a1',
  firstName: 'Mika',
  lastName: 'Santos',
  email: 'mika@example.com',
);

const _close = 'Close the list';
const _reopen = 'Reopen the list';

Map<String, dynamic> _booking({
  String status = 'confirmed',
  Duration startsIn = const Duration(days: 3),
  List<Map<String, dynamic>> attendees = const [],
  int? count,
  bool locked = false,
  String userId = 'me',
}) =>
    {
      'data': {
        'id': 'b1',
        'userId': userId,
        'status': status,
        'startAt': DateTime.now().add(startsIn).toUtc().toIso8601String(),
        'guestCount': 5,
        'isGuestListLocked': locked,
        'attendees': attendees,
        if (count != null) 'attendeeCount': count,
      },
    };

void main() {
  group('reading and closing', () {
    late _MockApi api;
    late GuestsRepository repo;

    setUp(() {
      api = _MockApi();
      repo = GuestsRepository(api, 'me');
      when(() => api.post(any(), any())).thenAnswer((_) async => null);
    });

    void serve(Map<String, dynamic> body) =>
        when(() => api.get('/bookings/b1')).thenAnswer((_) async => body);

    test('takes nobody off once the event starts, but can still add', () async {
      serve(_booking(startsIn: const Duration(hours: -1)));
      final started = await repo.fetch('b1');
      expect(started.canEdit, isTrue);
      expect(started.canRemove, isFalse);

      serve(_booking());
      expect((await repo.fetch('b1')).canRemove, isTrue);
    });

    for (final status in ['cancelled', 'completed']) {
      test('a $status booking leaves the list to read only', () async {
        serve(_booking(status: status));
        final list = await repo.fetch('b1');
        expect(list.canEdit, isFalse);
        expect(list.canRemove, isFalse);
      });
    }

    test('closes and reopens', () async {
      await repo.setLocked('b1', locked: true);
      await repo.setLocked('b1', locked: false);
      verifyInOrder([
        () => api.post('/bookings/b1/finalize'),
        () => api.post('/bookings/b1/reopen-guests'),
      ]);
    });

    test('reads answers, who is checked in, and how many there are', () async {
      serve(
        _booking(
          locked: true,
          userId: 'other',
          count: 4,
          attendees: [
            {
              'id': 'a1',
              'firstName': 'Mika',
              'lastName': 'Santos',
              'inviteStatus': 'accepted',
              'checkedIn': true,
            },
            {'id': 'a2', 'firstName': 'Jo', 'lastName': 'Reyes'},
          ],
        ),
      );
      final list = await repo.fetch('b1');
      expect(list.guests[0].answer, GuestAnswer.accepted);
      expect(list.guests[0].checkedIn, isTrue);
      expect(list.guests[1].answer, GuestAnswer.pending);
      expect(list.count, 4);
      expect(list.canLock, isFalse);
    });

    test('an older API without a count uses the guests it sent', () async {
      serve(
        _booking(
          attendees: [
            {'id': 'a2', 'firstName': 'Jo', 'lastName': 'Reyes'},
          ],
        ),
      );
      expect((await repo.fetch('b1')).count, 1);
    });

    test('can be closed only on a live booking that has not started', () async {
      serve(_booking());
      expect((await repo.fetch('b1')).canLock, isTrue);
      serve(_booking(status: 'pending'));
      expect((await repo.fetch('b1')).canLock, isTrue);
      serve(_booking(status: 'cancelled'));
      expect((await repo.fetch('b1')).canLock, isFalse);
      serve(_booking(startsIn: const Duration(hours: -1)));
      expect((await repo.fetch('b1')).canLock, isFalse);
      serve(_booking(userId: 'other'));
      expect((await repo.fetch('b1')).canLock, isFalse);
    });
  });

  group('on the page', () {
    late _MockRepo repo;

    setUp(() => repo = _MockRepo());

    void serve({
      List<Guest> guests = const [_mika],
      bool locked = false,
      bool isMine = true,
      bool open = true,
      int? count,
    }) =>
        when(() => repo.fetch('b1')).thenAnswer(
          (_) async => BookingGuests(
            guests: guests,
            capacity: 5,
            locked: locked,
            isMine: isMine,
            open: open,
            total: count,
          ),
        );

    Future<void> show(
      WidgetTester tester, {
      double width = 400,
      double text = 1,
    }) async {
      tester.view
        ..physicalSize = Size(width, 1600)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            guestsRepositoryProvider.overrideWithValue(repo),
            currentUserIdProvider.overrideWithValue('me'),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BookingGuestsPage(bookingId: 'b1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder button(String label) => find.widgetWithText(OutlinedButton, label);
    Finder inDialog(String label) => find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(label),
        );

    testWidgets('closes after saying what that does', (tester) async {
      serve();
      when(() => repo.setLocked('b1', locked: true))
          .thenAnswer((_) async => serve(locked: true));
      await show(tester);

      await tester.tap(button(_close));
      await tester.pumpAndSettle();
      expect(find.textContaining('but not their emails'), findsOneWidget);
      await tester.tap(inDialog('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repo.setLocked(any(), locked: any(named: 'locked')));

      await tester.tap(button(_close));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(_close));
      await tester.pumpAndSettle();
      verify(() => repo.setLocked('b1', locked: true)).called(1);
      expect(
        find.text('This guest list is closed. The host can see the names.'),
        findsOneWidget,
      );
      expect(button('Add a guest'), findsNothing);
      expect(find.byTooltip('Remove Mika Santos'), findsNothing);
      // Still the citizen's own list: emails stay.
      expect(find.text('mika@example.com'), findsOneWidget);
    });

    testWidgets('reopens, and can be changed again', (tester) async {
      serve(locked: true);
      when(() => repo.setLocked('b1', locked: false))
          .thenAnswer((_) async => serve());
      await show(tester);
      await tester.tap(button(_reopen));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(_reopen));
      await tester.pumpAndSettle();
      expect(button('Add a guest'), findsOneWidget);
      expect(button(_close), findsOneWidget);
    });

    testWidgets('says so when the server refuses', (tester) async {
      serve();
      when(() => repo.setLocked('b1', locked: true)).thenThrow(
        const ServerException(
          'This guest list can no longer be changed',
          statusCode: 409,
        ),
      );
      await show(tester);
      await tester.tap(button(_close));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(_close));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('This guest list can no longer be changed'),
        findsOneWidget,
      );
      expect(button(_close), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('waits for guests that are not saved', (tester) async {
      serve();
      const jo = Guest(firstName: 'Jo', lastName: 'Reyes');
      when(() => repo.addAll('b1', [jo])).thenThrow(const NetworkException());
      await show(tester);
      await ProviderScope.containerOf(
        tester.element(find.byType(BookingGuestsPage)),
      ).read(unsavedGuestsProvider.notifier).save('b1', [jo]);
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(button(_close)).onPressed, isNull);
      expect(
        find.text('Save all your guests before you close the list.'),
        findsOneWidget,
      );
    });

    testWidgets('is not offered on an empty list, or once it started', (
      tester,
    ) async {
      serve(guests: const []);
      await show(tester);
      expect(button(_close), findsNothing);
    });

    testWidgets('a closed list of a started booking stays closed', (
      tester,
    ) async {
      serve(locked: true, open: false);
      await show(tester);
      expect(button(_reopen), findsNothing);
      expect(
        find.text("This guest list is closed and can't be changed."),
        findsOneWidget,
      );
    });

    testWidgets('the host sees names and answers on a closed list, no emails', (
      tester,
    ) async {
      serve(
        isMine: false,
        locked: true,
        guests: const [
          // Even if a server sends one.
          Guest(
            id: 'a1',
            firstName: 'Mika',
            lastName: 'Santos',
            email: 'mika@example.com',
            checkedIn: true,
            answer: GuestAnswer.accepted,
          ),
          Guest(
            id: 'a2',
            firstName: 'Jo',
            lastName: 'Reyes',
            answer: GuestAnswer.declined,
          ),
          Guest(
            id: 'a3',
            firstName: 'Al',
            lastName: 'Lim',
            answer: GuestAnswer.accepted,
          ),
        ],
      );
      await show(tester);
      expect(find.text('Guests'), findsOneWidget);
      expect(find.text('3 OF 5'), findsOneWidget);
      expect(find.text('Mika Santos'), findsOneWidget);
      expect(find.text('Checked in'), findsOneWidget);
      expect(find.text('Not coming'), findsOneWidget);
      expect(find.text('Coming'), findsOneWidget);
      expect(find.textContaining('@'), findsNothing);
      expect(button(_close), findsNothing);
      expect(button(_reopen), findsNothing);
      expect(find.byTooltip('Remove Mika Santos'), findsNothing);
    });

    testWidgets('the host sees nobody on an open list, only how many', (
      tester,
    ) async {
      // Even if a server sends them.
      serve(isMine: false, count: 2);
      await show(tester);
      expect(
        find.text(
          "The guest list is still open. You'll see the names once it is "
          'closed.',
        ),
        findsOneWidget,
      );
      expect(find.text('2 OF 5'), findsOneWidget);
      expect(find.text('Mika Santos'), findsNothing);
    });

    testWidgets('fits a narrow phone with large text', (tester) async {
      serve();
      await show(tester, width: 320, text: 2);
      expect(tester.takeException(), isNull);
      await tester.tap(button(_close));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
