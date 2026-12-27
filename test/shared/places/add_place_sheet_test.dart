import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/address_locator.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/places/add_place_sheet.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _FakeGeocoder implements PlaceGeocoder {
  _FakeGeocoder(this.answer);

  final ({double lat, double lng})? answer;
  final asked = <String>[];

  @override
  Future<({double lat, double lng})?> find(String query) async {
    asked.add(query);
    return answer;
  }
}

/// Answers "where am I" with a fixed result.
class _Here implements AddressLocator {
  _Here(this.result);

  final AddressLookup result;

  @override
  Future<AddressLookup> current() async => result;
}

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.get(ApiEndpoints.locationStates('PH'))).thenAnswer(
      (_) async => {
        'data': [
          {'code': '0421', 'name': 'Cavite'},
          {'code': '0434', 'name': 'Laguna'},
          // The API's name for the capital region (mobile#796).
          {'code': 'NCR', 'name': 'Metro Manila'},
        ],
      },
    );
    when(
      () => api.get(
        ApiEndpoints.locationCities('PH'),
        query: {'state': '0421'},
      ),
    ).thenAnswer(
      (_) async => {
        'data': ['City of Tagaytay', 'Silang'],
      },
    );
    when(() => api.post(ApiEndpoints.places, any())).thenAnswer(
      (_) async => {
        'data': {'id': 'p9', 'name': 'Garden', 'city': 'City of Tagaytay'},
      },
    );
  });

  Future<List<MyPlace?>> open(
    WidgetTester tester,
    PlaceGeocoder geo, {
    AddressLookup here = const AddressLookup(LocateOutcome.failed),
  }) async {
    // A tall phone, so a menu opens with its whole list on screen.
    tester.view
      ..physicalSize = const Size(390, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final results = <MyPlace?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          placeGeocoderProvider.overrideWithValue(geo),
          addressLocatorProvider.overrideWithValue(_Here(here)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  results.add(await showAddPlaceSheet(context)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  Future<void> pick(WidgetTester tester, String label, String option) async {
    final menu = find.widgetWithText(DropdownMenu<String>, label);
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const ValueKey('place-name')),
      'Garden',
    );
    await tester.enterText(
      find.byKey(const ValueKey('place-address')),
      '12 Ridge Road',
    );
    await pick(tester, 'Province', 'Cavite');
    await pick(tester, 'City/Municipality', 'City of Tagaytay');
  }

  testWidgets('saves a Place with the names the API checks and a pin', (
    tester,
  ) async {
    final geo = _FakeGeocoder((lat: 14.1, lng: 120.9));
    final results = await open(tester, geo);
    await fill(tester);

    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    final sent = verify(
      () => api.post(ApiEndpoints.places, captureAny()),
    ).captured.single as Map<String, dynamic>;
    expect(sent, {
      'name': 'Garden',
      'addressLine': '12 Ridge Road',
      'city': 'City of Tagaytay',
      'state': 'Cavite',
      'country': 'Philippines',
      'lat': 14.1,
      'lng': 120.9,
    });
    expect(
      geo.asked.first,
      '12 Ridge Road, City of Tagaytay, Cavite, Philippines',
    );
    expect(results.single?.id, 'p9');
  });

  testWidgets(
      'the phone fills the address, its province and city, and the '
      'pin', (tester) async {
    final geo = _FakeGeocoder((lat: 1, lng: 1));
    await open(
      tester,
      geo,
      here: const AddressLookup(
        LocateOutcome.ok,
        DeviceAddress(
          street: '12 Ridge Road',
          barangay: 'Kaybagal South',
          // The phone's own spelling, not the list's.
          city: 'Tagaytay City',
          province: 'Cavite',
          postalCode: '4120',
        ),
        14.1,
        120.9,
      ),
    );
    await tester.enterText(find.byKey(const ValueKey('place-name')), 'Garden');

    await tester.tap(find.byKey(const ValueKey('place-use-location')));
    await tester.pumpAndSettle();

    String box(String key) =>
        tester.widget<TextField>(find.byKey(ValueKey(key))).controller!.text;
    expect(box('place-address'), '12 Ridge Road');
    expect(box('place-barangay'), 'Kaybagal South');
    expect(box('place-zip'), '4120');
    expect(find.text('Pinned where you are'), findsOneWidget);
    expect(
      find.text('Filled from where you are. Check it before you save.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    final sent = verify(
      () => api.post(ApiEndpoints.places, captureAny()),
    ).captured.single as Map<String, dynamic>;
    expect(sent['addressLine'], '12 Ridge Road, Kaybagal South, 4120');
    expect(sent['city'], 'City of Tagaytay');
    expect(sent['state'], 'Cavite');
    expect(sent['lat'], 14.1);
    expect(sent['lng'], 120.9);
    expect(geo.asked, isEmpty, reason: 'the phone gave the pin');
  });

  testWidgets('a Makati reading picks Metro Manila as the province', (
    tester,
  ) async {
    await open(
      tester,
      _FakeGeocoder((lat: 1, lng: 1)),
      here: const AddressLookup(
        LocateOutcome.ok,
        DeviceAddress(
          street: '6750 Ayala Avenue',
          city: 'Makati City',
          province: 'Metro Manila',
        ),
        14.55,
        121.02,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('place-use-location')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.widgetWithText(DropdownMenu<String>, 'Province'),
        matching: find.text('Metro Manila'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('without permission it says so and keeps what was typed', (
    tester,
  ) async {
    await open(
      tester,
      _FakeGeocoder(null),
      here: const AddressLookup(LocateOutcome.denied),
    );
    await tester.enterText(
      find.byKey(const ValueKey('place-address')),
      '5 Legarda Road',
    );

    await tester.tap(find.byKey(const ValueKey('place-use-location')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location is off for this app. Turn it on in Settings to use it.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('place-address')))
          .controller!
          .text,
      '5 Legarda Road',
    );
  });

  testWidgets('says the name is public, and shows why the API refused one', (
    tester,
  ) async {
    const refusal = "Leave the street address out of the place's name.";
    when(() => api.post(ApiEndpoints.places, any()))
        .thenThrow(const ServerException(refusal, statusCode: 400));
    await open(tester, _FakeGeocoder((lat: 14.1, lng: 120.9)));
    expect(find.textContaining('Everyone can see the name'), findsOneWidget);
    await fill(tester);
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();
    expect(find.text(refusal), findsOneWidget);
  });

  testWidgets('asks for every field before saving', (tester) async {
    await open(tester, _FakeGeocoder((lat: 1, lng: 1)));

    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    expect(
      find.text('Fill in the name, street, province and city.'),
      findsOneWidget,
    );
    verifyNever(() => api.post(any(), any()));
  });

  testWidgets('cities that fail to load can be tried again', (tester) async {
    var calls = 0;
    when(
      () => api.get(
        ApiEndpoints.locationCities('PH'),
        query: {'state': '0421'},
      ),
    ).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw Exception('offline');
      return {
        'data': ['City of Tagaytay', 'Silang'],
      };
    });
    await open(tester, _FakeGeocoder((lat: 1, lng: 1)));

    await pick(tester, 'Province', 'Cavite');
    expect(find.text("We couldn't load the cities."), findsOneWidget);
    expect(
      find.widgetWithText(DropdownMenu<String>, 'City/Municipality'),
      findsNothing,
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load the cities."), findsNothing);
    await pick(tester, 'City/Municipality', 'Silang');
    expect(calls, 2);
  });

  testWidgets('an address that is not on the map is not saved', (
    tester,
  ) async {
    final geo = _FakeGeocoder(null);
    await open(tester, geo);
    await fill(tester);

    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    expect(geo.asked, hasLength(2), reason: 'the address, then the city');
    expect(
      find.textContaining("We couldn't find this address on the map"),
      findsOneWidget,
    );
    verifyNever(() => api.post(any(), any()));
  });
}
