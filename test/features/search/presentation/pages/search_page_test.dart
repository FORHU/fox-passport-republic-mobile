import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/features/home/data/globe_stops_provider.dart';
import 'package:flutter_template/features/map/presentation/widgets/places_globe.dart';
import 'package:flutter_template/features/search/presentation/pages/search_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_repository.dart';
import 'package:flutter_template/shared/favorites/favorites_repository.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/widgets/segmented_pills.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _venues = [
  CatalogItem(
    id: 'v1',
    kind: CatalogKind.venues,
    title: 'Sky Hall',
    city: 'Davao City',
    capacity: 200,
    price: 25000,
    billingRate: 'daily',
  ),
  CatalogItem(
    id: 'v2',
    kind: CatalogKind.venues,
    title: 'averie',
    city: 'Baguio',
    capacity: 150,
    price: 15000,
    billingRate: 'daily',
  ),
];

const _events = [
  CatalogItem(
    id: 'e1',
    kind: CatalogKind.events,
    title: 'Rooftop Launch Night',
    city: 'Manila',
    category: 'corporate',
    host: 'Ivan Dela Cruz',
    price: 0,
  ),
];

const _gear = [
  CatalogItem(
    id: 'g1',
    kind: CatalogKind.gear,
    title: 'Sound system',
    city: 'Davao City',
    price: 3500,
    billingRate: 'daily',
  ),
];

Widget _app({
  CatalogKind kind = CatalogKind.venues,
  bool autofocus = false,
  String? category,
  List<CatalogQuery>? asked,
}) {
  return ProviderScope(
    overrides: [
      catalogProvider.overrideWith((ref, q) async {
        asked?.add(q);
        final items = switch (q.kind) {
          CatalogKind.events => _events,
          CatalogKind.gear => _gear,
          CatalogKind.services => const <CatalogItem>[],
          _ => _venues,
        };
        return CatalogPage(items: items, total: items.length);
      }),
      favoriteIdsProvider.overrideWith((ref) async => {}),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SearchPage(
        initialKind: kind,
        initialCategory: category,
        autofocus: autofocus,
      ),
    ),
  );
}

/// Search with the free events list behind it, as in the app.
Widget _routedApp({required bool publicEvents}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const SearchPage(autofocus: true),
      ),
      GoRoute(
        path: '/free-events',
        builder: (_, __) => const Scaffold(body: Text('free events list')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      catalogProvider.overrideWith(
        (ref, q) async => const CatalogPage(items: [], total: 0),
      ),
      favoriteIdsProvider.overrideWith((ref) async => {}),
      publicEventsEnabledProvider.overrideWithValue(publicEvents),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  setUp(() {
    AppConfig.instance = const AppConfig.dev(useMock: true);
  });

  testWidgets('lists venues as large photo cards with price and guests', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('2 VENUES'), findsOneWidget);
    expect(find.text('Sky Hall'), findsOneWidget);
    expect(find.text('Davao City · 200 guests'), findsOneWidget);
    expect(find.text('₱25,000/day'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the switch changes what is listed', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    expect(find.text('1 EVENT'), findsOneWidget);
    expect(find.text('Rooftop Launch Night'), findsOneWidget);
    expect(find.text('Sky Hall'), findsNothing);
  });

  testWidgets('applies city, price, and capacity search filters',
      (tester) async {
    CatalogQuery? latestQuery;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProvider.overrideWith((ref, q) async {
            latestQuery = q;
            return CatalogPage(items: _venues, total: _venues.length);
          }),
          favoriteIdsProvider.overrideWith((ref) async => {}),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SearchPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'Davao City');
    await tester.enterText(find.byType(TextField).at(2), '10000');
    await tester.enterText(find.byType(TextField).at(4), '80');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(latestQuery?.city, 'Davao City');
    expect(latestQuery?.minPrice, 10000);
    expect(latestQuery?.minCapacity, 80);
    expect(find.text('Sky Hall'), findsOneWidget);
  });

  testWidgets('offers three choices, with Providers under Foxers', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Cards carry a tag of their own, so look only inside the switch.
    Finder inSwitch(String label) => find.descendant(
          of: find.byType(SegmentedPills<CatalogKind>),
          matching: find.text(label),
        );
    expect(inSwitch('Events'), findsOneWidget);
    expect(inSwitch('Venues'), findsOneWidget);
    expect(inSwitch('Foxers'), findsOneWidget);
    expect(find.text('Gear'), findsNothing);
    expect(find.text('Services'), findsNothing);

    await tester.tap(inSwitch('Foxers'));
    await tester.pumpAndSettle();

    expect(find.text('People'), findsOneWidget);
    expect(find.text('Providers'), findsOneWidget);
    // Side by side, each as wide as its label.
    expect(
      tester.getCenter(find.text('People')).dy,
      tester.getCenter(find.text('Providers')).dy,
    );
    expect(find.text('Gear'), findsNothing);
    expect(find.text('Services'), findsNothing);

    await tester.tap(find.text('Providers'));
    await tester.pumpAndSettle();

    // All lists gear and services together.
    expect(find.byKey(const Key('provider-category-chips')), findsOneWidget);

    expect(find.text('Sound system'), findsOneWidget);
    expect(find.text('₱3,500/day'), findsOneWidget);
  });

  testWidgets('a deep link to gear opens Foxers on Providers', (
    tester,
  ) async {
    await tester.pumpWidget(_app(kind: CatalogKind.gear));
    await tester.pumpAndSettle();

    expect(find.text('Sound system'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    expect(find.text('2 PROVIDERS'), findsNothing, reason: 'services empty');
    expect(find.text('1 PROVIDER'), findsOneWidget);
  });

  testWidgets('a category opens Providers narrowed to it', (tester) async {
    final asked = <CatalogQuery>[];
    await tester.pumpWidget(_app(category: 'sound_system', asked: asked));
    await tester.pumpAndSettle();

    expect(find.text('Sound system'), findsOneWidget);
    // Gear categories are read from the gear browse, with the category.
    expect(
      asked.where(
        (q) => q.kind == CatalogKind.gear && q.category == 'sound_system',
      ),
      isNotEmpty,
    );
    expect(asked.where((q) => q.kind == CatalogKind.services), isEmpty);
    expect(
      find.byKey(const Key('provider-category-sound_system')),
      findsOneWidget,
      reason: 'the chosen category shows even before the list arrives',
    );
  });

  testWidgets('an unpriced event shows its category and host, not ₱0', (
    tester,
  ) async {
    await tester.pumpWidget(_app(kind: CatalogKind.events));
    await tester.pumpAndSettle();

    expect(find.text('Corporate'), findsOneWidget, reason: 'the tag');
    expect(find.text('Manila · by Ivan Dela Cruz'), findsOneWidget);
    expect(find.textContaining('₱0'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(SegmentedPills<CatalogKind>),
        matching: find.text('Events'),
      ),
      findsOneWidget,
    );
    expect(find.text('Events'), findsOneWidget, reason: 'only the chip');
  });

  testWidgets('opens on the kind it was given', (tester) async {
    await tester.pumpWidget(_app(kind: CatalogKind.events));
    await tester.pumpAndSettle();

    expect(find.text('Rooftop Launch Night'), findsOneWidget);
  });

  testWidgets('an empty result with a city offers to clear it', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProvider.overrideWith((ref, q) async {
            final items = q.city == null ? _venues : <CatalogItem>[];
            return CatalogPage(items: items, total: items.length);
          }),
          favoriteIdsProvider.overrideWith((ref) async => {}),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SearchPage(initialCity: 'Atlantis'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.text('Sky Hall'), findsOneWidget);
  });

  testWidgets('a failed load says so and can be retried', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        // Riverpod retries a failed provider by itself; this test wants the
        // error state, then a tap.
        retry: (_, __) => null,
        overrides: [
          catalogProvider.overrideWith((ref, q) async {
            calls++;
            if (calls == 1) throw Exception('offline');
            return CatalogPage(items: _venues, total: _venues.length);
          }),
          favoriteIdsProvider.overrideWith((ref) async => {}),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SearchPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Sky Hall'), findsOneWidget);
  });

  testWidgets('List and Map switch the same results page', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProvider.overrideWith(
            (ref, q) async =>
                CatalogPage(items: _venues, total: _venues.length),
          ),
          favoriteIdsProvider.overrideWith((ref) async => {}),
          globeStopsProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SearchPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 VENUES'), findsOneWidget);
    expect(find.byType(PlacesGlobe), findsNothing);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();

    expect(find.byType(PlacesGlobe), findsOneWidget);
    expect(find.text('Sky Hall'), findsNothing);

    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();

    expect(find.text('Sky Hall'), findsOneWidget);
  });

  testWidgets('opened plainly, it shows Recommended until you pick one', (
    tester,
  ) async {
    await tester.pumpWidget(_app(autofocus: true));
    await tester.pumpAndSettle();

    expect(find.text('What do you feel like?'), findsOneWidget);
    expect(find.text('RECOMMENDED'), findsOneWidget);
    expect(find.text('Popular near you'), findsOneWidget);
    expect(find.text('Sky Hall'), findsNothing, reason: 'no results yet');

    await tester.tap(find.text('Rooftop sunsets'));
    await tester.pumpAndSettle();

    expect(find.text('RECOMMENDED'), findsNothing);
    expect(find.text('1 EVENT'), findsOneWidget, reason: 'its kind is used');

    // The pick is remembered under Recent next time the box is empty.
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('RECENT'), findsOneWidget);
  });

  group('free events in Recommended (mobile#792)', () {
    testWidgets('a row opens the free events list, and is not a search', (
      tester,
    ) async {
      await tester.pumpWidget(_routedApp(publicEvents: true));
      await tester.pumpAndSettle();

      expect(find.text('Free events to join'), findsOneWidget);
      expect(find.text('Free entry'), findsOneWidget);

      await tester.tap(find.text('Free events to join'));
      await tester.pumpAndSettle();
      expect(find.text('free events list'), findsOneWidget);

      // Back on Search, it was not kept as a recent search.
      GoRouter.of(tester.element(find.text('free events list'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.text('RECOMMENDED'), findsOneWidget);
      expect(find.text('RECENT'), findsNothing);
    });

    testWidgets('no row while public events are off', (tester) async {
      await tester.pumpWidget(_routedApp(publicEvents: false));
      await tester.pumpAndSettle();

      expect(find.text('RECOMMENDED'), findsOneWidget);
      expect(find.text('Free events to join'), findsNothing);
    });
  });
}
