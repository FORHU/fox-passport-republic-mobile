import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/tickets/presentation/pages/tickets_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_tile.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget _app({
  List<Ticket> upcoming = const [],
  List<Ticket> past = const [],
  List<ItemBookingRecord> itemBookings = const [],
}) {
  return ProviderScope(
    overrides: [
      availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
      upcomingTicketsProvider.overrideWith((ref) async => upcoming),
      pastTicketsProvider.overrideWith((ref) async => past),
      myItemBookingsProvider.overrideWith((ref) async => itemBookings),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TicketsPage(),
    ),
  );
}

void main() {
  ItemBookingRecord item(
    String id,
    DateTime date, {
    String status = 'confirmed',
  }) =>
      ItemBookingRecord(
        id: id,
        kind: 'asset',
        title: id,
        start: date,
        end: date.add(const Duration(days: 1)),
        status: status,
        total: 100,
        currency: 'PHP',
        userId: 'citizen',
        ownerId: 'supplier',
      );

  testWidgets(
    'item bookings appear under upcoming and history by status/date',
    (tester) async {
      final now = DateUtils.dateOnly(DateTime.now());
      await tester.pumpWidget(
        _app(
          itemBookings: [
            item('future-gear', now.add(const Duration(days: 5))),
            item('past-service', now.subtract(const Duration(days: 5))),
            item(
              'cancelled-gear',
              now.add(const Duration(days: 5)),
              status: 'cancelled',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('item-booking-future-gear')), findsOneWidget);
      expect(find.byKey(const Key('item-booking-past-service')), findsNothing);
      expect(
        find.byKey(const Key('item-booking-cancelled-gear')),
        findsNothing,
      );

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('item-booking-future-gear')), findsNothing);
      expect(
        find.byKey(const Key('item-booking-past-service')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('item-booking-cancelled-gear')),
        findsOneWidget,
      );

      final visible = find.byType(ItemBookingTile).evaluate().map((element) {
        return (element.widget as ItemBookingTile).booking.id;
      }).toList();
      expect(visible, ['cancelled-gear', 'past-service']);
    },
  );

  testWidgets('the next booking is a Next up card with its pass and way', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(upcoming: [Ticket.sample()]));
    await tester.pumpAndSettle();

    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('NEXT UP'), findsOneWidget);
    expect(find.text('Sky Hall'), findsOneWidget);
    expect(find.textContaining('Confirmed'), findsOneWidget);
    expect(find.text('Show pass'), findsOneWidget);
    expect(find.text('Add to wallet'), findsNothing);
    expect(find.text('Directions'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Show pass opens the booking: code, then numbered sections', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(upcoming: [Ticket.sample()]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show pass'));
    await tester.pumpAndSettle();

    expect(find.text('Your booking'), findsOneWidget);
    expect(find.text('Booking FXP-0000-SAMPLE'), findsOneWidget);
    expect(find.text('01'), findsOneWidget);
    expect(find.text('Your pass'), findsOneWidget);
    expect(find.text('02'), findsOneWidget);
    expect(find.text('Getting there'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the History tab shows an empty message when there are none', (
    tester,
  ) async {
    await tester.pumpWidget(_app(upcoming: [Ticket.sample()]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('No past bookings yet'), findsOneWidget);
    expect(find.byIcon(Icons.history), findsOneWidget);
    expect(find.text('Sky Hall'), findsNothing);
  });

  testWidgets('Upcoming with no bookings shows an icon and Browse events', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('No upcoming bookings yet'), findsOneWidget);
    expect(find.byIcon(Icons.event_available_outlined), findsOneWidget);
    expect(find.text('Browse events'), findsOneWidget);
  });

  group('Search is pushed over Bookings', () {
    Widget routed() => ProviderScope(
          overrides: [
            availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
            upcomingTicketsProvider.overrideWith((ref) async => const []),
            pastTicketsProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const TicketsPage(),
                ),
                GoRoute(
                  path: RouteNames.search,
                  builder: (context, state) => Scaffold(
                    appBar: AppBar(),
                    body: const Text('Search page'),
                  ),
                ),
              ],
            ),
          ),
        );

    testWidgets('Browse events opens Search and Back returns to Bookings', (
      tester,
    ) async {
      await tester.pumpWidget(routed());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Browse events'));
      await tester.pumpAndSettle();
      expect(find.text('Search page'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Search page'), findsNothing);
      expect(find.text('Bookings'), findsOneWidget);
      expect(find.text('No upcoming bookings yet'), findsOneWidget);
    });

    testWidgets('the header search icon opens Search and Back returns', (
      tester,
    ) async {
      await tester.pumpWidget(routed());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Search page'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Bookings'), findsOneWidget);
    });
  });

  testWidgets('Next up has the three shortcuts and Manage booking', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final soon = DateTime.now().add(const Duration(days: 2));
    final ticket = Ticket(
      id: 't1',
      eventName: 'Golden Hour Rooftop',
      startAt: soon,
      endAt: soon.add(const Duration(hours: 4)),
      status: 'confirmed',
      city: 'Pasig',
      guestCount: 2,
      isSample: true,
      templateId: 'tpl1',
      venueName: 'Capitol Commons',
    );
    await tester.pumpWidget(_app(upcoming: [ticket]));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('next-up-card')), findsOneWidget);
    expect(find.textContaining('Starts in'), findsOneWidget);
    expect(find.textContaining('Capitol Commons'), findsOneWidget);
    for (final key in [
      'next-up-directions',
      'next-up-guests',
      'next-up-perks',
      'next-up-manage',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('History cards say Attended, with rate and book again', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final then = DateTime.now().subtract(const Duration(days: 9));
    final past = [
      Ticket(
        id: 'p1',
        eventName: 'Lantern Night Market',
        startAt: then,
        endAt: then.add(const Duration(hours: 3)),
        status: 'completed',
        guestCount: 3,
        templateId: 'tpl1',
      ),
      Ticket(
        id: 'p2',
        eventName: 'Indie Night Live',
        startAt: then,
        endAt: then.add(const Duration(hours: 3)),
        status: 'cancelled',
      ),
    ];
    await tester.pumpWidget(_app(past: past));
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Attended'), findsOneWidget);
    expect(find.text('Rate the night'), findsOneWidget);
    expect(find.byKey(const Key('history-again-p1')), findsOneWidget);
    // A cancelled booking can be opened, and has no package to book again.
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const Key('history-primary-p2')), findsOneWidget);
    expect(find.text('View booking'), findsOneWidget);
    expect(find.byKey(const Key('history-again-p2')), findsNothing);
  });

  group('gear and service bookings', () {
    testWidgets('are not under "No upcoming bookings yet"', (tester) async {
      final now = DateUtils.dateOnly(DateTime.now());
      await tester.pumpWidget(
        _app(itemBookings: [item('speaker', now.add(const Duration(days: 3)))]),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('item-booking-speaker')), findsOneWidget);
      expect(find.text('No upcoming bookings yet'), findsNothing);
    });

    testWidgets('that failed to load say so and can be asked for again', (
      tester,
    ) async {
      final now = DateUtils.dateOnly(DateTime.now());
      var loads = 0;
      await tester.pumpWidget(
        ProviderScope(
          // Riverpod would try again by itself; here the person does.
          retry: (_, __) => null,
          overrides: [
            availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
            upcomingTicketsProvider.overrideWith((ref) async => const []),
            pastTicketsProvider.overrideWith((ref) async => const []),
            myItemBookingsProvider.overrideWith((ref) async {
              loads++;
              if (loads == 1) throw Exception('offline');
              return [item('speaker', now.add(const Duration(days: 3)))];
            }),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TicketsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final failed = find.byKey(const Key('item-bookings-failed'));
      expect(loads, 1);
      expect(failed, findsOneWidget);
      await tester.ensureVisible(failed);
      await tester.tap(
        find.descendant(of: failed, matching: find.text('Try again')),
      );
      await tester.pumpAndSettle();

      expect(loads, 2);
      expect(failed, findsNothing);
      expect(find.byKey(const Key('item-booking-speaker')), findsOneWidget);
    });
  });
}
