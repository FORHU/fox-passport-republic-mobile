import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/notifications/domain/entities/user_notification.dart';
import 'package:flutter_template/features/notifications/domain/notification_route.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_event_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/public_events/public_event.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGuests extends Mock implements GuestsRepository {}

class _MockVisibility extends Mock implements VisibilityRepository {}

class _MockEvents extends Mock implements PublicEventsRepository {}

class _MockApi extends Mock implements ApiService {}

const _invited = Guest(id: 'g1', firstName: 'Mika', lastName: 'Santos');

Guest _joiner(String id, String name, {bool asked = false, bool? stays}) =>
    Guest(
      id: id,
      firstName: name,
      lastName: 'Joiner',
      answer: GuestAnswer.accepted,
      joinedAt: DateTime(2026, 12, 2),
      askedToStay: asked,
      stays: stays,
    );

void main() {
  setUpAll(() {
    registerFallbackValue(const EventVisibility());
    // The event page reads the web link for sharing (mobile#577).
    AppConfig.instance = const AppConfig.prod();
  });

  group('reading', () {
    test('a guest who joined, was asked and said they stay', () {
      final guest = Guest.fromJson(const {
        'id': 'a1',
        'firstName': 'Ana',
        'lastName': 'Guest',
        'joinedAt': '2026-12-02T01:00:00.000Z',
        'askedToStayAt': '2026-12-03T01:00:00.000Z',
        'staysAfterPrivate': true,
      });
      expect(guest.joined, isTrue);
      expect(guest.askedToStay, isTrue);
      expect(guest.stays, isTrue);
      final added =
          Guest.fromJson(const {'firstName': 'Mika', 'lastName': 'S'});
      expect(added.joined, isFalse);
      expect(added.stays, isNull);
    });

    test('who can come, as the server answers it', () async {
      final api = _MockApi();
      when(() => api.get('/bookings/b1/visibility')).thenAnswer(
        (_) async => {
          'data': {
            'visibility': 'public',
            'name': 'Party',
            'description': 'Fun',
            'openSpots': 3,
            'leftCount': 2,
          },
        },
      );
      final v = await VisibilityRepository(api).fetch('b1');
      expect(v.isPublic, isTrue);
      expect(v.openSpots, 3);
      expect(v.leftCount, 2);
      // Read only: never sent back when saving.
      expect(v.toJson().containsKey('leftCount'), isFalse);
    });

    test('answering posts stay', () async {
      final api = _MockApi();
      when(() => api.post(any(), any())).thenAnswer((_) async => null);
      await PublicEventsRepository(api).answer('b1', stay: false);
      verify(() => api.post('/bookings/public/b1/answer', {'stay': false}))
          .called(1);
    });

    test('the "now private" notification opens the event', () {
      final n = UserNotification.fromJson(const {
        'id': 'n1',
        'type': 'PUBLIC_EVENT_TURNED_PRIVATE',
        'title': 'An event you joined is now private',
        'message': 'Still going?',
        'createdAt': '2026-12-02T01:00:00.000Z',
        'metadata': {'bookingId': 'b1', 'link': '/booking/b1'},
      });
      expect(n.link, '/free-events/b1');
      expect(notificationRoute(n.link), RouteNames.publicEvent('b1'));
    });
  });

  group("the citizen's guest list", () {
    late _MockGuests guests;
    late _MockVisibility visibility;

    setUp(() {
      guests = _MockGuests();
      visibility = _MockVisibility();
    });

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            guestsRepositoryProvider.overrideWithValue(guests),
            visibilityRepositoryProvider.overrideWithValue(visibility),
            publicEventsEnabledProvider.overrideWithValue(true),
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

    BookingGuests list(List<Guest> people) =>
        BookingGuests(guests: people, capacity: 8, isMine: true);

    testWidgets('a public event: spots taken, people who joined, make private',
        (tester) async {
      var public = true;
      when(() => guests.fetch('b1'))
          .thenAnswer((_) async => list([_invited, _joiner('j1', 'Kai')]));
      when(() => visibility.fetch('b1')).thenAnswer(
        (_) async => EventVisibility(isPublic: public, openSpots: 3),
      );
      when(() => visibility.save('b1', any())).thenAnswer((_) async {
        public = false;
      });
      await pump(tester);

      expect(find.text('Public'), findsOneWidget);
      expect(find.text('1 of 4 open spots taken'), findsOneWidget);
      expect(find.text('People who joined'), findsOneWidget);
      expect(find.text('Kai Joiner'), findsOneWidget);
      expect(find.text('Joined'), findsOneWidget);
      expect(find.text('Mika Santos'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Make private'));
      await tester.pumpAndSettle();
      expect(find.text('Make this event private?'), findsOneWidget);
      expect(
        find.textContaining('the 1 person who joined'),
        findsOneWidget,
      );
      await tester.tap(find.text('Keep public'));
      await tester.pumpAndSettle();
      verifyNever(() => visibility.save(any(), any()));

      await tester.tap(find.widgetWithText(TextButton, 'Make private'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make private').last);
      await tester.pump();
      verify(
        () => visibility.save('b1', const EventVisibility()),
      ).called(1);
      expect(find.text('Your event is private now.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));
      expect(find.text('Private'), findsOneWidget);
    });

    testWidgets('once private: who stays and who has not answered',
        (tester) async {
      when(() => guests.fetch('b1')).thenAnswer(
        (_) async => list([
          _joiner('j1', 'Kai', asked: true, stays: true),
          _joiner('j2', 'Rin', asked: true),
        ]),
      );
      when(() => visibility.fetch('b1'))
          .thenAnswer((_) async => const EventVisibility());
      await pump(tester);

      expect(find.text('Private'), findsOneWidget);
      expect(
        find.text('Nobody new can join. We asked the 2 who joined.'),
        findsOneWidget,
      );
      expect(find.text('Staying'), findsNWidgets(2));
      expect(find.text('No answer yet'), findsNWidgets(2));
      expect(find.text('Make private'), findsNothing);
    });

    testWidgets('shows how many left on their own (mobile#577)',
        (tester) async {
      when(() => guests.fetch('b1'))
          .thenAnswer((_) async => list([_joiner('j1', 'Kai')]));
      when(() => visibility.fetch('b1')).thenAnswer(
        (_) async =>
            const EventVisibility(isPublic: true, openSpots: 3, leftCount: 2),
      );
      await pump(tester);
      expect(find.text('2 people left'), findsOneWidget);
    });

    testWidgets('says nothing about leaving when nobody left', (tester) async {
      when(() => guests.fetch('b1'))
          .thenAnswer((_) async => list([_joiner('j1', 'Kai')]));
      when(() => visibility.fetch('b1')).thenAnswer(
        (_) async => const EventVisibility(isPublic: true, openSpots: 3),
      );
      await pump(tester);
      expect(find.byKey(const Key('people-left')), findsNothing);
    });

    testWidgets('a private event nobody joined shows nothing new',
        (tester) async {
      when(() => guests.fetch('b1')).thenAnswer((_) async => list([_invited]));
      when(() => visibility.fetch('b1'))
          .thenAnswer((_) async => const EventVisibility());
      await pump(tester);
      expect(find.text('Private'), findsNothing);
      expect(find.text('People who joined'), findsNothing);
    });
  });

  group('the person who joined', () {
    late _MockEvents repo;

    setUp(() => repo = _MockEvents());

    PublicEvent event({bool asked = false, bool? stays}) => PublicEvent(
          id: 'b1',
          name: 'Rooftop party',
          description: 'Fun',
          startAt: DateTime(2026, 12, 19, 18),
          endAt: null,
          spotsLeft: 0,
          joined: true,
          ticketCode: 'TKT-1',
          address: '7 Secret Street',
          isPublic: false,
          askedToStay: asked,
          stays: stays,
          houseRules: 'Side entrance only',
        );

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            publicEventsRepositoryProvider.overrideWithValue(repo),
            publicEventsEnabledProvider.overrideWithValue(true),
            currentUserIdProvider.overrideWithValue('me'),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PublicEventPage(eventId: 'b1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('is asked whether they still go, and keeps the spot',
        (tester) async {
      var stays = false;
      when(() => repo.find('b1')).thenAnswer(
        (_) async => event(asked: !stays, stays: stays ? true : null),
      );
      when(() => repo.answer('b1', stay: true)).thenAnswer((_) async {
        stays = true;
      });
      when(() => repo.list()).thenAnswer((_) async => []);
      await pump(tester);

      expect(find.text('Do you still want to come?'), findsOneWidget);
      expect(find.text('House rules'), findsOneWidget);
      expect(find.text('Side entrance only'), findsOneWidget);
      await tester.tap(find.text('Keep my spot'));
      await tester.pumpAndSettle();
      verify(() => repo.answer('b1', stay: true)).called(1);
      expect(find.text('Do you still want to come?'), findsNothing);
      expect(
        find.text("You're still going. Your ticket works as before."),
        findsOneWidget,
      );
    });

    testWidgets('can leave instead', (tester) async {
      when(() => repo.find('b1')).thenAnswer((_) async => event(asked: true));
      when(() => repo.answer('b1', stay: false)).thenAnswer((_) async {});
      when(() => repo.list()).thenAnswer((_) async => []);
      await pump(tester);
      await tester.tap(find.text('Leave event'));
      await tester.pump();
      verify(() => repo.answer('b1', stay: false)).called(1);
      expect(find.text('You gave up your spot.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });
  });
}
