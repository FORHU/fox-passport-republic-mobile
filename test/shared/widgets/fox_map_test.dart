import 'package:flutter/material.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(FoxMap map) => MaterialApp(home: Scaffold(body: map));

void main() {
  // A native map cannot be built in a widget test: use the flat stand-in.
  setUp(() => FoxMap.nativeOverride = false);
  tearDown(() => FoxMap.nativeOverride = null);

  const marker = Key('marker');
  const here = FoxMapMarker(
    lat: 10,
    lng: 120,
    width: 20,
    height: 30,
    anchor: Alignment.bottomCenter,
    child: SizedBox(key: marker),
  );

  testWidgets('a marker sits with its anchor on the coordinate', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const FoxMap(centerLat: 10, centerLng: 120, markers: [here]),
      ),
    );

    final centre = tester.getCenter(find.byType(FoxMap));
    expect(tester.getRect(find.byKey(marker)).bottomCenter, centre);
  });

  testWidgets('the controller moves and fits the camera', (tester) async {
    final controller = FoxMapController();
    await tester.pumpWidget(
      _app(
        FoxMap(
          centerLat: 0,
          centerLng: 0,
          zoom: 8,
          markers: const [here],
          controller: controller,
        ),
      ),
    );
    final centre = tester.getCenter(find.byType(FoxMap));
    expect(tester.getRect(find.byKey(marker)).bottomCenter, isNot(centre));

    await controller.moveTo(10, 120);
    await tester.pump();
    expect(tester.getRect(find.byKey(marker)).bottomCenter, centre);

    await controller.fit(
      [(lat: 10, lng: 120), (lat: 10.1, lng: 120.1)],
      padding: const EdgeInsets.all(40),
    );
    await tester.pump();
    final at = tester.getRect(find.byKey(marker)).bottomCenter;
    // Fitted: the marker is a corner of the box, so off-centre and on screen.
    expect(at, isNot(centre));
    expect(tester.getRect(find.byType(FoxMap)).contains(at), isTrue);
  });

  testWidgets('a tap reports the coordinate under the finger', (tester) async {
    FoxMapPoint? tapped;
    await tester.pumpWidget(
      _app(
        FoxMap(
          centerLat: 10,
          centerLng: 120,
          onTapAt: (p) => tapped = p,
        ),
      ),
    );

    await tester.tapAt(tester.getCenter(find.byType(FoxMap)));

    expect(tapped?.lat, closeTo(10, 1e-6));
    expect(tapped?.lng, closeTo(120, 1e-6));
  });

  test('a painted marker keeps its painter and draws it as its child', () {
    const painter = _Dot();
    final marker = FoxMapMarker.painted(
      lat: 14.6,
      lng: 121,
      width: 28,
      height: 36,
      anchor: Alignment.bottomCenter,
      painter: painter,
    );
    expect(marker.painter, same(painter));
    expect((marker.child as CustomPaint).painter, same(painter));
    expect(
      const FoxMapMarker(lat: 0, lng: 0, child: SizedBox()).painter,
      isNull,
    );
  });
}

class _Dot extends CustomPainter {
  const _Dot();

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_Dot oldDelegate) => false;
}
