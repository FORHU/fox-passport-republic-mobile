import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/shared/widgets/location_card.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  // A native map cannot be built in a widget test: use the flat stand-in.
  setUp(() => FoxMap.nativeOverride = false);
  tearDown(() => FoxMap.nativeOverride = null);

  testWidgets('with a pin: the heading, the place, a map and the chip', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const LocationCard(
          title: "Where you'll be",
          place: 'Cebu City, Cebu',
          lat: 10.3157,
          lng: 123.8854,
          mapboxToken: 'pk.test-token',
        ),
      ),
    );
    await tester.pump();

    expect(find.text("Where you'll be"), findsOneWidget);
    expect(find.text('Cebu City, Cebu'), findsOneWidget);
    expect(find.byType(FoxMap), findsOneWidget);
    expect(find.byType(FoxMapMarkers), findsOneWidget);
    expect(find.text('Exact location provided after booking'), findsOneWidget);
    // The exact spot is only given after booking: nothing to open Maps with.
    expect(find.text('Directions'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws Mapbox Standard at night, and leaves scrolling alone', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const LocationCard(
          title: 'Location',
          place: 'Baguio',
          lat: 16.4,
          lng: 120.6,
          mapboxToken: 'pk.test-token',
        ),
      ),
    );
    await tester.pump();

    final map = tester.widget<FoxMap>(find.byType(FoxMap));
    expect(map.token, 'pk.test-token');
    expect(map.night, isTrue);
    // A preview inside a scrolling page: touches go to the page.
    expect(map.interactive, isFalse);
  });

  testWidgets('a pin without a Mapbox token falls back to the placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const LocationCard(
          title: 'Location',
          place: 'Baguio',
          lat: 16.4,
          lng: 120.6,
          mapboxToken: '  ',
        ),
      ),
    );

    expect(find.byType(FoxMap), findsNothing);
    expect(find.byIcon(Icons.location_off_outlined), findsOneWidget);
    expect(find.text('Baguio'), findsOneWidget);
  });

  testWidgets('without a pin: the place and a placeholder, no map', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const LocationCard(title: 'Location', place: 'Baguio, Benguet')),
    );

    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Baguio, Benguet'), findsOneWidget);
    expect(find.byType(FoxMap), findsNothing);
    expect(find.byIcon(Icons.location_off_outlined), findsOneWidget);
    expect(find.text('Exact location provided after booking'), findsOneWidget);
  });

  testWidgets('a pin alone is enough, with no place to name', (tester) async {
    await tester.pumpWidget(
      _app(
        const LocationCard(
          title: 'Location',
          place: '',
          lat: 16.4,
          lng: 120.6,
          mapboxToken: 'pk.test-token',
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FoxMap), findsOneWidget);
  });

  testWidgets('one coordinate is not a pin', (tester) async {
    await tester.pumpWidget(
      _app(const LocationCard(title: 'Location', place: 'Baguio', lat: 16.4)),
    );

    expect(find.byType(FoxMap), findsNothing);
  });

  testWidgets('draws nothing with no place and no pin', (tester) async {
    await tester.pumpWidget(
      _app(const LocationCard(title: 'Location', place: '  ')),
    );

    expect(find.text('Location'), findsNothing);
    expect(find.byType(FoxMap), findsNothing);
  });

  group('the full-screen map (mobile#713)', () {
    Future<void> openPreview(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          const LocationCard(
            title: "Where you'll be",
            place: 'Quezon City, Metro Manila',
            lat: 14.65,
            lng: 121.05,
            mapboxToken: 'pk.test-token',
          ),
        ),
      );
      // Newer Flutter sends a system-fonts message while the first test runs;
      // let it land and draw its frame now, not after the test has ended.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }

    testWidgets('opens on a tap, movable, with the pin and the note', (
      tester,
    ) async {
      await openPreview(tester);
      expect(
        tester.widget<FoxMap>(find.byType(FoxMap)).interactive,
        isFalse,
      );

      await tester.tap(find.byKey(const Key('location-open-map')));
      await tester.pumpAndSettle();

      final map = tester.widget<FoxMap>(find.byType(FoxMap).last);
      expect(map.interactive, isTrue);
      expect(map.centerLat, 14.65);
      expect(map.markers, hasLength(1));
      // Painted, so the native map draws the pin and it stays on its spot
      // while the map is dragged.
      expect(map.markers.single.painter, isNotNull);
      expect(map.markers.single.anchor, Alignment.bottomCenter);
      expect(find.byKey(const Key('location-close-map')), findsOneWidget);
      // The page underneath is off screen: the note is the map's own.
      expect(
        find.text('Exact location provided after booking'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('names the place on a card in the theme colours', (
      tester,
    ) async {
      await openPreview(tester);
      await tester.tap(find.byKey(const Key('location-open-map')));
      await tester.pumpAndSettle();

      final card = find.byKey(const Key('location-map-heading'));
      expect(
        find.descendant(of: card, matching: find.text("Where you'll be")),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.text('Quezon City, Metro Manila'),
        ),
        findsOneWidget,
      );
      final box = tester.widget<Container>(card).decoration! as BoxDecoration;
      final fox = tester.element(card).fox;
      expect(box.color, fox.surface);
    });

    testWidgets('closes back to the page', (tester) async {
      await openPreview(tester);
      await tester.tap(find.byKey(const Key('location-open-map')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('location-close-map')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('location-close-map')), findsNothing);
      expect(find.byType(FoxMap), findsOneWidget);
    });

    testWidgets('a card with no pin has nothing to open', (tester) async {
      await tester.pumpWidget(
        _app(const LocationCard(title: 'Location', place: 'Baguio')),
      );

      expect(find.byKey(const Key('location-open-map')), findsNothing);
    });
  });
}
