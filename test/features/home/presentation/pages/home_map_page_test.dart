import 'dart:ui' show Image, PictureRecorder, instantiateImageCodec;

import 'package:flutter/material.dart' hide Image;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/home/data/home_map_photos.dart';
import 'package:flutter_template/features/home/data/home_map_repository.dart';
import 'package:flutter_template/features/home/domain/home_map_pin.dart';
import 'package:flutter_template/features/home/presentation/pages/home_map_page.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_map_painters.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/l10n/generated/app_localizations_en.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map_native.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStorageService extends Mock implements StorageService {}

/// The phone's position, or why there is none.
class _FakeLocator implements DeviceLocator {
  _FakeLocator(this.at, {this.outcome = LocateOutcome.denied});

  final HomeMapPoint? at;
  final LocateOutcome outcome;
  int asked = 0;

  @override
  Future<LocateResult> locate({bool prompt = true}) async {
    asked++;
    final at = this.at;
    return at == null
        ? LocateResult(outcome)
        : LocateResult(LocateOutcome.ok, lat: at.lat, lng: at.lng);
  }

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async =>
      const DevicePlace();
}

HomeMapPin _pin(
  String id,
  CatalogKind kind,
  double lat,
  double lng, {
  String? category,
  String? reel,
  String? host,
  String? owner,
}) =>
    HomeMapPin(
      item: CatalogItem(
        id: id,
        kind: kind,
        title: id,
        city: 'Pasig',
        category: category,
        host: host,
        lat: lat,
        lng: lng,
      ),
      reelPostId: reel,
      ownerId: owner,
    );

/// All: an event, a venue and a Foxer, nearest the phone first.
final List<HomeMapPin> _all = [
  _pin(
    'Garden Wedding Fair',
    CatalogKind.events,
    14.58,
    121.07,
    category: 'wedding',
    reel: 'post-fair',
  ),
  _pin('Rooftop Hall', CatalogKind.venues, 14.57, 121.06),
  _pin(
    'Lens & Light Studio',
    CatalogKind.services,
    14.56,
    121.02,
    category: 'photography',
  ),
];

final List<HomeMapPin> _photographers = [
  _pin(
    'Lens & Light Studio',
    CatalogKind.services,
    14.56,
    121.02,
    category: 'photography',
  ),
  _pin(
    'Reel Makers',
    CatalogKind.services,
    14.55,
    121.03,
    category: 'videography',
  ),
];

Widget _app({
  List<HomeMapQuery>? asked,
  ValueChanged<CatalogItem>? onDetails,
  ValueChanged<String>? onProvider,
  ValueChanged<String>? onPlay,
  bool fails = false,
  DeviceLocator? locator,
  List<HomeMapPin>? pins,
  List<LocateOutcome>? opened,
  HomeMapPhotoLoader? photos,
}) {
  final storage = MockStorageService();
  when(storage.readUserModel).thenReturn(null);
  when(() => storage.getString(any())).thenReturn(null);
  return ProviderScope(
    retry: (_, __) => null,
    overrides: [
      storageServiceProvider.overrideWithValue(storage),
      deviceLocatorProvider.overrideWithValue(locator ?? _FakeLocator(null)),
      locationSettingsOpenerProvider.overrideWithValue(
        (outcome) async => opened?.add(outcome),
      ),
      if (photos != null) homeMapPhotoLoaderProvider.overrideWithValue(photos),
      areaFilterProvider.overrideWithValue(
        const AreaFilter(city: 'Pasig', label: 'Pasig'),
      ),
      homeMapPinsProvider.overrideWith((ref, q) async {
        asked?.add(q);
        if (fails) throw Exception('offline');
        if (q.categories.isNotEmpty) return _photographers;
        return pins ?? _all;
      }),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeMapPage(
        onDetails: onDetails ?? (_) {},
        onProvider: onProvider,
        onPlay: onPlay ?? (_) {},
        unreadOf: (_) => 0,
      ),
    ),
  );
}

/// A small photo of one colour.
Future<Image> _solidImage(Color color) {
  final recorder = PictureRecorder();
  Canvas(recorder).drawColor(color, BlendMode.src);
  return recorder.endRecording().toImage(40, 30);
}

List<FoxMapMarker> _markers(WidgetTester tester) =>
    tester.widget<FoxMap>(find.byType(FoxMap)).markers;

void main() {
  // A native map cannot be built in a widget test: use the flat stand-in.
  setUp(() => FoxMap.nativeOverride = false);
  tearDown(() => FoxMap.nativeOverride = null);

  testWidgets('All pins events, venues and Foxers, each with what it is', (
    tester,
  ) async {
    final asked = <HomeMapQuery>[];
    await tester.pumpWidget(_app(asked: asked));
    await tester.pumpAndSettle();

    expect(asked.last.categories, isEmpty);
    expect(find.bySemanticsLabel('Garden Wedding Fair'), findsOneWidget);
    expect(find.bySemanticsLabel('Rooftop Hall'), findsOneWidget);
    expect(find.bySemanticsLabel('Lens & Light Studio'), findsOneWidget);
    expect(find.byKey(const Key('home-map-kind-events')), findsOneWidget);
    expect(find.byKey(const Key('home-map-kind-venues')), findsOneWidget);
    expect(find.byKey(const Key('home-map-kind-services')), findsOneWidget);
    // Only the fair has a video.
    expect(find.byKey(const Key('home-map-reel')), findsOneWidget);
    expect(find.text('List'), findsOneWidget);
    expect(find.byTooltip('Show where I am'), findsOneWidget);
  });

  testWidgets('the header stays; categories come from the Category button', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byType(HomeHeader), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HomeHeader),
        matching: find.text('Pasig'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('home-shortcuts')), findsNothing);
    final pill = find.byKey(const Key('home-map-category'));
    expect(
      find.descendant(of: pill, matching: find.text('All')),
      findsOneWidget,
    );
  });

  testWidgets('the top band fills the status-bar inset, opaque', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 47);
    tester.view.viewPadding = const FakeViewPadding(top: 47);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final band = find.byKey(const Key('home-map-top'));
    expect(tester.getTopLeft(band).dy, 0);
    expect(tester.widget<ColoredBox>(band).color.a, 1);
  });

  testWidgets('the map cannot zoom out to blank space', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(tester.widget<FoxMap>(find.byType(FoxMap)).minZoom, 3);
  });

  testWidgets("the nearest pin's card shows from the start", (tester) async {
    CatalogItem? opened;
    await tester.pumpWidget(_app(onDetails: (e) => opened = e));
    await tester.pumpAndSettle();

    expect(find.text('1 OF 3'), findsOneWidget);
    await tester.tap(find.text('Details').first);
    expect(opened?.id, 'Garden Wedding Fair');
  });

  group("a Provider's pin", () {
    final pins = [
      _pin(
        'Lens & Light Studio',
        CatalogKind.services,
        14.56,
        121.02,
        category: 'photography',
        host: 'Derek Perez',
        owner: 'u-derek',
      ),
    ];

    testWidgets('says who the Provider is and what they do', (tester) async {
      await tester.pumpWidget(_app(pins: pins));
      await tester.pumpAndSettle();

      expect(find.text('Derek Perez · Photos'), findsOneWidget);
    });

    testWidgets("Details opens the Provider's profile; I'm in books", (
      tester,
    ) async {
      String? profile;
      CatalogItem? booked;
      await tester.pumpWidget(
        _app(
          pins: pins,
          onProvider: (id) => profile = id,
          onDetails: (item) => booked = item,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Details'));
      expect(profile, 'u-derek');
      expect(booked, isNull);

      await tester.tap(find.text("I'm in"));
      expect(booked?.id, 'Lens & Light Studio');
    });

    testWidgets("an event's Details still opens the event", (tester) async {
      String? profile;
      CatalogItem? opened;
      await tester.pumpWidget(
        _app(
          onProvider: (id) => profile = id,
          onDetails: (item) => opened = item,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Details').first);
      expect(opened?.id, 'Garden Wedding Fair');
      expect(profile, isNull);
    });
  });

  testWidgets('tapping a pin brings it to the middle and shows its card', (
    tester,
  ) async {
    CatalogItem? opened;
    await tester.pumpWidget(_app(onDetails: (e) => opened = e));
    await tester.pumpAndSettle();
    final map = tester.getCenter(find.byType(FoxMap));
    final pin = find.bySemanticsLabel('Lens & Light Studio');

    await tester.tap(pin);
    await tester.pumpAndSettle();

    // The pin's tail sits on its coordinate, which is now the map centre.
    expect(tester.getRect(pin).bottomCenter.dx, closeTo(map.dx, 0.5));
    expect(tester.getRect(pin).bottomCenter.dy, closeTo(map.dy, 0.5));
    expect(find.text('3 OF 3'), findsOneWidget);
    await tester.tap(find.text('Details').last);
    expect(opened?.id, 'Lens & Light Studio');
  });

  testWidgets('Play shows only for a pin with a video, and plays it', (
    tester,
  ) async {
    final played = <String>[];
    await tester.pumpWidget(_app(onPlay: played.add));
    await tester.pumpAndSettle();

    // The fair (first card) has a video; the studio (last) has none.
    await tester.tap(find.byKey(const Key('home-map-play')).first);
    expect(played, ['post-fair']);

    await tester.tap(find.bySemanticsLabel('Lens & Light Studio'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Play a video of Lens & Light Studio'),
      findsNothing,
    );
  });

  testWidgets("a category pins its Foxers' listings where they are", (
    tester,
  ) async {
    final asked = <HomeMapQuery>[];
    await tester.pumpWidget(_app(asked: asked));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-map-category')));
    await tester.pumpAndSettle();
    expect(find.text('Categories'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-category-photo_video')));
    await tester.pumpAndSettle();

    expect(asked.last.categories, ['photography', 'videography']);
    expect(
      find.descendant(
        of: find.byKey(const Key('home-map-category')),
        matching: find.text('Photo & video'),
      ),
      findsOneWidget,
    );
    expect(find.text('2 Foxers in this area'), findsOneWidget);
    expect(find.bySemanticsLabel('Reel Makers'), findsOneWidget);
    expect(find.bySemanticsLabel('Garden Wedding Fair'), findsNothing);
    final pin = _markers(tester).firstWhere((m) => m.lat == 14.56);
    expect(pin.lng, 121.02);

    // All: everything again.
    await tester.tap(find.byKey(const Key('home-map-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-category-all')));
    await tester.pumpAndSettle();
    expect(find.text('3 in this area'), findsOneWidget);
  });

  testWidgets('with the phone: its pin, near you, and how far each is', (
    tester,
  ) async {
    // Right next to the Garden Wedding Fair.
    final locator = _FakeLocator((lat: 14.581, lng: 121.071));
    final asked = <HomeMapQuery>[];
    await tester.pumpWidget(_app(locator: locator, asked: asked));
    await tester.pumpAndSettle();

    expect(locator.asked, greaterThan(0));
    expect(asked.last.at, (lat: 14.581, lng: 121.071));
    expect(find.byKey(const Key('home-map-me')), findsOneWidget);
    expect(find.bySemanticsLabel('You are here'), findsOneWidget);
    expect(find.text('3 near you'), findsOneWidget);
    expect(find.text('1 OF 3 · 150 M AWAY'), findsOneWidget);
    expect(find.byKey(const Key('home-map-location-banner')), findsNothing);
  });

  testWidgets('"near you" only when the pins are close to the phone', (
    tester,
  ) async {
    // Cebu: the Pasig pins are hundreds of kilometres away.
    final locator = _FakeLocator((lat: 10.31, lng: 123.89));
    await tester.pumpWidget(_app(locator: locator));
    await tester.pumpAndSettle();

    expect(find.text('3 in this area'), findsOneWidget);
    expect(find.text('3 near you'), findsNothing);
  });

  testWidgets('pins are drawn by the map itself, so they stay put', (
    tester,
  ) async {
    final locator = _FakeLocator((lat: 14.581, lng: 121.071));
    await tester.pumpWidget(_app(locator: locator));
    await tester.pumpAndSettle();

    final markers = _markers(tester);
    expect(markers, isNotEmpty);
    for (final m in markers) {
      expect(m.painter, isNotNull, reason: 'drawn by the native map');
      expect(m.id, isNotNull);
    }
    // Pins answer taps on the native map too; the phone's dot does not.
    expect(markers.where((m) => m.onTap == null).single.id, 'me');
    // The chosen pin is drawn last, on top, and looks chosen.
    expect(markers.last.id, contains('Garden Wedding Fair:true'));
  });

  testWidgets('high up, pins cluster; tapping one zooms in and they part', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-map-cluster')), findsNothing);

    // The camera rises: the three Pasig pins are one bubble.
    tester.widget<FoxMap>(find.byType(FoxMap)).onZoom!(8);
    await tester.pump();
    expect(_markers(tester), hasLength(1));
    final bubble = find.bySemanticsLabel('3 places here. Tap to zoom in.');
    expect(bubble, findsOneWidget);
    expect(find.bySemanticsLabel('Rooftop Hall'), findsNothing);

    await tester.tap(bubble);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-map-cluster')), findsNothing);
    expect(find.bySemanticsLabel('Rooftop Hall'), findsOneWidget);
    expect(find.bySemanticsLabel('Lens & Light Studio'), findsOneWidget);
  });

  testWidgets('moving the map offers to search there, and does', (
    tester,
  ) async {
    final asked = <HomeMapQuery>[];
    await tester.pumpWidget(_app(asked: asked));
    await tester.pumpAndSettle();
    final idle = tester.widget<FoxMap>(find.byType(FoxMap)).onIdle!;
    final search = find.byKey(const Key('home-map-search-area'));

    // Where the app framed the pins.
    idle((lat: 14.57, lng: 121.05));
    await tester.pump();
    expect(search, findsNothing);

    // A small nudge is not a new area.
    idle((lat: 14.575, lng: 121.05));
    await tester.pump();
    expect(search, findsNothing);

    // Baguio.
    idle((lat: 16.41, lng: 120.59));
    await tester.pump();
    expect(find.text('Search this area'), findsOneWidget);

    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(asked.last.at, (lat: 16.41, lng: 120.59));
    expect(search, findsNothing);
  });

  testWidgets('pins at one spot are one pin with a count; taps step through', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final pins = [
      _pin('Hall A', CatalogKind.venues, 14.58, 121.07),
      _pin('Hall B', CatalogKind.venues, 14.58, 121.07),
      _pin('Studio', CatalogKind.services, 14.56, 121.02),
    ];
    await tester.pumpWidget(_app(pins: pins));
    await tester.pumpAndSettle();

    expect(_markers(tester), hasLength(2));
    expect(find.byKey(const Key('home-map-count')), findsOneWidget);
    final group = find.bySemanticsLabel('Hall A and 1 more here');
    expect(group, findsOneWidget);

    // Hall A is selected first (nearest); a tap moves to Hall B, the next
    // tap back to Hall A.
    await tester.tap(group);
    await tester.pumpAndSettle();
    final hallB = find.bySemanticsLabel('Hall B and 1 more here');
    expect(hallB, findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == 'Hall B and 1 more here' &&
            (w.properties.selected ?? false),
      ),
      findsOneWidget,
    );
    await tester.tap(hallB);
    await tester.pumpAndSettle();
    expect(group, findsOneWidget);
  });

  testWidgets('location off: a banner to turn it on in Settings', (
    tester,
  ) async {
    final opened = <LocateOutcome>[];
    final locator = _FakeLocator(null, outcome: LocateOutcome.serviceOff);
    await tester.pumpWidget(_app(locator: locator, opened: opened));
    await tester.pumpAndSettle();

    expect(
      find.text('Turn on location to see Foxers near you'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('home-map-me')), findsNothing);
    // The pins around the area still show.
    expect(find.bySemanticsLabel('Rooftop Hall'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    expect(opened, [LocateOutcome.serviceOff]);

    await tester.tap(find.byTooltip('Not now'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-map-location-banner')), findsNothing);
  });

  testWidgets('a failed lookup (not a refusal) shows no banner', (
    tester,
  ) async {
    final locator = _FakeLocator(null, outcome: LocateOutcome.failed);
    await tester.pumpWidget(_app(locator: locator));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-map-location-banner')), findsNothing);
    expect(find.text("We couldn't find your location."), findsNothing);
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('long names fit the card on an iPhone 13 (text x$scale)', (
      tester,
    ) async {
      // A 2-pixel overflow showed on the phone with these names (mobile#748).
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final pins = [
        _pin(
          'Local test: Panagbenga Street Party',
          CatalogKind.events,
          16.413,
          120.597,
          category: 'social',
          reel: 'p',
        ),
        _pin(
          'Local test: Pine City Lens and Light Photography Studio',
          CatalogKind.services,
          16.411,
          120.595,
          category: 'photography',
        ),
      ];
      final locator = _FakeLocator((lat: 16.4123, lng: 120.596));
      await tester.pumpWidget(_app(pins: pins, locator: locator));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();

      // An overflow would have failed the test by now.
      expect(find.textContaining('2 OF 2'), findsOneWidget);
    });
  }

  testWidgets('pins drawn by the native map get their photos', (
    tester,
  ) async {
    // The photo loader runs only where the map draws pins itself.
    FoxMap.nativeOverride = true;
    final photo = (await tester.runAsync(() => _solidImage(Colors.red)))!;
    addTearDown(photo.dispose);
    final asked = <String>[];
    final pins = [
      const HomeMapPin(
        item: CatalogItem(
          id: 'hall',
          kind: CatalogKind.venues,
          title: 'Hall',
          imageUrl: 'https://img.test/hall.jpg',
          lat: 14.58,
          lng: 121.07,
        ),
      ),
      _pin('No photo', CatalogKind.services, 14.56, 121.02),
    ];
    await tester.pumpWidget(
      _app(
        pins: pins,
        photos: (url) async {
          asked.add(url);
          return photo.clone();
        },
      ),
    );
    // Not pumpAndSettle: the card's photo placeholder shimmers until a
    // network that tests do not have answers.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(asked, ['https://img.test/hall.jpg']);
    final hall = _markers(tester).firstWhere((m) => m.id!.contains('hall'));
    // A new id makes the native map draw the pin again, now with its photo.
    expect(hall.id, endsWith(':true'));
    expect((hall.painter! as HomeMapPinPainter).photo, isNotNull);
    final other = _markers(tester).firstWhere((m) => m.id!.contains('No'));
    expect((other.painter! as HomeMapPinPainter).photo, isNull);
  });

  testWidgets("the native map's drawing of a pin shows its photo", (
    tester,
  ) async {
    await tester.runAsync(() async {
      final photo = await _solidImage(Colors.red);
      const colors = HomeMapPinColors(
        ring: Colors.white,
        selectedRing: Colors.orange,
        ink: Colors.black,
        onMedia: Colors.white,
        primary: Colors.orange,
        placeholder: Colors.grey,
        muted: Colors.grey,
      );
      final marker = FoxMapMarker.sticky(
        lat: 0,
        lng: 0,
        id: 'p',
        width: homeMapPinSize.width,
        height: homeMapPinSize.height,
        anchor: Alignment.bottomCenter,
        painter: HomeMapPinPainter(
          colors: colors,
          kindIcon: Icons.person_rounded,
          selected: false,
          hasReel: false,
          count: 1,
          photo: photo,
        ),
        child: const SizedBox(),
      );
      // The same steps the native map takes: paint, then a PNG at 3x.
      final png = await renderFoxMapMarker(marker, 3);
      final codec = await instantiateImageCodec(png);
      final image = (await codec.getNextFrame()).image;
      final data = (await image.toByteData())!;
      // The middle of the photo circle (48 across, its bottom 7 above the tip).
      const x = 36 * 3;
      const y = (80 - 7 - 24) * 3;
      final at = (y * image.width + x) * 4;
      expect(
        [data.getUint8(at), data.getUint8(at + 1), data.getUint8(at + 2)],
        [244, 67, 54],
      );
      image.dispose();
      codec.dispose();
      photo.dispose();
    });
  });

  testWidgets('a failed load says so', (tester) async {
    await tester.pumpWidget(_app(fails: true));
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
  });

  test('the first view frames the phone and its nearest pins', () {
    final pins = [
      for (var i = 0; i < 10; i++)
        _pin('p$i', CatalogKind.services, 14.5 + i / 100, 121),
    ];
    const me = (lat: 14.49, lng: 121.0);
    final framed = homeMapFrame(pins, me: me);
    expect(framed.first, me);
    expect(framed, hasLength(homeMapFramed + 1));
    expect(framed.last, pins[homeMapFramed - 1].at);
    expect(homeMapFrame(pins), hasLength(homeMapFramed));
    expect(homeMapFrame(const [], me: me), [me]);
  });

  test('distances read as metres under a kilometre, then km', () {
    final l10n = AppLocalizationsEn();
    expect(homeMapDistance(l10n, 0.01), '50 m');
    expect(homeMapDistance(l10n, 0.349), '350 m');
    expect(homeMapDistance(l10n, 1.234, locale: 'en'), '1.2 km');
    expect(homeMapDistance(l10n, 12.6, locale: 'en'), '13 km');
    // Manila to Baguio, roughly.
    expect(
      homeMapKm((lat: 14.5995, lng: 120.9842), (lat: 16.4023, lng: 120.596)),
      closeTo(204, 3),
    );
  });

  test('pins cluster by how close they look at the zoom', () {
    final pins = [
      _pin('a', CatalogKind.venues, 14.58, 121.07),
      _pin('b', CatalogKind.services, 14.57, 121.06),
      _pin('c', CatalogKind.events, 14.4, 121),
      _pin('d', CatalogKind.events, 14.58, 121.07),
    ];
    // High up: all crowd together.
    expect(homeMapClusters(pins, 6), [
      [0, 1, 2, 3],
    ]);
    // Closer: the far one parts.
    expect(homeMapClusters(pins, 11), [
      [0, 1, 3],
      [2],
    ]);
    // Close: each on its own, but one spot stays one.
    expect(homeMapClusters(pins, 14), [
      [0, 3],
      [1],
      [2],
    ]);
    expect(homeMapClusters(pins, 18), homeMapGroups(pins));
    expect(homeMapSameSpot(pins, [0, 3]), isTrue);
    expect(homeMapSameSpot(pins, [0, 1]), isFalse);
    final centre = homeMapCentre(pins, [0, 1]);
    expect(centre.lat, closeTo(14.575, 1e-9));
    expect(centre.lng, closeTo(121.065, 1e-9));
  });

  test('the drawings paint without a photo, with badges and clusters', () {
    const colors = HomeMapPinColors(
      ring: Colors.white,
      selectedRing: Colors.orange,
      ink: Colors.black,
      onMedia: Colors.white,
      primary: Colors.orange,
      placeholder: Colors.grey,
      muted: Colors.grey,
    );
    for (final painter in <CustomPainter>[
      const HomeMapPinPainter(
        colors: colors,
        kindIcon: Icons.person_rounded,
        selected: true,
        hasReel: true,
        count: 3,
      ),
      const HomeMapClusterPainter(colors: colors, count: 12, selected: false),
    ]) {
      final recorder = PictureRecorder();
      painter.paint(Canvas(recorder), homeMapPinSize);
      recorder.endRecording().dispose();
    }
  });

  test('pins group by spot, in the order they came', () {
    final pins = [
      _pin('a', CatalogKind.venues, 14.58, 121.07),
      _pin('b', CatalogKind.services, 14.56, 121.02),
      _pin('c', CatalogKind.events, 14.580001, 121.070001),
    ];
    expect(homeMapGroups(pins), [
      [0, 2],
      [1],
    ]);
  });

  test("the API's pins read into catalog items", () {
    final event = HomeMapPin.fromJson({
      'kind': 'event',
      'id': 'e1',
      'name': 'Fair',
      'category': 'wedding',
      'city': 'Baguio',
      'lat': 16.41,
      'lng': 120.59,
      'price': 56160,
      'billingRate': null,
      'imageUrl': 'https://x/y.jpg',
      'ownerId': 'u-ana',
      'ownerName': 'Ana',
      'reelPostId': 'p1',
    })!;
    expect(event.ownerId, 'u-ana');
    expect(event.item.kind, CatalogKind.events);
    expect(event.item.price, 56160);
    expect(event.item.host, 'Ana');
    expect(event.reelPostId, 'p1');
    expect(
      HomeMapPin.fromJson({'kind': 'asset', 'id': 'a', 'lat': 1, 'lng': 2})!
          .item
          .kind,
      CatalogKind.gear,
    );
    expect(
      HomeMapPin.fromJson({'kind': 'venue', 'id': 'v', 'lat': 1, 'lng': 2})!
          .reelPostId,
      isNull,
    );
    expect(HomeMapPin.fromJson({'kind': 'service', 'id': 's'}), isNull);
  });
}
