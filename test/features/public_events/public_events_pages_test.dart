import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_event_page.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_events_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/public_events/public_event.dart';
import 'package:flutter_template/shared/public_events/public_event_widgets.dart';
import 'package:flutter_template/shared/public_events/public_events_repository.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements PublicEventsRepository {}

PublicEvent _event({
  String id = 'b1',
  String name = 'Rooftop party',
  int spots = 3,
  bool joined = false,
}) =>
    PublicEvent(
      id: id,
      name: name,
      description: 'Local singers and an open mic.',
      startAt: DateTime(2026, 12, 19, 18),
      endAt: DateTime(2026, 12, 19, 23),
      spotsLeft: spots,
      placeName: 'Public hall',
      city: 'Cebu City',
      hostFirstName: 'Olga',
      joined: joined,
      ticketCode: joined ? 'TKT-ABCD1234' : null,
      address: joined ? '7 Secret Street' : null,
    );

void main() {
  late _MockRepo repo;

  setUp(() {
    repo = _MockRepo();
  });

  Future<void> pump(
    WidgetTester tester, {
    String start = RouteNames.publicEvents,
    Widget? home,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: home == null ? start : '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(body: home ?? const SizedBox()),
        ),
        GoRoute(
          path: RouteNames.publicEvents,
          builder: (_, __) => const PublicEventsPage(),
        ),
        GoRoute(
          path: '/free-events/:id',
          builder: (_, state) =>
              PublicEventPage(eventId: state.pathParameters['id']!),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          publicEventsRepositoryProvider.overrideWithValue(repo),
          publicEventsEnabledProvider.overrideWithValue(true),
          currentUserIdProvider.overrideWithValue('me'),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('the list', () {
    testWidgets('shows each event and opens it', (tester) async {
      when(() => repo.list()).thenAnswer(
        (_) async => [_event(), _event(id: 'b2', name: 'Film night', spots: 0)],
      );
      when(() => repo.find('b1')).thenAnswer((_) async => _event());
      await pump(tester);

      expect(find.text('Free events to join'), findsOneWidget);
      expect(find.text('Rooftop party'), findsOneWidget);
      expect(find.text('Public hall, Cebu City'), findsNWidgets(2));
      expect(find.text('Free · 3 spots left'), findsOneWidget);
      expect(find.text('Free · Full'), findsOneWidget);

      await tester.tap(find.text('Rooftop party'));
      await tester.pumpAndSettle();
      expect(find.text('Join event'), findsOneWidget);
    });

    testWidgets('says so when there are none', (tester) async {
      when(() => repo.list()).thenAnswer((_) async => []);
      await pump(tester);
      expect(find.text('No free events here yet'), findsOneWidget);
    });

    testWidgets('offers a retry when it fails', (tester) async {
      var calls = 0;
      when(() => repo.list()).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const NetworkException();
        return [_event()];
      });
      await pump(tester);
      expect(find.text("We couldn't load free events."), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Rooftop party'), findsOneWidget);
    });
  });

  group('one event', () {
    Future<void> open(WidgetTester tester) =>
        pump(tester, start: RouteNames.publicEvent('b1'));

    testWidgets('shows the details, no address, and joins', (tester) async {
      var joined = false;
      when(() => repo.find('b1'))
          .thenAnswer((_) async => _event(joined: joined));
      when(() => repo.join('b1')).thenAnswer((_) async {
        joined = true;
        return _event(joined: true, spots: 2);
      });
      when(() => repo.list()).thenAnswer((_) async => []);
      await open(tester);

      expect(find.text('Rooftop party'), findsOneWidget);
      expect(find.text('Olga'), findsOneWidget);
      expect(find.text('Public hall, Cebu City'), findsOneWidget);
      expect(find.text('Full address after you join'), findsOneWidget);
      expect(find.text('3 open spots left'), findsOneWidget);
      expect(find.text('Local singers and an open mic.'), findsOneWidget);
      expect(find.textContaining('7 Secret Street'), findsNothing);

      await tester.tap(find.text('Join event'));
      await tester.pumpAndSettle();
      verify(() => repo.join('b1')).called(1);
      expect(find.text("You're going"), findsOneWidget);
      expect(find.text('TKT-ABCD1234'), findsOneWidget);
      expect(find.text('Public hall, 7 Secret Street'), findsOneWidget);
      expect(find.text("I can't go anymore"), findsOneWidget);
      expect(find.text('Join event'), findsNothing);
    });

    testWidgets("shows the server's refusal when joining fails",
        (tester) async {
      when(() => repo.find('b1')).thenAnswer((_) async => _event());
      when(() => repo.join('b1')).thenThrow(
        const ServerException(
          "You're already on this event's guest list.",
          statusCode: 409,
        ),
      );
      when(() => repo.list()).thenAnswer((_) async => []);
      await open(tester);
      await tester.tap(find.text('Join event'));
      await tester.pump();
      expect(
        find.text("You're already on this event's guest list."),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });

    testWidgets('a full event points to the others', (tester) async {
      when(() => repo.find('b1')).thenAnswer((_) async => _event(spots: 0));
      when(() => repo.list()).thenAnswer((_) async => [_event(id: 'b2')]);
      await open(tester);
      expect(find.text('All open spots are taken.'), findsOneWidget);
      expect(find.text('Join event'), findsNothing);
      await tester.tap(find.text('See other events'));
      await tester.pumpAndSettle();
      expect(find.text('Free events to join'), findsOneWidget);
    });

    testWidgets('gives the spot up after a confirmation', (tester) async {
      var joined = true;
      when(() => repo.find('b1'))
          .thenAnswer((_) async => _event(joined: joined));
      when(() => repo.leave('b1')).thenAnswer((_) async => joined = false);
      when(() => repo.list()).thenAnswer((_) async => []);
      await open(tester);

      await tester.tap(find.text("I can't go anymore"));
      await tester.pumpAndSettle();
      expect(find.text('Give up your spot?'), findsOneWidget);
      await tester.tap(find.text('Keep my spot'));
      await tester.pumpAndSettle();
      verifyNever(() => repo.leave(any()));

      await tester.tap(find.text("I can't go anymore"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Give up my spot'));
      await tester.pump();
      verify(() => repo.leave('b1')).called(1);
      expect(find.text('You gave up your spot.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));
      expect(find.text('Join event'), findsOneWidget);
    });

    testWidgets('says an event that is gone is gone', (tester) async {
      when(() => repo.find('b1')).thenThrow(
        const ServerException('Event not found', statusCode: 404),
      );
      await open(tester);
      expect(find.text("This event isn't available any more."), findsOneWidget);
    });
  });

  group("Home's row", () {
    Widget row() => FreeEventsRow(
          title: (onSeeAll) => TextButton(
            onPressed: onSeeAll,
            child: const Text('Free events heading'),
          ),
        );

    testWidgets('shows the events and opens the list', (tester) async {
      when(() => repo.list()).thenAnswer((_) async => [_event()]);
      await pump(tester, home: row());
      expect(find.text('Free events heading'), findsOneWidget);
      expect(find.text('Rooftop party'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      await tester.tap(find.text('Free events heading'));
      await tester.pumpAndSettle();
      expect(find.text('Free events to join'), findsOneWidget);
    });

    testWidgets('takes no room when there are none', (tester) async {
      when(() => repo.list()).thenAnswer((_) async => []);
      await pump(tester, home: row());
      expect(find.text('Free events heading'), findsNothing);
    });
  });
}
