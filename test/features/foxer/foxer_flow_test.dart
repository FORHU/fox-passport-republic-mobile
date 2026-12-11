import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/foxer/data/foxer_repository.dart';
import 'package:flutter_template/features/foxer/presentation/pages/foxer_profile_page.dart';
import 'package:flutter_template/features/foxer/presentation/pages/match_request_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/foxers/foxer_profile.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import '../../support/future_day.dart';

class _MockApi extends Mock implements ApiService {}

class _MockGateway extends Mock implements PaymentGateway {}

const _row = CatalogItem(
  id: 'f1',
  kind: CatalogKind.foxers,
  title: 'Maria Mayor',
  city: 'Davao City',
);

const _json = <String, dynamic>{
  'id': 'f1',
  'name': 'Maria Mayor',
  'imgId': null,
  'city': 'Davao City',
  'state': 'Davao del Sur',
  'roleType': ['eventFoxer'],
  'identityVerifiedAt': '2026-01-01T00:00:00.000Z',
  'avgRating': '4.8',
  'reviewCount': 12,
  'eventTemplates': [
    {'id': 't1', 'name': 'Garden Birthday', 'category': 'birthday'},
  ],
  'venues': [
    {
      'id': 'v1',
      'name': 'Sky Hall',
      'price': '25000',
      'billingRate': 'daily',
      'capacity': 200,
      'images': [
        {'url': 'https://example.com/a.jpg'},
      ],
    },
  ],
  'assets': <Object>[],
  'services': [
    {'id': 's1', 'name': 'Photographer', 'price': 6000, 'billingRate': 'daily'},
  ],
};

List<Override> _overrides(FoxerProfile profile, {ApiService? api}) => [
      foxerProfileProvider.overrideWith((ref, item) async => profile),
      if (api != null)
        foxerRepositoryProvider.overrideWithValue(FoxerRepository(api)),
      displayCurrencyProvider.overrideWithValue('PHP'),
      fxRatesProvider.overrideWith((ref) async => null),
      profileLocationProvider
          .overrideWith((ref) async => const ProfileLocation()),
    ];

Widget _app(Widget home, List<Override> overrides) => ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void main() {
  group('FoxerProfile', () {
    final profile = FoxerProfile.fromJson(_json);

    test('reads the person, their rating and where they are', () {
      expect(profile.name, 'Maria Mayor');
      expect(profile.verified, isTrue);
      expect(profile.rating, 4.8);
      expect(profile.reviewCount, 12);
      expect(profile.place, 'Davao City, Davao del Sur');
      expect(profile.roles, ['eventFoxer']);
    });

    test('turns everything they offer into catalog rows of the right kind', () {
      expect(profile.offers.map((o) => o.kind), [
        CatalogKind.events,
        CatalogKind.venues,
        CatalogKind.services,
      ]);
      final hall = profile.offers.firstWhere((o) => o.id == 'v1');
      expect(hall.price, 25000);
      expect(hall.capacity, 200);
      expect(hall.imageUrl, 'https://example.com/a.jpg');
      expect(hall.host, 'Maria Mayor');
    });

    test('reads the specialties of a Provider by name', () {
      final provider = FoxerProfile.fromJson(const {
        'id': 'p',
        'name': 'Sample Studio',
        'specialties': [
          {'slug': 'photography', 'name': 'Photography'},
          {'slug': 'videography', 'name': 'Videography'},
          {'slug': 'bad'},
        ],
      });
      expect(provider.specialties, ['Photography', 'Videography']);
    });

    test('a bare Foxer has nothing optional', () {
      final bare = FoxerProfile.fromJson(const {'id': 'x', 'name': 'Bare'});
      expect(bare.offers, isEmpty);
      expect(bare.verified, isFalse);
      expect(bare.rating, isNull);
      expect(bare.specialties, isEmpty);
    });
  });

  group('FoxerRepository', () {
    test('asks the API for the whole profile', () async {
      final api = _MockApi();
      when(() => api.get(ApiEndpoints.foxerById('f1')))
          .thenAnswer((_) async => {'data': _json});

      final loaded = await FoxerRepository(api).load(_row);

      expect(loaded.name, 'Maria Mayor');
    });

    test('a sample row is described locally, without the network', () async {
      final api = _MockApi();
      final loaded = await FoxerRepository(api).load(
        const CatalogItem(
          id: 'sample-foxer-1',
          kind: CatalogKind.foxers,
          title: 'Rico Rival',
          isSample: true,
        ),
      );

      expect(loaded.isSample, isTrue);
      expect(loaded.offers, isNotEmpty);
      verifyZeroInteractions(api);
    });
  });

  group('profile page', () {
    testWidgets('shows the Foxer, their rating and what they offer', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          const FoxerProfilePage(item: _row),
          _overrides(
            FoxerProfile.fromJson(
              Map<String, dynamic>.of(_json)..['venues'] = <Object>[],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Maria Mayor'), findsWidgets);
      expect(find.text('Event Foxer'), findsOneWidget);
      expect(find.text('Davao City, Davao del Sur'), findsOneWidget);
      expect(find.text('4.8 · 12 reviews'), findsOneWidget);
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      expect(find.text('Match me'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
      // Role first: an Event Foxer opens on their Packages.
      expect(find.text('Packages'), findsOneWidget);
      expect(find.text('Garden Birthday'), findsOneWidget);
      expect(find.text('Photographer'), findsNothing);

      await tester.tap(find.text('Services'));
      await tester.pumpAndSettle();
      expect(find.text('Photographer'), findsOneWidget);
      expect(find.text('₱6,000/day'), findsOneWidget);

      await tester.tap(find.text('Reviews'));
      await tester.pumpAndSettle();
      expect(find.text('12 reviews from checked-in guests'), findsOneWidget);
    });

    testWidgets('Match me opens the request form for this Foxer', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      CatalogItem? sentTo;
      final router = GoRouter(
        initialLocation: RouteNames.foxer,
        routes: [
          GoRoute(
            path: RouteNames.foxer,
            builder: (_, __) => const FoxerProfilePage(item: _row),
          ),
          GoRoute(
            path: RouteNames.match,
            builder: (_, state) {
              sentTo = state.extra as CatalogItem?;
              return const Scaffold(body: Text('MATCH FORM'));
            },
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(
            FoxerProfile.fromJson(
              Map<String, dynamic>.of(_json)..['venues'] = <Object>[],
            ),
          ),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Match me'));
      await tester.pumpAndSettle();

      expect(find.text('MATCH FORM'), findsOneWidget);
      expect(sentTo?.id, 'f1');
    });

    testWidgets('a service they offer opens its booking page', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      CatalogItem? opened;
      final router = GoRouter(
        initialLocation: RouteNames.foxer,
        routes: [
          GoRoute(
            path: RouteNames.foxer,
            builder: (_, __) => const FoxerProfilePage(item: _row),
          ),
          GoRoute(
            path: RouteNames.itemBooking,
            builder: (_, state) {
              opened = state.extra as CatalogItem?;
              return const Scaffold(body: Text('ITEM BOOKING'));
            },
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(
            FoxerProfile.fromJson(
              Map<String, dynamic>.of(_json)..['venues'] = <Object>[],
            ),
          ),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Services'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Photographer'));
      await tester.pumpAndSettle();

      expect(find.text('ITEM BOOKING'), findsOneWidget);
      expect(opened?.id, 's1');
      expect(opened?.kind, CatalogKind.services);
    });
  });

  group('match request page', () {
    MatchRequestsRepository repo(ApiService api) =>
        MatchRequestsRepository(api, _MockGateway());

    Future<void> open(
      WidgetTester tester,
      ApiService api, {
      Map<String, dynamic> json = _json,
    }) async {
      tester.view
        ..physicalSize = const Size(800, 2600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          const MatchRequestPage(item: _row),
          [
            ..._overrides(FoxerProfile.fromJson(json), api: api),
            matchRequestsRepositoryProvider.overrideWithValue(repo(api)),
            currentUserIdProvider.overrideWithValue('c1'),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    ElevatedButton send(WidgetTester tester) =>
        tester.widget<ElevatedButton>(find.byType(ElevatedButton));

    testWidgets('a package needs a day, then is sent as a match request', (
      tester,
    ) async {
      final api = _MockApi();
      when(() => api.get(ApiEndpoints.placesMine))
          .thenAnswer((_) async => {'data': <Object>[]});
      when(() => api.post(ApiEndpoints.matchRequests, any())).thenAnswer(
        (_) async => {
          'data': {
            'id': 'mr1',
            'clientId': 'c1',
            'foxerId': 'f1',
            'kind': 'package',
            'state': 'awaiting_foxer',
            'startAt': '2030-01-01T00:00:00.000Z',
            'guestCount': 3,
          },
        },
      );
      await open(tester, api);

      expect(send(tester).onPressed, isNull, reason: 'no day chosen yet');
      // The guests stepper's icon-only buttons say what they do.
      expect(find.byTooltip('Decrease How many guests?'), findsOneWidget);
      expect(find.byTooltip('Increase How many guests?'), findsOneWidget);
      expect(find.text('Garden Birthday'), findsOneWidget);
      expect(find.text('Sky Hall'), findsOneWidget);
      expect(find.text('My own idea'), findsOneWidget);
      // Gear and services are quotation lines, not requests.
      expect(find.text('Photographer'), findsNothing);

      await tester.tap(find.text('Garden Birthday'));
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      await tapFutureDay(tester);
      await tester.pumpAndSettle();
      expect(send(tester).onPressed, isNotNull);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      final sent = verify(
        () => api.post(ApiEndpoints.matchRequests, captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(sent['kind'], 'package');
      expect(sent['templateId'], 't1');
      expect(sent['foxerId'], 'f1');
      expect(sent['guestCount'], 3);
      expect(sent.containsKey('venueId'), isFalse);
      expect(find.text('Request sent'), findsOneWidget);
    });

    testWidgets('a Venue is sent with its id', (tester) async {
      final api = _MockApi();
      when(() => api.get(ApiEndpoints.placesMine))
          .thenAnswer((_) async => {'data': <Object>[]});
      when(() => api.post(ApiEndpoints.matchRequests, any()))
          .thenAnswer((_) async => {'data': <String, dynamic>{}});
      await open(tester, api);

      await tester.tap(find.text('Sky Hall'));
      await tester.pumpAndSettle();
      await tapFutureDay(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      final sent = verify(
        () => api.post(ApiEndpoints.matchRequests, captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(sent['kind'], 'venue');
      expect(sent['venueId'], 'v1');
    });

    testWidgets("an own idea needs one of the Citizen's Places", (
      tester,
    ) async {
      final api = _MockApi();
      when(() => api.get(ApiEndpoints.placesMine)).thenAnswer(
        (_) async => {
          'data': [
            {'id': 'p1', 'name': "Lola's garden", 'city': 'Davao City'},
            {'id': 'p2', 'name': 'Old house', 'archived': true},
          ],
        },
      );
      when(() => api.post(ApiEndpoints.matchRequests, any()))
          .thenAnswer((_) async => {'data': <String, dynamic>{}});
      await open(tester, api);

      // "My own idea" is chosen first.
      await tapFutureDay(tester);
      await tester.pumpAndSettle();
      expect(send(tester).onPressed, isNull, reason: 'no Place chosen yet');
      expect(find.text('Old house'), findsNothing, reason: 'archived');

      await tester.tap(find.text("Lola's garden, Davao City"));
      await tester.pumpAndSettle();
      expect(send(tester).onPressed, isNotNull);
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      final sent = verify(
        () => api.post(ApiEndpoints.matchRequests, captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(sent['kind'], 'own_idea');
      expect(sent['placeId'], 'p1');
    });

    testWidgets('someone who is not an Event Foxer cannot be asked', (
      tester,
    ) async {
      final api = _MockApi();
      await open(
        tester,
        api,
        json: Map<String, dynamic>.of(_json)..['roleType'] = ['providerFoxer'],
      );
      expect(
        find.text("Maria Mayor isn't an Event Foxer, "
            "so they can't take match requests."),
        findsOneWidget,
      );
      expect(find.byType(ElevatedButton), findsNothing);
    });
  });
}
