import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/calendar/presentation/pages/calendar_page.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/presentation/pages/booked_event_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/calendar/calendar_entry.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockGuests extends Mock implements GuestsRepository {}

void main() {
  void size(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('the booked event page', () {
    Future<void> show(WidgetTester tester, {String? editable}) async {
      size(tester);
      final api = _MockApi();
      final guests = _MockGuests();
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'eventId': 'e1',
            'eventName': 'Garden wedding',
            'startAt': '2026-12-05T10:00:00Z',
            'endAt': '2026-12-05T15:00:00Z',
            'declinableBookingId': null,
            'editableBookingId': editable,
            'suppliers': <Object?>[],
          },
        },
      );
      when(() => guests.fetch('b1')).thenAnswer(
        (_) async => const BookingGuests(
          guests: [Guest(id: 'a1', firstName: 'Jo', lastName: 'Reyes')],
          capacity: 5,
          locked: true,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            spacesRepositoryProvider
                .overrideWithValue(SpacesRepository(api, 'u1')),
            guestsRepositoryProvider.overrideWithValue(guests),
            currentUserIdProvider.overrideWithValue('u1'),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BookedEventPage(eventId: 'e1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens the guest list of a live booking', (tester) async {
      await show(tester, editable: 'b1');
      await tester.tap(find.text('Guest list'));
      await tester.pumpAndSettle();
      expect(find.text('Jo Reyes'), findsOneWidget);
    });

    testWidgets('has none without a live booking', (tester) async {
      await show(tester);
      expect(find.text('Garden wedding'), findsOneWidget);
      expect(find.text('Guest list'), findsNothing);
    });
  });

  group('the calendar', () {
    CalendarEntry entry(String id, CalendarRole role) {
      final now = DateTime.now();
      return CalendarEntry(
        id: id,
        role: role,
        title: 'Garden wedding',
        start: DateTime(now.year, now.month, now.day, 19),
        end: DateTime(now.year, now.month, now.day, 23),
        status: 'pending',
      );
    }

    test('knows the event only on an entry the person hosts', () {
      expect(entry('event:e1', CalendarRole.host).hostedEventId, 'e1');
      expect(entry('event:e1', CalendarRole.organizer).hostedEventId, isNull);
      expect(entry('venue-event:e1', CalendarRole.venue).hostedEventId, isNull);
      expect(entry('event:', CalendarRole.host).hostedEventId, isNull);
    });

    Future<void> open(WidgetTester tester, CalendarEntry e) async {
      size(tester);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            calendarEntriesProvider.overrideWith((ref, range) async => [e]),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) =>
                      Scaffold(body: CalendarView(onOpenTickets: () {})),
                ),
                GoRoute(
                  path: RouteNames.bookedEvent('e1'),
                  builder: (_, __) => const Text('booked e1'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Garden wedding').last);
      await tester.pumpAndSettle();
    }

    testWidgets('opens an event the person hosts', (tester) async {
      await open(tester, entry('event:e1', CalendarRole.host));
      await tester.tap(find.text('Open event'));
      await tester.pumpAndSettle();
      expect(find.text('booked e1'), findsOneWidget);
    });

    testWidgets('not one they only help with', (tester) async {
      await open(tester, entry('event:e1', CalendarRole.organizer));
      expect(find.text('Open event'), findsNothing);
    });
  });
}
