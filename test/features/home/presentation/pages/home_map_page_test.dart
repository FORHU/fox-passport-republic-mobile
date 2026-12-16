import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/home/presentation/pages/home_map_page.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_repository.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStorageService extends Mock implements StorageService {}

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

Widget _app({
  ValueChanged<CatalogItem>? onDetails,
  bool fails = false,
}) {
  final storage = MockStorageService();
  when(storage.readUserModel).thenReturn(null);
  when(() => storage.getString(any())).thenReturn(null);
  return ProviderScope(
    retry: (_, __) => null,
    overrides: [
      storageServiceProvider.overrideWithValue(storage),
      areaFilterProvider.overrideWithValue(
        const AreaFilter(city: 'Pasig', label: 'Pasig'),
      ),
      catalogProvider.overrideWith((ref, q) async {
        if (fails) throw Exception('offline');
        return const CatalogPage(items: _events, total: 3);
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

  testWidgets('a chip narrows the pins to its occasion', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wedding'));
    await tester.pumpAndSettle();

    expect(find.text('1 event near you'), findsOneWidget);
    expect(find.bySemanticsLabel('Golden Hour Rooftop'), findsNothing);
  });

  testWidgets('a failed load says so', (tester) async {
    await tester.pumpWidget(_app(fails: true));
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
  });
}
