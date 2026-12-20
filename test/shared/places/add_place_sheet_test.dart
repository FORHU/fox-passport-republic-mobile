import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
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

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.get(ApiEndpoints.locationStates('PH'))).thenAnswer(
      (_) async => {
        'data': [
          {'code': '0421', 'name': 'Cavite'},
          {'code': '0434', 'name': 'Laguna'},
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

  Future<List<MyPlace?>> open(WidgetTester tester, PlaceGeocoder geo) async {
    final results = <MyPlace?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          placeGeocoderProvider.overrideWithValue(geo),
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
    await pick(tester, 'City or town', 'City of Tagaytay');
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
      find.text('Fill in the name, street address, province and city.'),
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
      find.widgetWithText(DropdownMenu<String>, 'City or town'),
      findsNothing,
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load the cities."), findsNothing);
    await pick(tester, 'City or town', 'Silang');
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
