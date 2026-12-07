import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockRepo extends Mock implements GuestsRepository {}

void main() {
  group('checking a guest in', () {
    test('sends the guest code, trimmed, and gives back the name', () async {
      final api = _MockApi();
      when(() => api.patch(any(), any())).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'bookingId': 'b1',
            'id': 'a1',
            'firstName': 'Jo',
            'lastName': 'Reyes',
            'inviteStatus': 'accepted',
            'checkedIn': true,
          },
        },
      );

      final name = await GuestsRepository(api, 'u1').checkIn('  G-1 ');

      expect(name, 'Jo Reyes');
      verify(
        () => api.patch('/bookings/attendees/check-in', {'ticketCode': 'G-1'}),
      ).called(1);
    });

    test('no name when the server sends none', () async {
      final api = _MockApi();
      when(() => api.patch(any(), any())).thenAnswer((_) async => null);

      expect(await GuestsRepository(api, 'u1').checkIn('G-1'), isNull);
    });
  });

  group('a checked-in booking', () {
    test('says which booking and how many guests it has', () {
      final result = CheckInResult.fromJson(const {
        'success': true,
        'data': {'id': 'b1', 'attendees': <Object?>[], 'attendeeCount': 3},
      });
      expect(result.bookingId, 'b1');
      expect(result.guestCount, 3);
    });

    test('counts the guests it sent when there is no count', () {
      final result = CheckInResult.fromJson(const {
        'data': {
          'id': 'b1',
          'attendees': [
            {'id': 'a1'},
            {'id': 'a2'},
          ],
        },
      });
      expect(result.guestCount, 2);
    });

    test('no booking and no guests from an older answer', () {
      final result = CheckInResult.fromJson(const {'message': 'Checked in'});
      expect(result.bookingId, isNull);
      expect(result.guestCount, 0);
    });
  });

  group('the door list', () {
    late _MockRepo repo;
    var scans = 0;
    String? scanned;

    setUp(() {
      repo = _MockRepo();
      scans = 0;
      scanned = 'G-1';
    });

    const jo = Guest(
      id: 'a1',
      firstName: 'Jo',
      lastName: 'Reyes',
      email: 'jo@example.com',
      answer: GuestAnswer.accepted,
    );

    Future<void> show(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            guestsRepositoryProvider.overrideWithValue(repo),
            currentUserIdProvider.overrideWithValue('door'),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DoorGuestListPage(
              bookingId: 'b1',
              scan: (_) async {
                scans++;
                return scanned;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows who is on a closed list, without emails', (
      tester,
    ) async {
      when(() => repo.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(
          guests: [
            jo,
            Guest(firstName: 'Ana', lastName: 'Cruz', checkedIn: true),
          ],
          capacity: 4,
          locked: true,
        ),
      );
      await show(tester);

      expect(find.text('Jo Reyes'), findsOneWidget);
      expect(find.text('Coming'), findsOneWidget);
      expect(find.text('Ana Cruz'), findsOneWidget);
      expect(find.text('Checked in'), findsOneWidget);
      expect(find.text('jo@example.com'), findsNothing);
      expect(find.text('2 OF 4'), findsOneWidget);
    });

    testWidgets('says an open list has nothing to show yet', (tester) async {
      when(() => repo.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(guests: [], capacity: 4, total: 2),
      );
      await show(tester);

      expect(
        find.text(
          "The guest list is still open. You'll see the names once it is "
          'closed.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a scanned guest is checked in and the list read again', (
      tester,
    ) async {
      var reads = 0;
      when(() => repo.fetch('b1')).thenAnswer((_) async {
        reads++;
        return BookingGuests(
          guests: [if (reads == 1) jo else jo.copyCheckedIn()],
          capacity: 4,
          locked: true,
        );
      });
      when(() => repo.checkIn('G-1')).thenAnswer((_) async => 'Jo Reyes');
      await show(tester);

      await tester.tap(find.text("Scan a guest's ticket"));
      await tester.pumpAndSettle();

      expect(scans, 1);
      verify(() => repo.checkIn('G-1')).called(1);
      expect(reads, 2);
      expect(find.text('Jo Reyes is checked in.'), findsOneWidget);
      expect(find.text('Checked in'), findsOneWidget);
    });

    testWidgets('backing out of the camera checks nobody in', (tester) async {
      scanned = null;
      when(() => repo.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(guests: [jo], capacity: 4),
      );
      await show(tester);

      await tester.tap(find.text("Scan a guest's ticket"));
      await tester.pumpAndSettle();

      expect(scans, 1);
      verifyNever(() => repo.checkIn(any()));
    });

    testWidgets('a typed code works, and an empty one is not sent', (
      tester,
    ) async {
      when(() => repo.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(guests: [jo], capacity: 4),
      );
      when(() => repo.checkIn('G-2')).thenAnswer((_) async => null);
      await show(tester);

      await tester.tap(find.text('Check in guest'));
      await tester.pumpAndSettle();
      verifyNever(() => repo.checkIn(any()));

      await tester.enterText(find.byType(TextFormField), 'G-2');
      await tester.tap(find.text('Check in guest'));
      await tester.pumpAndSettle();

      verify(() => repo.checkIn('G-2')).called(1);
      expect(find.text('Guest checked in.'), findsOneWidget);
      expect(scans, 0);
    });

    testWidgets("shows the server's reason when it refuses", (tester) async {
      when(() => repo.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(guests: [jo], capacity: 4),
      );
      when(() => repo.checkIn(any())).thenThrow(
        const ServerException('Attendee already checked in'),
      );
      await show(tester);

      await tester.tap(find.text("Scan a guest's ticket"));
      await tester.pumpAndSettle();

      expect(find.text('Attendee already checked in'), findsOneWidget);
    });

    testWidgets('a general message when the refusal says nothing', (
      tester,
    ) async {
      when(() => repo.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(guests: [jo], capacity: 4),
      );
      when(() => repo.checkIn(any())).thenThrow(Exception('socket'));
      await show(tester);

      await tester.tap(find.text("Scan a guest's ticket"));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "We couldn't check that guest in. Check the code and try again.",
        ),
        findsOneWidget,
      );
      expect(find.textContaining('socket'), findsNothing);
    });

    testWidgets('a list that does not load can be tried again', (
      tester,
    ) async {
      var reads = 0;
      when(() => repo.fetch('b1')).thenAnswer((_) async {
        if (++reads == 1) throw const ServerException('Forbidden');
        return const BookingGuests(guests: [jo], capacity: 4, locked: true);
      });
      await show(tester);

      expect(find.text("We couldn't load the guest list"), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Jo Reyes'), findsOneWidget);
    });
  });
}

extension on Guest {
  Guest copyCheckedIn() => Guest(
        id: id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        answer: answer,
        checkedIn: true,
      );
}
