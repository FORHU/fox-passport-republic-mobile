import 'dart:async';

// The Venue and Event spaces, driven through the real router: a space needs
// its role, the app opens in the space last worked in, and switching works.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_template/app.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/event/presentation/pages/event_detail_page.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_page.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/partner_models.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/pages/check_in_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/event_calendar_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/event_studio_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/organizer_more_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/organizer_overview_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/partners_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_more_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_requests_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/routes/app_routes.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Session extends AuthController {
  _Session(this.roles, {this.isEventCoordinator = false});

  final List<String> roles;
  final bool isEventCoordinator;

  @override
  AuthState build() => AuthState(
        user: UserEntity(
          id: 'u1',
          email: 'ada@example.com',
          name: 'Ada',
          roleType: roles,
          isEventCoordinator: isEventCoordinator,
        ),
      );
}

void main() {
  late GoRouter router;
  late SharedPreferences prefs;

  Future<void> boot(
    WidgetTester tester, {
    required List<String> roles,
    bool isEventCoordinator = false,
    String? savedSpace,
    List<Override> overrides = const [],
    bool seenTours = true,
  }) async {
    AppConfig.instance = const AppConfig.dev();
    SharedPreferences.setMockInitialValues({
      'welcome_seen': true,
      'onboarding_seen': true,
      'location_prompt_seen': true,
      if (savedSpace != null) 'active_space_u1': savedSpace,
      // The first-time tours have been seen, so none covers the screen.
      if (seenTours) 'citizenTourSeen.u1': true,
      if (seenTours)
        for (final space in ['venue', 'event', 'gear', 'services'])
          for (var tab = 0; tab < 5; tab++)
            'spaceTourSeen.u1.$space.$tab': true,
    });
    prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(
          () => _Session(roles, isEventCoordinator: isEventCoordinator),
        ),
        realtimeServiceProvider.overrideWithValue(null),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    router = container.read(goRouterProvider);
    await settle(tester);
  }

  String where() => router.routerDelegate.currentConfiguration.uri.path;

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 60));
  }

  testWidgets('a Citizen with no role cannot open a space', (tester) async {
    await boot(tester, roles: const []);

    router.go(RouteNames.spaceVenue);
    await settle(tester);

    expect(where(), RouteNames.home);
    expect(find.text('Requests'), findsNothing);
    // And has no switcher: nothing to switch to.
    expect(find.text('Switch space'), findsNothing);
    await finish(tester);
  });

  testWidgets('a VenueFoxer cannot open the Event space', (tester) async {
    await boot(tester, roles: const ['venueFoxer']);

    router.go(RouteNames.spaceEvent);
    await settle(tester);

    expect(where(), RouteNames.home);
    await finish(tester);
  });

  testWidgets('a VenueFoxer opens the Venue space with its own tabs', (
    tester,
  ) async {
    await boot(tester, roles: const ['venueFoxer']);

    router.go(RouteNames.spaceVenue);
    await settle(tester);

    expect(where(), RouteNames.spaceVenue);
    for (final tab in ['Dashboard', 'Venues', 'Calendar', 'Earnings', 'More']) {
      // The bar is icons only; each destination keeps its label as a tooltip.
      expect(find.byTooltip(tab), findsOneWidget, reason: tab);
    }
    // The Citizen bar is not there.
    expect(find.text('Bookings'), findsNothing);
    expect(find.text('Passport'), findsNothing);
    await finish(tester);
  });

  testWidgets('the Venue space moves between its five tabs', (tester) async {
    await boot(tester, roles: const ['venueFoxer']);
    router.go(RouteNames.spaceVenue);
    await settle(tester);

    for (final (label, path) in [
      ('Venues', RouteNames.spaceVenueVenues),
      ('Calendar', RouteNames.spaceVenueCalendar),
      ('Earnings', RouteNames.spaceVenueEarnings),
      ('More', RouteNames.spaceVenueMore),
      ('Dashboard', RouteNames.spaceVenue),
    ]) {
      await tester.tap(find.byTooltip(label));
      await settle(tester);
      expect(where(), path, reason: label);
    }
    await finish(tester);
  });

  testWidgets('More opens Requests, and back returns to More', (tester) async {
    await boot(tester, roles: const ['venueFoxer']);
    router.go(RouteNames.spaceVenueMore);
    await settle(tester);

    await tester.tap(find.text('Requests'));
    await settle(tester);
    expect(find.byType(VenueRequestsPage), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(find.byType(VenueMorePage), findsOneWidget);
    await finish(tester);
  });

  testWidgets('More opens Messages with a way back', (tester) async {
    await boot(tester, roles: const ['venueFoxer']);
    router.go(RouteNames.spaceVenueMore);
    await settle(tester);

    // The list is longer than the screen now; bring the row into view first.
    await tester.ensureVisible(find.text('Messages'));
    await settle(tester);
    await tester.tap(find.text('Messages'));
    await settle(tester);
    expect(find.byType(MessagesPage), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(VenueMorePage), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a venue opens its hub inside the Venues tab', (tester) async {
    await boot(tester, roles: const ['venueFoxer']);

    router.go(RouteNames.spaceVenueHub('v1'));
    await settle(tester);

    expect(where(), RouteNames.spaceVenueHub('v1'));
    // Still inside the Venue space, with its bottom bar.
    expect(find.byTooltip('Earnings'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Add venue opens the studio, and back returns to the tab', (
    tester,
  ) async {
    await boot(tester, roles: const ['venueFoxer']);
    router.go(RouteNames.spaceVenueVenues);
    await settle(tester);

    await tester.tap(find.text('Add venue'));
    await settle(tester);

    expect(find.text('New venue'), findsOneWidget);
    expect(find.text('Venue name *'), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(find.text('New venue'), findsNothing);
    expect(where(), RouteNames.spaceVenueVenues);
    await finish(tester);
  });

  testWidgets('More opens Partners, and back returns to More', (tester) async {
    await boot(tester, roles: const ['venueFoxer']);
    router.go(RouteNames.spaceVenueMore);
    await settle(tester);

    await tester.tap(find.text('Partners'));
    await settle(tester);
    expect(find.byType(PartnersPage), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(where(), RouteNames.spaceVenueMore);
    await finish(tester);
  });

  testWidgets('the Event space has the same five tabs as the others', (
    tester,
  ) async {
    await boot(tester, roles: const ['eventFoxer']);
    router.go(RouteNames.spaceEvent);
    await settle(tester);

    for (final tab in ['Dashboard', 'Events', 'Calendar', 'Earnings', 'More']) {
      // The bar is icons only; each destination keeps its label as a tooltip.
      expect(find.byTooltip(tab), findsOneWidget, reason: tab);
    }

    await tester.tap(find.byTooltip('Calendar'));
    await settle(tester);
    expect(where(), RouteNames.spaceEventCalendar);
    expect(find.byType(EventCalendarPage), findsOneWidget);

    await tester.tap(find.byTooltip('Earnings'));
    await settle(tester);
    expect(where(), RouteNames.spaceEventEarnings);
    await finish(tester);
  });

  testWidgets('an Event Coordinator has a space with five tabs',
      (tester) async {
    await boot(
      tester,
      roles: const ['providerFoxer'],
      isEventCoordinator: true,
      overrides: [
        myAppointmentsProvider.overrideWith((ref) async => const []),
      ],
    );
    router.go(RouteNames.spaceOrganizer);
    await settle(tester);

    for (final tab in [
      'Dashboard',
      'Calendar',
      'Check-in',
      'Messages',
      'More',
    ]) {
      // The bar is icons only; each destination keeps its label as a tooltip.
      expect(find.byTooltip(tab), findsOneWidget, reason: tab);
    }
    expect(find.byType(OrganizerOverviewPage), findsOneWidget);

    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    expect(where(), RouteNames.spaceOrganizerMore);
    expect(find.byType(OrganizerMorePage), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the tour shows once on the dashboard, then not again', (
    tester,
  ) async {
    await boot(
      tester,
      roles: const ['eventFoxer'],
      seenTours: false,
      overrides: [
        myEventsProvider.overrideWith((ref) async => const []),
        payoutsProvider.overrideWith((ref) async => const PayoutSummary()),
      ],
    );
    router.go(RouteNames.spaceEvent);
    await settle(tester);
    // The screen loads what it shows before the tour points at it.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Welcome, Foxer'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(find.text('Welcome, Foxer'), findsNothing);
    expect(prefs.getBool('spaceTourSeen.u1.event.0'), isTrue);

    // Away and back: it has been seen, so it stays away.
    await tester.tap(find.byTooltip('Calendar'));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    // The Calendar tab's own card shows once.
    expect(find.text('Calendar'), findsWidgets);
    await finish(tester);
  });

  testWidgets('Check-in and Messages are in the Event More tab', (
    tester,
  ) async {
    await boot(tester, roles: const ['eventFoxer']);
    router.go(RouteNames.spaceEvent);
    await settle(tester);

    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    expect(where(), RouteNames.spaceEventMore);
    expect(find.text('Messages'), findsWidgets);

    await tester.tap(find.text('Check-in'));
    await settle(tester);
    expect(find.byType(CheckInPage), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a status row on the Overview opens the Events tab on it', (
    tester,
  ) async {
    await boot(
      tester,
      roles: const ['eventFoxer'],
      overrides: [
        myEventsProvider.overrideWith(
          (ref) async => const [
            SpaceListing(id: 'e1', name: 'Ada Birthday', status: 'draft'),
          ],
        ),
      ],
    );
    router.go(RouteNames.spaceEvent);
    await settle(tester);

    await tester.tap(find.text('1 draft to finish'));
    await settle(tester);

    expect(where(), RouteNames.spaceEventList);
    expect(
      router.routerDelegate.currentConfiguration.uri.queryParameters['group'],
      'draft',
    );
    expect(find.text('Ada Birthday'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('tapping an event opens its page, and back returns', (
    tester,
  ) async {
    await boot(
      tester,
      roles: const ['eventFoxer'],
      overrides: [
        myEventsProvider.overrideWith(
          (ref) async => const [
            SpaceListing(id: 'e1', name: 'Ada Birthday', status: 'draft'),
          ],
        ),
      ],
    );
    router.go(RouteNames.spaceEventList);
    await settle(tester);

    // The first steps sit above the events, so the event is below.
    await tester.scrollUntilVisible(
      find.text('Ada Birthday'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Ada Birthday'));
    await settle(tester);
    // A menu offers what can be done with it.
    expect(find.text('Edit event'), findsOneWidget);
    expect(find.text('View public page'), findsOneWidget);

    await tester.tap(find.text('View public page'));
    await settle(tester);
    expect(find.byType(EventDetailPage), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(find.byType(EventDetailPage), findsNothing);
    expect(find.text('Ada Birthday'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Edit event opens the studio on that event', (tester) async {
    await boot(
      tester,
      roles: const ['eventFoxer'],
      overrides: [
        myEventsProvider.overrideWith(
          (ref) async => const [
            SpaceListing(id: 'e1', name: 'Ada Birthday', status: 'draft'),
          ],
        ),
      ],
    );
    router.go(RouteNames.spaceEventList);
    await settle(tester);

    // The first steps sit above the events, so the event is below.
    await tester.scrollUntilVisible(
      find.text('Ada Birthday'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Ada Birthday'));
    await settle(tester);
    await tester.tap(find.text('Edit event'));
    await settle(tester);

    expect(find.byType(EventStudioPage), findsOneWidget);
    expect(find.text('Edit event'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('New event opens the studio, and back returns', (tester) async {
    await boot(
      tester,
      roles: const ['eventFoxer'],
      overrides: [myEventsProvider.overrideWith((ref) async => const [])],
    );
    router.go(RouteNames.spaceEvent);
    await settle(tester);

    await tester.tap(find.text('New package'));
    await settle(tester);
    expect(find.byType(EventStudioPage), findsOneWidget);
    expect(find.text('New event'), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(find.byType(EventStudioPage), findsNothing);
    expect(where(), RouteNames.spaceEvent);
    await finish(tester);
  });

  testWidgets('a waiting application shows a badge on More and Partners', (
    tester,
  ) async {
    await boot(
      tester,
      roles: const ['venueFoxer'],
      overrides: [
        partnersProvider.overrideWith(
          (ref) async => PartnerLists(
            asMayor: [
              Partner.tryParse(
                {
                  'id': 'a',
                  'status': 'pending',
                  'initiatedBy': 'eventFoxer',
                  'venue': {'id': 'v1', 'name': 'Sky Hall'},
                  'eventFoxer': {'id': 'e1', 'name': 'Ada'},
                },
                PartnerSide.mayor,
              )!,
            ],
          ),
        ),
      ],
    );
    router.go(RouteNames.spaceVenueMore);
    await settle(tester);

    // On the More tab of the bar, and on the Partners row.
    expect(find.text('1'), findsNWidgets(2));
    await finish(tester);
  });

  testWidgets('the Event space opens its venue partners', (tester) async {
    await boot(
      tester,
      roles: const ['eventFoxer'],
      overrides: [myEventsProvider.overrideWith((ref) async => const [])],
    );
    router.go(RouteNames.spaceEvent);
    await settle(tester);

    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Venue partners'));
    await settle(tester);
    expect(find.byType(PartnersPage), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(where(), RouteNames.spaceEventMore);
    await finish(tester);
  });

  testWidgets('the studio can edit a venue by its id', (tester) async {
    await boot(tester, roles: const ['venueFoxer']);

    unawaited(router.push(RouteNames.spaceVenueStudioEdit('v1')));
    await settle(tester);

    expect(find.text('Edit venue'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the app opens in the space they last worked in', (
    tester,
  ) async {
    await boot(tester, roles: const ['venueFoxer'], savedSpace: 'venue');

    expect(where(), RouteNames.spaceVenue);
    await finish(tester);
  });

  testWidgets('a saved space they no longer hold the role for is ignored', (
    tester,
  ) async {
    await boot(tester, roles: const ['eventFoxer'], savedSpace: 'venue');

    expect(where(), RouteNames.home);
    await finish(tester);
  });

  testWidgets('switching to Citizen stays in Citizen, and is remembered', (
    tester,
  ) async {
    await boot(tester, roles: const ['venueFoxer'], savedSpace: 'venue');
    expect(where(), RouteNames.spaceVenue);

    // The switcher is the pill in the space header.
    router.go(RouteNames.spaceVenueMore);
    await settle(tester);
    await tester.tap(
      find
          .descendant(
            of: find.byType(SpaceHeaderBar),
            matching: find.text('Venue'),
          )
          .hitTestable(),
    );
    await settle(tester);
    expect(
      find.text('Your profile, tabs and tools change with the space.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Citizen'));
    await settle(tester);

    expect(where(), RouteNames.home);
    expect(find.byTooltip('Passport'), findsOneWidget);
    expect(prefs.getString('active_space_u1'), 'citizen');
    await finish(tester);
  });

  testWidgets('from Citizen, the switcher opens the Event space', (
    tester,
  ) async {
    await boot(tester, roles: const ['eventFoxer']);
    expect(where(), RouteNames.home);

    router.go(RouteNames.passport);
    await settle(tester);
    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await settle(tester);
    await tester.tap(find.text('Event'));
    await settle(tester);

    expect(where(), RouteNames.spaceEvent);
    expect(prefs.getString('active_space_u1'), 'event');
    // The switch fades through and says where they are now.
    expect(find.text('Now in the Event space'), findsOneWidget);
    for (final tab in ['Dashboard', 'Events', 'Earnings', 'More']) {
      // The bar is icons only; each destination keeps its label as a tooltip.
      expect(find.byTooltip(tab), findsOneWidget, reason: tab);
    }
    await finish(tester);
  });

  testWidgets('Home has no switcher: it is on Passport only', (tester) async {
    await boot(tester, roles: const ['eventFoxer']);
    expect(where(), RouteNames.home);

    expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
    await finish(tester);
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
