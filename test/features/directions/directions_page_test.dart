import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/directions/data/directions_repository.dart';
import 'package:flutter_template/features/directions/domain/directions.dart';
import 'package:flutter_template/features/directions/presentation/pages/directions_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/l10n/generated/app_localizations_en.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const _venue = LatLng(10.3157, 123.8854);
const _start = LatLng(10.3300, 123.9000);

class _Locator implements DeviceLocator {
  _Locator(this.result);

  final LocateResult result;

  @override
  Future<LocateResult> locate({bool prompt = true}) async => result;

  @override
  Future<DevicePlace> placeAt(double lat, double lng) async =>
      const DevicePlace();
}

class _NoRoutes implements DirectionsRepository {
  @override
  Future<TravelRoute?> route(LatLng from, LatLng to, TravelMode mode) async =>
      null;
}

Ticket _ticket() => Ticket(
      id: 't1',
      eventName: 'Rooftop Night',
      startAt: DateTime(2026, 12, 20, 19),
      endAt: DateTime(2026, 12, 20, 23),
      status: 'confirmed',
      lat: _venue.latitude,
      lng: _venue.longitude,
    );

Future<void> _pump(
  WidgetTester tester, {
  LocateResult located = const LocateResult(
    LocateOutcome.ok,
    lat: 10.33,
    lng: 123.9,
  ),
  DirectionsRepository repo = const FakeDirectionsRepository(),
  Stream<LatLng>? follow,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.7;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deviceLocatorProvider.overrideWithValue(_Locator(located)),
        directionsRepositoryProvider.overrideWithValue(repo),
        followPositionProvider
            .overrideWithValue(() => follow ?? const Stream.empty()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DirectionsPage(ticket: _ticket()),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsEn();

  group('the Mapbox response', () {
    test('reads the distance, time and line of the first route', () {
      final route = parseMapboxRoute({
        'routes': [
          {
            'distance': 2400.5,
            'duration': 610.2,
            'geometry': {
              'coordinates': [
                [123.9, 10.33],
                [123.8854, 10.3157],
              ],
            },
          },
        ],
      })!;

      expect(route.distanceMeters, 2400.5);
      expect(route.duration, const Duration(seconds: 610));
      expect(route.points, [_start, _venue]);
    });

    test('reads each manoeuvre of the route', () {
      final route = parseMapboxRoute({
        'routes': [
          {
            'distance': 900,
            'duration': 120,
            'geometry': {
              'coordinates': [
                [123.9, 10.33],
                [123.8854, 10.3157],
              ],
            },
            'legs': [
              {
                'steps': [
                  {
                    'distance': 600,
                    'name': 'Osmeña Blvd',
                    'maneuver': {
                      'type': 'depart',
                      'instruction': 'Head south on Osmeña Blvd',
                      'location': [123.9, 10.33],
                    },
                  },
                  {
                    'distance': 300,
                    'name': 'Colon St',
                    'maneuver': {
                      'type': 'turn',
                      'modifier': 'right',
                      'instruction': 'Turn right onto Colon St',
                      'location': [123.89, 10.32],
                    },
                  },
                  // No location: skipped.
                  {'distance': 5, 'maneuver': <String, Object>{}},
                  {
                    'distance': 0,
                    'name': '',
                    'maneuver': {
                      'type': 'arrive',
                      'instruction': 'You have arrived',
                      'location': [123.8854, 10.3157],
                    },
                  },
                ],
              },
            ],
          },
        ],
      })!;

      expect(route.steps, hasLength(3));
      final turn = route.steps[1];
      expect(turn.instruction, 'Turn right onto Colon St');
      expect(turn.street, 'Colon St');
      expect(turn.location, const LatLng(10.32, 123.89));
      expect(turn.distanceMeters, 300);
      expect(turnIcon(turn), Icons.turn_right);
      expect(route.steps.last.isArrival, isTrue);
      expect(turnIcon(route.steps.last), Icons.flag_rounded);
    });

    test('no route is null', () {
      expect(parseMapboxRoute({'routes': <Object>[]}), isNull);
      expect(parseMapboxRoute(null), isNull);
    });
  });

  test('the fake route takes longer on foot', () async {
    const repo = FakeDirectionsRepository();
    final drive = await repo.route(_start, _venue, TravelMode.drive);
    final walk = await repo.route(_start, _venue, TravelMode.walk);

    expect(walk!.duration, greaterThan(drive!.duration));
    expect(drive.distanceMeters, walk.distanceMeters);
  });

  group('progress along the steps', () {
    const a = LatLng(10.3300, 123.9000);
    const b = LatLng(10.3250, 123.9000);
    const c = LatLng(10.3200, 123.9000);
    const d = LatLng(10.3157, 123.8854);
    const steps = [
      RouteStep(location: a, distanceMeters: 556, type: 'depart'),
      RouteStep(location: b, distanceMeters: 556, type: 'turn'),
      RouteStep(location: c, distanceMeters: 1660, type: 'turn'),
      RouteStep(location: d, distanceMeters: 0, type: 'arrive'),
    ];

    test('stays on the next turn until it is reached', () {
      final p = navProgress(steps, 1, const LatLng(10.3280, 123.9000));

      expect(p.next, 1);
      expect(p.toNextMeters, closeTo(334, 5));
      // To b, then b to c, then c to the venue.
      expect(p.remainingMeters, closeTo(334 + 556 + 1660, 5));
    });

    test('moves on once within reach of the turn', () {
      final p = navProgress(steps, 1, const LatLng(10.3251, 123.9000));

      expect(p.next, 2);
    });

    test('catches up past a turn it missed', () {
      final p = navProgress(steps, 1, const LatLng(10.3201, 123.9000));

      expect(p.next, 3);
    });

    test('never moves past the arrival', () {
      final p = navProgress(steps, 3, d);

      expect(p.next, 3);
      expect(p.remainingMeters, closeTo(0, 1));
    });
  });

  test('a step without words says where to go', () {
    const venue = RouteStep(location: _venue, distanceMeters: 0);
    expect(stepText(l10n, venue, 'Rooftop Night'), 'Head to Rooftop Night');
    expect(
      stepText(
        l10n,
        const RouteStep(location: _venue, distanceMeters: 0, type: 'arrive'),
        'Rooftop Night',
      ),
      'Arrive at Rooftop Night',
    );
  });

  test('times and distances read the way people say them', () {
    expect(formatTravelTime(l10n, const Duration(seconds: 20)), '1 min');
    expect(formatTravelTime(l10n, const Duration(minutes: 12)), '12 min');
    expect(formatTravelTime(l10n, const Duration(minutes: 65)), '1 h 5 min');
    expect(formatTravelDistance(l10n, 846), '850 m');
    expect(formatTravelDistance(l10n, 2430), '2.4 km');
  });

  group('the route preview', () {
    testWidgets('shows Drive and Walk times, the arrival and Start', (
      tester,
    ) async {
      await _pump(tester);

      expect(find.text('Your location'), findsOneWidget);
      expect(find.text('Rooftop Night'), findsWidgets);
      expect(find.textContaining('Drive · '), findsOneWidget);
      expect(find.textContaining('Walk · '), findsOneWidget);
      expect(find.textContaining('Arrive '), findsOneWidget);
      expect(find.textContaining('Starts 7:00'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.byTooltip('Re-center'), findsOneWidget);
      // Mapbox has no transit.
      expect(find.textContaining('Commute'), findsNothing);
    });

    testWidgets('choosing Walk shows the walking time', (tester) async {
      await _pump(tester);
      final drive = await const FakeDirectionsRepository()
          .route(const LatLng(10.33, 123.9), _venue, TravelMode.drive);
      final walk = await const FakeDirectionsRepository()
          .route(const LatLng(10.33, 123.9), _venue, TravelMode.walk);
      final driveLine = '${formatTravelTime(l10n, drive!.duration)} · '
          '${formatTravelDistance(l10n, drive.distanceMeters)}';
      final walkLine = '${formatTravelTime(l10n, walk!.duration)} · '
          '${formatTravelDistance(l10n, walk.distanceMeters)}';
      expect(find.text(driveLine), findsOneWidget);

      await tester.tap(find.textContaining('Walk · '));
      await tester.pump();

      expect(find.text(walkLine), findsOneWidget);
    });

    testWidgets('without location it explains and offers the maps app', (
      tester,
    ) async {
      await _pump(
        tester,
        located: const LocateResult(LocateOutcome.denied),
      );

      expect(
        find.text('Turn on location to see the route from where you are.'),
        findsOneWidget,
      );
      expect(find.text('Open in maps app'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Start'), findsNothing);
    });

    testWidgets('with no route it says so', (tester) async {
      await _pump(tester, repo: _NoRoutes());

      expect(find.text('No route was found from here.'), findsOneWidget);
      expect(find.text('Start'), findsNothing);
    });

    testWidgets("Start follows the person and shows You're here on arrival", (
      tester,
    ) async {
      final moves = StreamController<LatLng>();
      addTearDown(moves.close);
      await _pump(tester, follow: moves.stream);

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('End'), findsOneWidget);
      // Turn-by-turn: the fake route's only manoeuvre is arriving.
      expect(find.text('Arrive at Rooftop Night'), findsOneWidget);
      expect(find.byTooltip('Route overview'), findsOneWidget);
      expect(find.byIcon(Icons.flag_rounded), findsOneWidget);

      moves.add(const LatLng(10.32, 123.89));
      await tester.pump();
      expect(find.text("You're here"), findsNothing);

      // About 20 m from the venue.
      moves.add(const LatLng(10.3158, 123.8855));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text("You're here"), findsOneWidget);
      expect(
        find.text("You've arrived at Rooftop Night."),
        findsOneWidget,
      );
      expect(find.text('Open pass'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text("You're here"), findsNothing);
      expect(find.text('Start'), findsOneWidget);
    });

    testWidgets('End leaves turn-by-turn for the preview', (tester) async {
      final moves = StreamController<LatLng>();
      addTearDown(moves.close);
      await _pump(tester, follow: moves.stream);

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('Arrive at Rooftop Night'), findsOneWidget);

      await tester.tap(find.byTooltip('Route overview'));
      await tester.pump();
      // Still navigating while looking at the whole route.
      expect(find.text('End'), findsOneWidget);

      await tester.tap(find.text('End'));
      await tester.pump();
      expect(find.text('Arrive at Rooftop Night'), findsNothing);
      expect(find.text('Start'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
