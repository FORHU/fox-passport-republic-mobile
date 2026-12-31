import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/partner_models.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/pages/earnings_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_hub_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_more_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_overview_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_request_detail_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_requests_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venues_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/booking_decline_sheet.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_home_widgets.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/calendar/calendar_entry.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/public_agreements/public_agreement.dart';
import 'package:flutter_template/shared/public_agreements/public_agreements_repository.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApi extends Mock implements ApiService {}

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

const _sky = SpaceListing(
  id: 'v1',
  name: 'Sky Hall',
  status: 'available',
  city: 'Baguio',
);
const _barn = SpaceListing(id: 'v2', name: 'Old Barn', status: 'pending');

VenueRequest _request(String id, {bool needsReply = true}) => VenueRequest(
      id: id,
      venueName: 'Sky Hall',
      eventName: 'Ada Birthday',
      status: needsReply ? RequestStatus.awaitingYou : RequestStatus.approved,
      clientName: 'Ada',
      price: 25000,
    );

CalendarEntry _booking(String title, VenueHold hold, {int inDays = 3}) {
  final day = DateTime.now().add(Duration(days: inDays));
  return CalendarEntry(
    id: title,
    role: CalendarRole.venue,
    title: title,
    start: DateTime(day.year, day.month, day.day, 18),
    end: DateTime(day.year, day.month, day.day, 23),
    status: 'approved',
    venueId: 'v1',
    venueName: 'Sky Hall',
    hold: hold,
  );
}

void _tall(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 2000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.patch(any(), any())).thenAnswer((_) async => {});
  });

  /// [home] at `/`, with a marker page at every place it might go, so a test can
  /// see where a tap led without building those screens.
  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    List<SpaceListing> venues = const [],
    List<VenueRequest> requests = const [],
    PayoutSummary payouts = const PayoutSummary(),
    List<UpcomingPayout> upcoming = const [],
    StripeStatus stripe = const StripeStatus(),
    List<CalendarEntry> calendar = const [],
    PartnerLists partners = const PartnerLists(),
    Future<List<VenueRequest>>? requestsLoad,
    bool publicEvents = false,
    List<AgreementRequest> goPublic = const [],
  }) async {
    _tall(tester);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Widget marker(String name) => Scaffold(body: Text('AT $name'));
    Object? extra;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => home),
        for (final path in [
          RouteNames.spaceVenueRequests,
          RouteNames.spaceVenueCheckIn,
          RouteNames.spaceVenueMessages,
          RouteNames.spaceVenueCalendar,
          RouteNames.spaceVenueVenues,
          RouteNames.settings,
          RouteNames.spaceVenueMore,
          RouteNames.spaceVenuePartners,
          RouteNames.spaceVenueEarnings,
          RouteNames.publicRequests,
        ])
          GoRoute(path: path, builder: (_, s) => marker(s.uri.toString())),
        GoRoute(
          path: '/space/venue/venues/:id',
          builder: (_, s) => marker('hub ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: RouteNames.venueDetail,
          builder: (_, s) {
            extra = s.extra;
            return marker('public ${(extra! as CatalogItem).title}');
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(_Session.new),
          spacesRepositoryProvider
              .overrideWithValue(SpacesRepository(api, 'u1')),
          myVenuesProvider.overrideWith((ref) async => venues),
          venueRequestsProvider
              .overrideWith((ref) => requestsLoad ?? Future.value(requests)),
          payoutsProvider.overrideWith((ref) async => payouts),
          upcomingPayoutsProvider.overrideWith((ref) async => upcoming),
          stripeStatusProvider.overrideWith((ref) async => stripe),
          venueCalendarProvider.overrideWith((ref, range) async => calendar),
          partnersProvider.overrideWith((ref) async => partners),
          publicEventsEnabledProvider.overrideWithValue(publicEvents),
          publicRequestsProvider.overrideWith((ref) async => goPublic),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Overview', () {
    testWidgets('greets the person without a role chip', (tester) async {
      await pump(tester, const VenueOverviewPage());

      // Morning, afternoon or evening, by the first name only.
      expect(find.textContaining(', Ada'), findsOneWidget);
      expect(find.text('Venue Foxer'), findsNothing);
    });

    testWidgets('a new Foxer is shown their first steps', (tester) async {
      await pump(tester, const VenueOverviewPage());

      expect(find.text('Getting started'), findsOneWidget);
      expect(find.text('0 of 3 steps done'), findsOneWidget);
      expect(find.text('List your first venue'), findsOneWidget);
      expect(find.text('Connect your payout account'), findsOneWidget);
      expect(find.text('Approve an Event Foxer'), findsOneWidget);
    });

    testWidgets('first steps tick themselves off from real data', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        venues: const [_barn],
        stripe: const StripeStatus(onboardingComplete: true),
      );

      expect(find.text('2 of 3 steps done'), findsOneWidget);
    });

    testWidgets('an established Foxer is not shown first steps', (
      tester,
    ) async {
      // A live venue: they are past getting started, even with steps open.
      await pump(tester, const VenueOverviewPage(), venues: const [_sky]);

      expect(find.text('Getting started'), findsNothing);
    });

    testWidgets('earning money also ends getting started', (tester) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        venues: const [_barn],
        payouts: const PayoutSummary(totals: PayoutTotals(pending: 500)),
      );

      expect(find.text('Getting started'), findsNothing);
    });

    testWidgets('the next booking is led by its venue', (tester) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        venues: const [_sky],
        calendar: [_booking('Wedding', VenueHold.confirmed)],
      );

      expect(find.text('Wedding'), findsOneWidget);
      expect(find.textContaining('Sky Hall ·'), findsOneWidget);
    });

    testWidgets('shows the numbers that matter', (tester) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        venues: const [_sky, _barn],
        payouts: const PayoutSummary(
          totals: PayoutTotals(pending: 5000, paid: 12000),
        ),
        calendar: [
          _booking('Wedding', VenueHold.confirmed),
          _booking('Reunion', VenueHold.held, inDays: 5),
        ],
      );

      expect(find.text('1 of 2'), findsOneWidget); // venues live
      // The calendar strip can show a day numbered 2, so look in the tile.
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('Upcoming'),
            matching: find.byType(KpiTile),
          ),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(find.text('₱12,000'), findsOneWidget); // paid out
    });

    testWidgets('puts requests that need a reply in one card on top', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        requests: [_request('r1'), _request('r2', needsReply: false)],
      );

      // Only the one waiting for a reply is counted.
      expect(find.text('1 request needs an answer'), findsOneWidget);
      // Answering happens on the request screen, not here.
      expect(find.text('Accept'), findsNothing);

      await tester.tap(find.text('Review requests'));
      await tester.pumpAndSettle();
      expect(
        find.text('AT ${RouteNames.spaceVenueRequests}'),
        findsOneWidget,
      );
    });

    testWidgets('a request says by when to reply, with a real time', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [
          VenueRequest(
            id: 'r9',
            venueName: 'Sky Hall',
            eventName: 'Ada Birthday',
            status: RequestStatus.awaitingYou,
            replyBy: DateTime(2026, 10, 28, 17, 30),
          ),
        ],
      );

      expect(find.textContaining('Oct 28'), findsOneWidget);
      expect(find.textContaining('5:30'), findsOneWidget);
      // A pattern letter that is not one prints as itself.
      expect(find.textContaining(' j'), findsNothing);
    });

    testWidgets('says when all is clear and nothing is coming up', (
      tester,
    ) async {
      await pump(tester, const VenueOverviewPage());

      expect(find.text("You're all caught up."), findsOneWidget);
      expect(find.text('No bookings in the next 30 days.'), findsOneWidget);
    });

    testWidgets('lists what is coming up, with where it stands', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        calendar: [
          _booking('Wedding', VenueHold.confirmed),
          _booking('Reunion', VenueHold.held, inDays: 5),
        ],
      );

      expect(find.text('Wedding'), findsOneWidget);
      expect(find.text('Reunion'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Held'), findsOneWidget);
    });

    testWidgets('a booking waiting for a reply is not listed twice', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        requests: [_request('r1')],
        calendar: [_booking('Ada Birthday', VenueHold.awaitingReply)],
      );

      // It counts as a booking, but it is in Needs your reply, not Coming up.
      expect(find.text('No bookings in the next 30 days.'), findsOneWidget);
    });

    group('what needs the person', () {
      Partner application(String id) => Partner.tryParse(
            {
              'id': id,
              'status': 'pending',
              'initiatedBy': 'eventFoxer',
              'venue': {'id': 'v1', 'name': 'Sky Hall'},
              'eventFoxer': {'id': 'e1', 'name': 'Ada'},
            },
            PartnerSide.mayor,
          )!;

      const rejected = SpaceListing(
        id: 'v3',
        name: 'Declined Hall',
        status: 'rejected',
      );
      const draft =
          SpaceListing(id: 'v4', name: 'Draft Villa', status: 'draft');

      testWidgets('lists partner applications that are waiting', (
        tester,
      ) async {
        await pump(
          tester,
          const VenueOverviewPage(),
          partners: PartnerLists(
            asMayor: [application('a'), application('b')],
          ),
        );

        expect(find.text('2 partner applications are waiting'), findsOneWidget);
        expect(find.text("You're all caught up."), findsNothing);

        await tester.tap(find.text('2 partner applications are waiting'));
        await tester.pumpAndSettle();
        expect(
          find.text('AT ${RouteNames.spaceVenuePartners}'),
          findsOneWidget,
        );
      });

      testWidgets('says how many venues are in review, declined or drafts', (
        tester,
      ) async {
        await pump(
          tester,
          const VenueOverviewPage(),
          venues: const [_sky, _barn, rejected, draft],
        );

        expect(find.text('1 venue is in review'), findsOneWidget);
        expect(find.text('1 venue was declined'), findsOneWidget);
        expect(find.text('1 draft to finish'), findsOneWidget);
        expect(find.text("You're all caught up."), findsNothing);

        await tester.tap(find.text('1 venue was declined'));
        await tester.pumpAndSettle();
        expect(find.text('AT ${RouteNames.spaceVenueVenues}'), findsOneWidget);
      });

      testWidgets('a live venue alone leaves nothing to do', (tester) async {
        await pump(tester, const VenueOverviewPage(), venues: const [_sky]);

        expect(find.text("You're all caught up."), findsOneWidget);
        expect(find.textContaining('venue is'), findsNothing);
      });

      testWidgets('does not claim all is clear while it is still loading', (
        tester,
      ) async {
        await pump(
          tester,
          const VenueOverviewPage(),
          requestsLoad: Completer<List<VenueRequest>>().future,
        );

        expect(find.text("You're all caught up."), findsNothing);
      });

      testWidgets('requests, partners and venues all show together', (
        tester,
      ) async {
        await pump(
          tester,
          const VenueOverviewPage(),
          requests: [_request('r1')],
          venues: const [_sky, draft],
          partners: PartnerLists(asMayor: [application('a')]),
        );

        expect(find.text('1 request needs an answer'), findsOneWidget);
        expect(find.text('1 partner application is waiting'), findsOneWidget);
        expect(find.text('1 draft to finish'), findsOneWidget);
      });
    });

    testWidgets('what needs the person comes before the numbers', (
      tester,
    ) async {
      await pump(tester, const VenueOverviewPage());

      final attention = tester.getTopLeft(find.text('NEEDS YOUR ATTENTION')).dy;
      final numbers = tester.getTopLeft(find.text('Venues live')).dy;
      expect(attention, lessThan(numbers));
    });

    testWidgets('each number opens where its detail is', (tester) async {
      await pump(tester, const VenueOverviewPage(), venues: const [_sky]);

      await tester.tap(find.text('Venues live'));
      await tester.pumpAndSettle();
      expect(find.text('AT ${RouteNames.spaceVenueVenues}'), findsOneWidget);
    });

    testWidgets('the money numbers open Earnings', (tester) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        payouts: const PayoutSummary(totals: PayoutTotals(pending: 5000)),
      );

      await tester.tap(find.text('Paid out'));
      await tester.pumpAndSettle();
      expect(find.text('AT ${RouteNames.spaceVenueEarnings}'), findsOneWidget);
    });

    testWidgets('a booking today is marked Today', (tester) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        calendar: [
          _booking('Wedding', VenueHold.confirmed, inDays: 0),
          _booking('Reunion', VenueHold.held, inDays: 5),
        ],
      );

      expect(find.text('TODAY'), findsOneWidget);
    });

    testWidgets('tiles in a row line up', (tester) async {
      await pump(tester, const VenueOverviewPage(), venues: const [_sky]);
      // A phone-width screen, where a long label can wrap onto a second line.
      tester.view.physicalSize = const Size(360, 2000);
      await tester.pumpAndSettle();

      Finder tile(String label) => find.ancestor(
            of: find.text(label),
            matching: find.byType(InkWell),
          );
      // Each row's tiles start at the same height and are as tall as each
      // other, however their labels wrap.
      for (final pair in [
        ('Venues live', 'Upcoming'),
        ('Upcoming', 'Paid out'),
      ]) {
        expect(
          tester.getTopLeft(tile(pair.$1)).dy,
          tester.getTopLeft(tile(pair.$2)).dy,
        );
        expect(
          tester.getSize(tile(pair.$1)).height,
          tester.getSize(tile(pair.$2)).height,
        );
      }
    });

    testWidgets('has no Calendar or Add venue button: both are tabs', (
      tester,
    ) async {
      await pump(tester, const VenueOverviewPage());

      expect(find.text('Calendar'), findsNothing);
      // Add venue lives on the Venues tab only.
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('getting started is one line once a step is done', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueOverviewPage(),
        venues: const [_barn],
      );

      expect(find.text('1 of 3 steps done'), findsOneWidget);
      expect(find.text('Next: Connect your payout account'), findsOneWidget);
      // The other steps are not listed.
      expect(find.text('Approve an Event Foxer'), findsNothing);
    });
  });

  group('Request detail', () {
    testWidgets('shows the facts and answers from the bottom bar', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueRequestDetailPage(requestId: 'r1'),
        requests: [_request('r1')],
      );

      expect(find.text('Ada Birthday'), findsOneWidget);
      expect(find.text('Sky Hall'), findsOneWidget);
      expect(find.text('₱25,000'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);

      await tester.tap(find.text('Accept request'));
      await tester.pumpAndSettle();

      verify(
        () => api.patch(
          ApiEndpoints.requestReview('r1'),
          {'type': 'venue', 'action': 'confirm'},
        ),
      ).called(1);
    });

    testWidgets('offers no answer once it has been answered', (tester) async {
      await pump(
        tester,
        const VenueRequestDetailPage(requestId: 'r1'),
        requests: [_request('r1', needsReply: false)],
      );

      expect(find.text('Accept request'), findsNothing);
      expect(find.text('Decline'), findsNothing);
    });

    testWidgets('says so when the request is gone', (tester) async {
      await pump(
        tester,
        const VenueRequestDetailPage(requestId: 'missing'),
        requests: [_request('r1')],
      );

      expect(find.text('This request is no longer here.'), findsOneWidget);
    });
  });

  group('Venues', () {
    testWidgets('lists each venue with its town and status', (tester) async {
      await pump(tester, const VenuesPage(), venues: const [_sky, _barn]);

      expect(find.text('Sky Hall'), findsOneWidget);
      expect(find.text('Baguio'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('Old Barn'), findsOneWidget);
      expect(find.text('In review'), findsOneWidget);
      expect(find.text('Add venue'), findsOneWidget);
    });

    testWidgets('says what to do when there is no venue yet', (tester) async {
      await pump(tester, const VenuesPage());

      expect(find.textContaining("haven't listed a venue"), findsOneWidget);
    });

    group('finding one among many', () {
      const many = [
        _sky,
        _barn,
        SpaceListing(
          id: 'v3',
          name: 'Harbour Pavilion',
          status: 'available',
          city: 'Sydney',
        ),
        SpaceListing(
          id: 'v4',
          name: 'Garden Estate',
          status: 'draft',
          city: 'Los Angeles',
        ),
      ];

      testWidgets('shows how many there are, and filters by status', (
        tester,
      ) async {
        await pump(tester, const VenuesPage(), venues: many);

        expect(find.text('4 venues'), findsOneWidget);
        expect(find.text('All 4'), findsOneWidget);
        expect(find.text('Live 2'), findsOneWidget);
        expect(find.text('In review 1'), findsOneWidget);
        expect(find.text('Draft 1'), findsOneWidget);

        await tester.tap(find.text('Live 2'));
        await tester.pumpAndSettle();

        expect(find.text('Sky Hall'), findsOneWidget);
        expect(find.text('Harbour Pavilion'), findsOneWidget);
        expect(find.text('Old Barn'), findsNothing);
        expect(find.text('Garden Estate'), findsNothing);
        expect(find.text('2 of 4 venues'), findsOneWidget);

        await tester.tap(find.text('All 4'));
        await tester.pumpAndSettle();
        expect(find.text('Old Barn'), findsOneWidget);
      });

      testWidgets('searches by name or by town', (tester) async {
        await pump(tester, const VenuesPage(), venues: many);

        await tester.enterText(find.byType(TextField), 'harb');
        await tester.pumpAndSettle();
        expect(find.text('Harbour Pavilion'), findsOneWidget);
        expect(find.text('Sky Hall'), findsNothing);
        expect(find.text('1 of 4 venues'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'los angeles');
        await tester.pumpAndSettle();
        expect(find.text('Garden Estate'), findsOneWidget);
      });

      testWidgets('search and a status filter work together', (tester) async {
        await pump(tester, const VenuesPage(), venues: many);

        await tester.tap(find.text('Live 2'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'garden');
        await tester.pumpAndSettle();

        // The garden venue is a draft, so a Live filter hides it.
        expect(find.text('Garden Estate'), findsNothing);
        expect(find.text('No venues match.'), findsOneWidget);
      });

      testWidgets('clearing the search brings every venue back', (
        tester,
      ) async {
        await pump(tester, const VenuesPage(), venues: many);

        await tester.enterText(find.byType(TextField), 'zzz');
        await tester.pumpAndSettle();
        expect(find.text('No venues match.'), findsOneWidget);

        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();

        expect(find.text('No venues match.'), findsNothing);
        expect(find.text('4 venues'), findsOneWidget);
      });

      testWidgets('one status only needs no filter row', (tester) async {
        await pump(tester, const VenuesPage(), venues: const [_sky]);

        expect(find.text('1 venue'), findsOneWidget);
        expect(find.byType(ChoiceChip), findsNothing);
      });

      testWidgets('hides the search when there are no venues', (tester) async {
        await pump(tester, const VenuesPage());

        expect(find.byType(TextField), findsNothing);
      });

      testWidgets('a long list is built lazily, and every venue is reachable', (
        tester,
      ) async {
        final lots = [
          for (var i = 0; i < 60; i++)
            SpaceListing(
              id: 'x$i',
              name: 'Venue number $i',
              status: 'available',
              city: 'Town',
            ),
        ];
        await pump(tester, const VenuesPage(), venues: lots);

        expect(find.text('60 venues'), findsOneWidget);
        // Not all 60 rows are built at once.
        expect(
          tester.widgetList(find.textContaining('Venue number')).length,
          lessThan(60),
        );

        await tester.enterText(find.byType(TextField), 'number 59');
        await tester.pumpAndSettle();
        expect(find.text('Venue number 59'), findsOneWidget);
      });
    });

    testWidgets('tapping a venue opens its hub', (tester) async {
      await pump(tester, const VenuesPage(), venues: const [_sky]);

      await tester.tap(find.text('Sky Hall'));
      await tester.pumpAndSettle();

      expect(find.text('AT hub v1'), findsOneWidget);
    });
  });

  group('Venue hub', () {
    testWidgets('shows the venue and what can be done with it', (tester) async {
      await pump(
        tester,
        const VenueHubPage(venueId: 'v1'),
        venues: const [_sky],
      );

      expect(find.text('Sky Hall'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('Edit details'), findsOneWidget);
      expect(find.text('Availability'), findsOneWidget);
      expect(find.text('View public page'), findsOneWidget);
    });

    testWidgets('Availability opens the calendar on that venue', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueHubPage(venueId: 'v1'),
        venues: const [_sky],
      );

      await tester.tap(find.text('Availability'));
      await tester.pumpAndSettle();

      expect(
        find.text('AT ${RouteNames.spaceVenueCalendar}?venue=v1'),
        findsOneWidget,
      );
    });

    testWidgets('View public page opens the venue as guests see it', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueHubPage(venueId: 'v1'),
        venues: const [_sky],
      );

      await tester.tap(find.text('View public page'));
      await tester.pumpAndSettle();

      expect(find.text('AT public Sky Hall'), findsOneWidget);
    });

    testWidgets('a venue that is not theirs is not found', (tester) async {
      await pump(
        tester,
        const VenueHubPage(venueId: 'other'),
        venues: const [_sky],
      );

      expect(find.text('Edit details'), findsNothing);
    });
  });

  group('Earnings', () {
    testWidgets('shows what is pending and paid, and the latest payouts', (
      tester,
    ) async {
      await pump(
        tester,
        const EarningsPage(),
        payouts: const PayoutSummary(
          totals: PayoutTotals(pending: 5000, paid: 12000),
          rows: [
            PayoutRow(
              id: 'p1',
              amount: 8000,
              status: 'paid',
              source: 'event_venue_transaction',
              sent: (amount: 124, currency: 'USD', rate: 64.516, from: 'PHP'),
            ),
            PayoutRow(
              id: 'p2',
              amount: 5000,
              status: 'pending',
              source: 'event_asset_transaction',
            ),
          ],
        ),
      );

      expect(find.text('₱5,000'), findsWidgets);
      expect(find.text('₱12,000'), findsOneWidget);
      expect(find.text('₱8,000'), findsOneWidget);
      expect(
        find.text('Sent as USD 124.00 (1 USD = 64.52 PHP)'),
        findsOneWidget,
      );
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Pending'), findsWidgets);
      expect(find.textContaining('Venue booking'), findsOneWidget);
      expect(find.textContaining('Other'), findsOneWidget);
    });

    testWidgets('shows API payout dates, delay reasons, and holds', (
      tester,
    ) async {
      await pump(
        tester,
        const EarningsPage(),
        payouts: const PayoutSummary(
          rows: [
            PayoutRow(
              id: 'p1',
              amount: 1000,
              status: 'pending',
              source: 'event_asset_transaction',
              onHold: true,
            ),
          ],
        ),
        upcoming: [
          UpcomingPayout(
            kind: 'service',
            bookingId: 'b1',
            name: 'Photo session',
            amount: 2500,
            currency: 'PHP',
            endsAt: DateTime(2030, 2, 3, 14),
            eligibleAt: DateTime(2030, 2, 6, 14),
            delayReason: 'agreement_disputed',
          ),
          UpcomingPayout(
            kind: 'asset',
            bookingId: 'b2',
            name: 'Camera',
            amount: 1000,
            currency: 'PHP',
            endsAt: DateTime(2030, 2, 4, 14),
            eligibleAt: DateTime(2030, 2, 7, 14),
            delayReason: 'protection_period',
          ),
        ],
      );

      expect(
        find.textContaining('On hold. Contact support for details.'),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'Waiting: a dispute about your agreement with FoxPassport',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Payable from Feb 7, 2030'),
        findsOneWidget,
      );
      expect(find.text('Photo session'), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
    });

    testWidgets('invites them to set up payouts when they are not on', (
      tester,
    ) async {
      await pump(tester, const EarningsPage());

      expect(find.text('Payout setup'), findsOneWidget);
      expect(find.text('Set up payouts'), findsOneWidget);
    });

    testWidgets('says to finish setup once an account was started', (
      tester,
    ) async {
      await pump(
        tester,
        const EarningsPage(),
        stripe: const StripeStatus(hasAccount: true),
      );

      expect(find.text('Finish payout setup'), findsOneWidget);
    });

    testWidgets('says payouts are on, with nothing more to do', (tester) async {
      await pump(
        tester,
        const EarningsPage(),
        stripe: const StripeStatus(
          hasAccount: true,
          onboardingComplete: true,
          payoutsEnabled: true,
        ),
      );

      expect(find.text('Payouts are on'), findsOneWidget);
      expect(find.text('Set up payouts'), findsNothing);
      expect(find.text('Finish payout setup'), findsNothing);
    });

    testWidgets('says so when there are no payouts yet', (tester) async {
      await pump(tester, const EarningsPage());

      expect(find.textContaining('No payouts yet'), findsOneWidget);
    });
  });

  group('More', () {
    testWidgets('has the things that are not a tab', (tester) async {
      await pump(tester, const VenueMorePage());

      for (final row in [
        'Requests',
        'Check-in',
        'Messages',
        'Settings',
        'Manage on the web',
      ]) {
        expect(find.text(row), findsOneWidget, reason: row);
      }
    });

    testWidgets('has no requests to go public while public events are off', (
      tester,
    ) async {
      await pump(tester, const VenueMorePage());
      expect(find.byKey(const Key('more-public-requests')), findsNothing);
    });

    testWidgets('offers requests to go public while public events are on', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueMorePage(),
        publicEvents: true,
        goPublic: [
          AgreementRequest(
            id: 'a1',
            bookingId: 'b1',
            role: AgreementRole.venueOwner,
            citizenFirstName: 'Cara',
            eventName: 'Poetry night',
            startAt: DateTime(2026, 12, 15, 18),
            guestCount: 10,
            openSpots: 6,
          ),
        ],
      );
      final entry = find.byKey(const Key('more-public-requests'));
      expect(entry, findsOneWidget);
      expect(
        find.descendant(of: entry, matching: find.text('1')),
        findsOneWidget,
      );
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.text('AT ${RouteNames.publicRequests}'), findsOneWidget);
    });

    testWidgets('always offers the tour again', (tester) async {
      await pump(tester, const VenueMorePage(), venues: const [_sky]);

      expect(find.text('Take the tour'), findsOneWidget);
    });

    testWidgets('has the space switcher in the header', (tester) async {
      await pump(tester, const VenueMorePage());

      expect(find.bySemanticsLabel('Switch space'), findsOneWidget);
    });

    testWidgets('shows how many requests need a reply', (tester) async {
      await pump(
        tester,
        const VenueMorePage(),
        requests: [
          _request('r1'),
          _request('r2'),
          _request('r3', needsReply: false),
        ],
      );

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('puts Check-in, Requests and Messages first, then groups',
        (tester) async {
      await pump(tester, const VenueMorePage());

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      for (final quick in ['Check-in', 'Requests', 'Messages']) {
        expect(top(quick), lessThan(top('GROW')), reason: quick);
      }
      expect(top('GROW'), lessThan(top('Partners')));
      expect(top('YOU'), lessThan(top('Passport')));
      expect(top('ACCOUNT'), lessThan(top('Settings')));
      // Grow is a tidy two by two: Team and Leaderboard share the second row.
      expect(top('Partners'), top('Promotions'));
      expect(top('Team'), top('Leaderboard'));
      expect(top('Team'), greaterThan(top('Partners')));
      // The three quick ones share a row.
      expect(top('Check-in'), top('Requests'));
      expect(top('Requests'), top('Messages'));
    });

    testWidgets('fits a phone screen without scrolling or overflow',
        (tester) async {
      await pump(tester, const VenueMorePage());
      tester.view.physicalSize = const Size(360, 740);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final last = tester.getBottomLeft(find.text('Manage on the web')).dy;
      // Above the bottom bar, which takes about 100 px.
      expect(last, lessThan(740 - 100));
    });

    testWidgets('Requests, Check-in and Messages open their screens', (
      tester,
    ) async {
      await pump(tester, const VenueMorePage());

      await tester.tap(find.text('Check-in'));
      await tester.pumpAndSettle();
      expect(find.text('AT ${RouteNames.spaceVenueCheckIn}'), findsOneWidget);
    });
  });

  group('Declining a booked event', () {
    VenueRequest booked(
      String id, {
      RequestStatus status = RequestStatus.approved,
      String? bookingStatus = 'pending',
      String? venueId,
      DateTime? startAt,
    }) =>
        VenueRequest(
          id: id,
          venueName: 'Sky Hall',
          eventName: 'Ada Birthday',
          status: status,
          bookingStatus: bookingStatus,
          venueId: venueId,
          startAt: startAt,
        );

    // A button inside the decline sheet (mobile#511).
    Finder inSheet(String text) => find.descendant(
          of: find.byType(BookingDeclineSheet),
          matching: find.text(text),
        );

    test('a request reads the booking status and who declined', () {
      final r = VenueRequest.tryParse({
        'id': 'r1',
        'status': 'rejected',
        'rejectionReason': 'supplier_declined',
        'booking': {'status': 'pending'},
        'event': {'name': 'Ada Birthday'},
        'venue': {'name': 'Sky Hall'},
      })!;

      expect(r.bookingStatus, 'pending');
      expect(r.declinedBySupplier, isTrue);
      // A provider turning down a request is not the same thing.
      expect(
        VenueRequest.tryParse({
          'id': 'r2',
          'status': 'rejected',
          'rejectionReason': 'provider_declined',
        })!
            .declinedBySupplier,
        isFalse,
      );
    });

    test('only an unpaid, still-live booked item can be declined', () {
      expect(booked('a').canDecline, isTrue);
      expect(booked('a', status: RequestStatus.pending).canDecline, isTrue);
      // Not yet attached to a booking: nothing has been paid.
      expect(booked('a', bookingStatus: null).canDecline, isTrue);
      // Paid, or past paid.
      expect(booked('a', bookingStatus: 'confirmed').canDecline, isFalse);
      expect(booked('a', bookingStatus: 'completed').canDecline, isFalse);
      // Already gone, or still waiting for a first answer.
      expect(booked('a', status: RequestStatus.rejected).canDecline, isFalse);
      expect(booked('a', status: RequestStatus.cancelled).canDecline, isFalse);
      expect(
        booked('a', status: RequestStatus.awaitingYou).canDecline,
        isFalse,
      );
    });

    testWidgets('offers it on an unpaid booked item, and not on a paid one', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [
          booked('r1'),
          booked('r2', bookingStatus: 'confirmed'),
          booked('r3', status: RequestStatus.rejected),
        ],
      );

      expect(find.text('Decline this booking'), findsOneWidget);
    });

    testWidgets('asks first, then declines and says so', (tester) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [booked('r1')],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      expect(find.text("Why can't Sky Hall host this?"), findsOneWidget);
      verifyNever(
        () => api.patch(ApiEndpoints.requestReview('r1'), any()),
      );
      // Nothing to send until a reason is picked.
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();
      verifyNever(
        () => api.patch(ApiEndpoints.requestReview('r1'), any()),
      );

      await tester.tap(find.text("Doesn't suit this event"));
      await tester.pumpAndSettle();
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();

      verify(
        () => api.patch(
          ApiEndpoints.requestReview('r1'),
          {
            'type': 'venue',
            'action': 'decline',
            'cause': 'other',
            'reason': 'not_suitable',
          },
        ),
      ).called(1);
      expect(
        find.text('You declined. The host and the citizen were told.'),
        findsOneWidget,
      );
    });

    testWidgets('can say the Supplier is busy with another booking', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [booked('r1')],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Already booked that day'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();

      verify(
        () => api.patch(
          ApiEndpoints.requestReview('r1'),
          {
            'type': 'venue',
            'action': 'decline',
            'cause': 'busy',
            'reason': 'already_booked',
          },
        ),
      ).called(1);
    });

    testWidgets('Something else needs a note, which is sent', (tester) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [booked('r1')],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Something else'));
      await tester.pumpAndSettle();
      expect(find.text('Tell them why'), findsOneWidget);
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();
      verifyNever(() => api.patch(ApiEndpoints.requestReview('r1'), any()));

      await tester.enterText(
        find.byKey(const Key('booking-decline-note')),
        '  Private party that night ',
      );
      await tester.pumpAndSettle();
      expect(find.text('Tell them why'), findsNothing);
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();

      verify(
        () => api.patch(
          ApiEndpoints.requestReview('r1'),
          {
            'type': 'venue',
            'action': 'decline',
            'cause': 'other',
            'reason': 'other',
            'note': 'Private party that night',
          },
        ),
      ).called(1);
    });

    testWidgets('Already booked blocks the day on the calendar too', (
      tester,
    ) async {
      when(() => api.post(any(), any())).thenAnswer((_) async => {});
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [
          booked('r1', venueId: 'v1', startAt: DateTime(2099, 12, 25, 18)),
        ],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Already booked that day'));
      await tester.pumpAndSettle();
      // Ticked for Already booked.
      final box = tester.widget<CheckboxListTile>(
        find.byKey(const Key('booking-decline-block-day')),
      );
      expect(box.value, isTrue);
      expect(
        find.text('Also block Fri, Dec 25 on my calendar'),
        findsOneWidget,
      );
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();

      verify(
        () => api.post(
          ApiEndpoints.venueBlockedDates('v1'),
          {'date': '2099-12-25'},
        ),
      ).called(1);
      expect(
        find.text('You declined. The host and the citizen were told.'),
        findsOneWidget,
      );
    });

    testWidgets('unticking it leaves the calendar alone', (tester) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [
          booked('r1', venueId: 'v1', startAt: DateTime(2099, 12, 25, 18)),
        ],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Closed that day'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('booking-decline-block-day')));
      await tester.pumpAndSettle();
      // Picking another reason no longer ticks it again.
      await tester.tap(find.text('Already booked that day'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();

      verifyNever(() => api.post(any(), any()));
    });

    testWidgets('a block that fails says so; the decline stands', (
      tester,
    ) async {
      when(() => api.post(any(), any())).thenThrow(
        const ServerException('Calendar unavailable'),
      );
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [
          booked('r1', venueId: 'v1', startAt: DateTime(2099, 12, 25, 18)),
        ],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Already booked that day'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();

      verify(() => api.patch(ApiEndpoints.requestReview('r1'), any()))
          .called(1);
      expect(
        find.text(
          "Declined, but the day wasn't blocked. Block it from your calendar.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('without a known venue and day there is nothing to block', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [booked('r1')],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('booking-decline-block-day')), findsNothing);
    });

    testWidgets('backing out of the question declines nothing', (tester) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [booked('r1')],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();

      verifyNever(() => api.patch(any(), any()));
    });

    testWidgets("shows the server's reason when it refuses", (tester) async {
      when(() => api.patch(any(), any())).thenThrow(
        const ServerException(
          'This booking is already paid, so it can no longer be declined.',
        ),
      );
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [booked('r1')],
      );

      await tester.tap(find.text('Decline this booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Doesn't suit this event"));
      await tester.pumpAndSettle();
      await tester.tap(inSheet('Decline this booking'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This booking is already paid, so it can no longer be declined.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a waiting request still has its own Accept and Decline', (
      tester,
    ) async {
      await pump(
        tester,
        const VenueRequestsPage(),
        requests: [_request('r1')],
      );

      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);
      expect(find.text('Decline this booking'), findsNothing);
    });
  });
}
