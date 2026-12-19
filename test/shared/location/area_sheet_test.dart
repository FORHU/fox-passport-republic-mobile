import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/l10n/generated/app_localizations_en.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/area_pin_page.dart';
import 'package:flutter_template/shared/location/area_sheet.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements StorageService {}

class _MockPlaces extends Mock implements PlacesRepository {}

class _Geocoder implements PlaceGeocoder {
  @override
  Future<({double lat, double lng})?> find(String query) async =>
      query.contains('Capitol') ? (lat: 14.57, lng: 121.06) : null;
}

class _Locator implements DeviceLocator {
  @override
  Future<LocateResult> locate({bool prompt = true}) async =>
      const LocateResult(LocateOutcome.ok, lat: 14.6, lng: 121.1);

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async =>
      const DevicePlace(city: 'Pasig', province: 'Metro Manila');
}

_MockStorage _storage([Map<String, String> saved = const {}]) {
  final storage = _MockStorage();
  when(() => storage.getString(any())).thenAnswer((i) {
    return saved[i.positionalArguments.first as String];
  });
  when(() => storage.setString(any(), any())).thenAnswer((_) async {});
  return storage;
}

Widget _sheetApp(
  StorageService storage, {
  List<MyPlace>? places,
}) {
  return ProviderScope(
    overrides: [
      storageServiceProvider.overrideWithValue(storage),
      profileCityProvider.overrideWith((ref) async => 'Baguio'),
      placeGeocoderProvider.overrideWithValue(_Geocoder()),
      deviceLocatorProvider.overrideWithValue(_Locator()),
      if (places != null)
        myPlacesProvider.overrideWith((ref) async => places)
      else
        myPlacesProvider.overrideWith((ref) => throw StateError('signed out')),
    ],
    child: MaterialApp(
      theme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showAreaSheet(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void _tall(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 1800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the sheet lays out with the app theme without exceptions', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_sheetApp(_storage()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Where are you?'), findsOneWidget);
    expect(find.byKey(const Key('fox-sheet-close')), findsOneWidget);
    expect(find.text('Search a place, mall or barangay'), findsOneWidget);
    expect(find.text('Set it on the map'), findsOneWidget);
    // Signed out: no saved places to offer.
    expect(find.byKey(const Key('area-add-place')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved places are cards, with Add place last', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _sheetApp(
        _storage(),
        places: const [MyPlace(id: 'p1', name: 'Home', city: 'Pasig')],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('area-place-p1')), findsOneWidget);
    expect(find.byKey(const Key('area-add-place')), findsOneWidget);
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
  });

  testWidgets('a searched place sets its city as the area', (tester) async {
    _tall(tester);
    final storage = _storage();
    await tester.pumpWidget(_sheetApp(storage));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('area-search')),
      'Capitol Commons',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    verify(() => storage.setString(any(), 'Pasig')).called(greaterThan(0));
    expect(find.text('Where are you?'), findsNothing, reason: 'it closed');
  });

  testWidgets('a recent area says when it was used', (tester) async {
    _tall(tester);
    final week = DateTime.now().subtract(const Duration(days: 8));
    await tester.pumpWidget(
      _sheetApp(
        _storage({
          'area_recent_v1': '["Marikina"]',
          'area_recent_at_v1': '{"Marikina":"${week.toIso8601String()}"}',
        }),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Marikina'), findsOneWidget);
    expect(find.text('Last week'), findsOneWidget);
  });

  test('used labels read like the design', () {
    final l10n = AppLocalizationsEn();
    final now = DateTime(2026, 12, 18, 10);
    String at(int days) =>
        areaUsedLabel(l10n, now.subtract(Duration(days: days)), now);
    expect(at(0), 'Today');
    expect(at(1), 'Yesterday');
    expect(at(3), '3 days ago');
    expect(at(8), 'Last week');
    expect(at(15), '2 weeks ago');
    expect(at(90), '3 months ago');
  });

  testWidgets('set on the map can save the spot as Home', (tester) async {
    _tall(tester);
    final places = _MockPlaces();
    registerFallbackValue(
      const NewPlace(
        name: '',
        addressLine: '',
        city: '',
        state: '',
        lat: 0,
        lng: 0,
      ),
    );
    when(() => places.create(any())).thenAnswer(
      (_) async => const MyPlace(id: 'n1', name: 'Home', city: 'Pasig'),
    );
    String? popped;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(_storage()),
          deviceLocatorProvider.overrideWithValue(_Locator()),
          placeGeocoderProvider.overrideWithValue(_Geocoder()),
          placesRepositoryProvider.overrideWithValue(places),
          myPlacesProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  popped = await Navigator.of(context).push<String>(
                    MaterialPageRoute(builder: (_) => const AreaPinPage()),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Pasig, Metro Manila'), findsOneWidget);
    expect(find.text('SAVE AS (OPTIONAL)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('area-save-home')));
    await tester.pump();
    await tester.tap(find.text('Confirm this spot'));
    await tester.pumpAndSettle();

    final saved =
        verify(() => places.create(captureAny())).captured.single as NewPlace;
    expect(saved.name, 'Home');
    expect(saved.city, 'Pasig');
    expect(saved.state, 'Metro Manila');
    expect(popped, 'Pasig');
  });
}
