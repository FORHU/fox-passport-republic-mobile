import 'package:flutter/material.dart';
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
}
