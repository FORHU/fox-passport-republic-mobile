import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/home/presentation/pages/home_map_page.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_repository.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStorageService extends Mock implements StorageService {}

/// The phone's position, or none (permission denied).
class _FakeLocator implements DeviceLocator {
  _FakeLocator(this.at);

  final ({double lat, double lng})? at;
  int asked = 0;

  @override
  Future<LocateResult> locate({bool prompt = true}) async {
    asked++;
    final at = this.at;
    return at == null
        ? const LocateResult(LocateOutcome.denied)
        : LocateResult(LocateOutcome.ok, lat: at.lat, lng: at.lng);
  }

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async =>
      const DevicePlace();
}

const _events = [
  CatalogItem(
    id: 'e1',
    kind: CatalogKind.events,
    title: 'Golden Hour Rooftop',
    city: 'Pasig',
    category: 'social',
    lat: 14.57,
    lng: 121.06,
  ),
  CatalogItem(
    id: 'e2',
    kind: CatalogKind.events,
    title: 'Garden Wedding Fair',
    city: 'Pasig',
    category: 'wedding',
    lat: 14.58,
    lng: 121.07,
  ),
  // No coordinates: not on the map.
  CatalogItem(id: 'e3', kind: CatalogKind.events, title: 'Somewhere'),
];

/// Photographers: one with a place, one without.
const _photographers = [
  CatalogItem(
    id: 's1',
    kind: CatalogKind.services,
    title: 'Lens & Light Studio',
    category: 'photography',
    lat: 14.56,
    lng: 121.02,
  ),
  CatalogItem(
    id: 's2',
    kind: CatalogKind.services,
    title: 'No Pin Photos',
    category: 'photography',
  ),
];

const _videographers = [
  CatalogItem(
    id: 's3',
    kind: CatalogKind.services,
    title: 'Reel Makers',
    category: 'videography',
    lat: 14.55,
    lng: 121.03,
  ),
];

Widget _app({
  List<CatalogQuery>? asked,
  ValueChanged<CatalogItem>? onDetails,
  bool fails = false,
  DeviceLocator? locator,
}) {
  final storage = MockStorageService();
  when(storage.readUserModel).thenReturn(null);
  when(() => storage.getString(any())).thenReturn(null);
  return ProviderScope(
    retry: (_, __) => null,
    overrides: [
      storageServiceProvider.overrideWithValue(storage),
      deviceLocatorProvider.overrideWithValue(locator ?? _FakeLocator(null)),
      areaFilterProvider.overrideWithValue(
        const AreaFilter(city: 'Pasig', label: 'Pasig'),
      ),
      catalogProvider.overrideWith((ref, q) async {
        asked?.add(q);
        if (fails) throw Exception('offline');
        return switch (q.category) {
          'photography' => const CatalogPage(items: _photographers, total: 2),
          'videography' => const CatalogPage(items: _videographers, total: 1),
          _ => const CatalogPage(items: _events, total: 3),
        };
      }),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeMapPage(
        onDetails: onDetails ?? (_) {},
        onPlay: (_) {},
        unreadOf: (_) => 0,
      ),
    ),
  );
}

void main() {
  // A native map cannot be built in a widget test: use the flat stand-in.
  setUp(() => FoxMap.nativeOverride = false);
  tearDown(() => FoxMap.nativeOverride = null);

  testWidgets('pins only events with a place, and counts them', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('2 events near you'), findsOneWidget);
    expect(find.bySemanticsLabel('Golden Hour Rooftop'), findsOneWidget);
    expect(find.bySemanticsLabel('Somewhere'), findsNothing);
    expect(find.text('List'), findsOneWidget);
    expect(find.byTooltip('Show where I am'), findsOneWidget);
  });

  testWidgets('the header background fills the status-bar inset, opaque', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 47);
    tester.view.viewPadding = const FakeViewPadding(top: 47);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final band = find
        .ancestor(
          of: find.byType(HomeHeader),
          matching: find.byType(ColoredBox),
        )
        .first;
    expect(tester.getTopLeft(band).dy, 0);
    expect(tester.widget<ColoredBox>(band).color.a, 1);
  });

  testWidgets('the map cannot zoom out to blank space', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(tester.widget<FoxMap>(find.byType(FoxMap)).minZoom, 3);
  });

  testWidgets('selecting a pin brings it to the middle of the map', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final map = tester.getCenter(find.byType(FoxMap));
    final pin = find.bySemanticsLabel('Garden Wedding Fair');
    expect(tester.getRect(pin).bottomCenter, isNot(map));

    await tester.tap(pin);
    await tester.pumpAndSettle();

    // The pin's tail sits on its coordinate, which is now the map centre.
    expect(tester.getRect(pin).bottomCenter.dx, closeTo(map.dx, 0.5));
    expect(tester.getRect(pin).bottomCenter.dy, closeTo(map.dy, 0.5));
  });

  testWidgets('tapping a pin shows its card; Details opens the event', (
    tester,
  ) async {
    CatalogItem? opened;
    await tester.pumpWidget(_app(onDetails: (e) => opened = e));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing, reason: 'nothing selected');

    await tester.tap(find.bySemanticsLabel('Garden Wedding Fair'));
    await tester.pumpAndSettle();

    expect(find.text('2 OF 2'), findsOneWidget);
    // The cards page side to side; the one before peeks in from the left.
    await tester.tap(find.text('Details').last);
    expect(opened?.id, 'e2');
  });

  testWidgets("a category pins its Foxers' listings where they are", (
    tester,
  ) async {
    final asked = <CatalogQuery>[];
    final opened = <CatalogItem>[];
    await tester.pumpWidget(_app(asked: asked, onDetails: opened.add));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-photo_video')));
    await tester.pumpAndSettle();

    // Both categories behind Photo & video, each a services list.
    expect(
      asked.where((q) => q.category != null).map((q) => q.category),
      containsAll(['photography', 'videography']),
    );
    expect(
      asked.where((q) => q.category != null).map((q) => q.kind).toSet(),
      {CatalogKind.services},
    );
    expect(find.text('2 Foxers near you'), findsOneWidget);
    expect(find.bySemanticsLabel('Lens & Light Studio'), findsOneWidget);
    expect(find.bySemanticsLabel('Reel Makers'), findsOneWidget);
    expect(find.bySemanticsLabel('No Pin Photos'), findsNothing);
    expect(find.bySemanticsLabel('Golden Hour Rooftop'), findsNothing);

    // Its pin sits at the listing's own place.
    final pin = tester
        .widget<FoxMap>(find.byType(FoxMap))
        .markers
        .firstWhere((m) => m.lat == 14.56);
    expect(pin.lng, 121.02);

    await tester.tap(find.bySemanticsLabel('Lens & Light Studio'));
    await tester.pumpAndSettle();
    expect(find.text('Photos'), findsWidgets);
    await tester.tap(find.text('Details').first);
    await tester.pumpAndSettle();
    expect(opened.single.id, 's1');

    // All: the events again.
    await tester.tap(find.byKey(const Key('home-shortcut-all')));
    await tester.pumpAndSettle();
    expect(find.text('2 events near you'), findsOneWidget);
  });

  test("a category's pins are nearest first, to frame the close ones", () {
    CatalogItem at(String id, double lat, double lng) => CatalogItem(
          id: id,
          kind: CatalogKind.services,
          title: id,
          lat: lat,
          lng: lng,
        );
    final pins = [
      at('cebu', 10.31, 123.89),
      at('makati', 14.55, 121.02),
      at('baguio', 16.40, 120.59),
    ];
    const manila = (lat: 14.60, lng: 120.98);
    expect(
      homeMapPins(pins, from: manila).map((p) => p.id),
      ['makati', 'baguio', 'cebu'],
    );
    // Without a place, as they came.
    expect(homeMapPins(pins).map((p) => p.id), ['cebu', 'makati', 'baguio']);
  });

  test('the map asks for venues near the area, and Providers anywhere', () {
    expect(homeMapQueries(null, city: 'Pasig').single.kind, CatalogKind.events);
    final venues = homeMapQueries('venues', city: 'Pasig').single;
    expect((venues.kind, venues.city), (CatalogKind.venues, 'Pasig'));
    final lights = homeMapQueries('lights', city: 'Pasig').single;
    expect((lights.kind, lights.category), (CatalogKind.gear, 'lighting'));
    expect(
      homeMapQueries('host_dj').map((q) => (q.kind, q.category)).toList(),
      [(CatalogKind.services, 'mc'), (CatalogKind.services, 'dj')],
    );
  });

  testWidgets('the phone gets a pin, and the Foxers nearest it come first', (
    tester,
  ) async {
    // Right next to the Garden Wedding Fair.
    final locator = _FakeLocator((lat: 14.581, lng: 121.071));
    await tester.pumpWidget(_app(locator: locator));
    await tester.pumpAndSettle();

    expect(locator.asked, greaterThan(0));
    expect(find.byKey(const Key('home-map-me')), findsOneWidget);
    expect(find.bySemanticsLabel('You are here'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Garden Wedding Fair'));
    await tester.pumpAndSettle();
    // Nearest first: the fair is the first card.
    expect(find.text('1 OF 2'), findsOneWidget);
  });

  testWidgets('without the phone location there is no pin and no fuss', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-map-me')), findsNothing);
    expect(find.bySemanticsLabel('Golden Hour Rooftop'), findsOneWidget);
    expect(find.text("We couldn't find your location."), findsNothing);
  });

  test('the first view frames the phone and its nearest pins', () {
    final pins = [
      for (var i = 0; i < 10; i++)
        CatalogItem(
          id: 'p$i',
          kind: CatalogKind.services,
          title: 'P$i',
          lat: 14.5 + i / 100,
          lng: 121,
        ),
    ];
    const me = (lat: 14.49, lng: 121.0);
    final framed = homeMapFrame(pins, me: me);
    expect(framed.first, me);
    expect(framed, hasLength(homeMapFramed + 1));
    expect(framed.last, (lat: pins[homeMapFramed - 1].lat!, lng: 121.0));
    expect(homeMapFrame(pins), hasLength(homeMapFramed));
    expect(homeMapFrame(const [], me: me), [me]);
  });

  testWidgets('a failed load says so', (tester) async {
    await tester.pumpWidget(_app(fails: true));
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
  });
}
