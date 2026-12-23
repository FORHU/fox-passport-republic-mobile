import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map_flat.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map_native.dart';

/// A place on the map.
typedef FoxMapPoint = ({double lat, double lng});

/// A widget drawn over the map at a coordinate. [anchor] is the point of the
/// child that sits on the coordinate: `bottomCenter` for a pin with its tail
/// down, `center` for a dot.
class FoxMapMarker {
  const FoxMapMarker({
    required this.lat,
    required this.lng,
    required this.child,
    this.width = 48,
    this.height = 48,
    this.anchor = Alignment.center,
  })  : painter = null,
        id = null,
        onTap = null;

  /// A marker drawn by [painter]. The native map draws it itself, so it
  /// stays on its spot while the map is dragged (mobile#713); a widget
  /// marker is placed after each camera change and trails a frame behind.
  /// Use it for a still pin with nothing to tap.
  FoxMapMarker.painted({
    required this.lat,
    required this.lng,
    required CustomPainter this.painter,
    this.width = 48,
    this.height = 48,
    this.anchor = Alignment.center,
  })  : child = CustomPaint(painter: painter),
        id = null,
        onTap = null;

  /// A pin the native map draws itself from [painter], so it stays on its
  /// spot while the map moves, and that answers taps ([onTap]). [id] names
  /// what it shows: the same id is not drawn again, so change it when the
  /// look changes. The flat map (tests, no token) lays [child] instead.
  const FoxMapMarker.sticky({
    required this.lat,
    required this.lng,
    required CustomPainter this.painter,
    required String this.id,
    required this.child,
    this.onTap,
    this.width = 48,
    this.height = 48,
    this.anchor = Alignment.center,
  });

  final double lat;
  final double lng;
  final double width;
  final double height;
  final Alignment anchor;
  final Widget child;

  /// Set for a [FoxMapMarker.painted] or [FoxMapMarker.sticky] marker.
  final CustomPainter? painter;

  /// What a [FoxMapMarker.sticky] marker shows; its drawing is kept by it.
  final String? id;

  /// A tap on a [FoxMapMarker.sticky] marker on the native map.
  final VoidCallback? onTap;
}

/// A line on the map, such as a route. Lines draw in list order, the first
/// at the bottom, so a wide pale one first makes a casing.
class FoxMapLine {
  const FoxMapLine({
    required this.points,
    required this.color,
    this.width = 4,
  });

  final List<FoxMapPoint> points;
  final Color color;
  final double width;
}

/// A filled shape with an outline, such as a service area.
class FoxMapArea {
  const FoxMapArea({
    required this.ring,
    required this.fill,
    required this.stroke,
    this.strokeWidth = 2,
  });

  final List<FoxMapPoint> ring;
  final Color fill;
  final Color stroke;
  final double strokeWidth;
}

/// What the map behind a [FoxMapController] can do.
abstract interface class FoxMapDriver {
  Future<void> moveTo(
    double lat,
    double lng, {
    double? zoom,
    double? bearing,
    double? pitch,
  });

  Future<void> fit(
    List<FoxMapPoint> points, {
    required EdgeInsets padding,
    required double maxZoom,
    double? bearing,
    double? pitch,
  });
}

/// Moves the camera of the [FoxMap] it is given to. Does nothing while no
/// map shows it.
class FoxMapController {
  /// Set by the map that shows this controller; null while none does.
  FoxMapDriver? driver;

  /// Animates to the point; zoom, bearing and tilt stay unless given.
  Future<void> moveTo(
    double lat,
    double lng, {
    double? zoom,
    double? bearing,
    double? pitch,
  }) =>
      driver?.moveTo(
        lat,
        lng,
        zoom: zoom,
        bearing: bearing,
        pitch: pitch,
      ) ??
      Future<void>.value();

  /// Frames all [points], keeping [padding] clear.
  Future<void> fit(
    List<FoxMapPoint> points, {
    EdgeInsets padding = EdgeInsets.zero,
    double maxZoom = 17,
    double? bearing,
    double? pitch,
  }) =>
      driver?.fit(
        points,
        padding: padding,
        maxZoom: maxZoom,
        bearing: bearing,
        pitch: pitch,
      ) ??
      Future<void>.value();
}

/// The app's map: Mapbox Standard (3D buildings, lighting, pitch) on Android,
/// iOS and web. With no Mapbox token, or on desktop, it is a flat stand-in
/// that places the markers on a plain background, so tests and a build with no
/// token still run. Markers are Flutter widgets laid over the map.
class FoxMap extends StatelessWidget {
  const FoxMap({
    required this.centerLat,
    required this.centerLng,
    this.zoom = 12,
    this.pitch = 0,
    this.minZoom = 3,
    this.maxZoom = 18,
    this.night = false,
    this.interactive = true,
    this.markers = const [],
    this.lines = const [],
    this.areas = const [],
    this.controller,
    this.onTap,
    this.onTapAt,
    this.onIdle,
    this.onZoom,
    this.token,
    super.key,
  });

  final double centerLat;
  final double centerLng;
  final double zoom;

  /// Camera tilt in degrees; 3D buildings show from about 40.
  final double pitch;

  /// How far the camera may zoom out, so the world never leaves blank space.
  final double minZoom;
  final double maxZoom;

  /// Standard's night light preset, for the screens that were dark.
  final bool night;

  /// False for a preview inside a scrolling page: no touch reaches the map,
  /// so the page keeps scrolling.
  final bool interactive;

  final List<FoxMapMarker> markers;
  final List<FoxMapLine> lines;
  final List<FoxMapArea> areas;
  final FoxMapController? controller;

  /// A tap on the map itself, not on a marker.
  final VoidCallback? onTap;

  /// The same tap, with the coordinate under the finger.
  final ValueChanged<FoxMapPoint>? onTapAt;

  /// The camera stopped; its centre.
  final ValueChanged<FoxMapPoint>? onIdle;

  /// The zoom, as the map opens and whenever it changes by a quarter level
  /// or more, so pins can cluster as the camera rises.
  final ValueChanged<double>? onZoom;

  /// The Mapbox public token; the app's configured one unless a test sets it.
  final String? token;

  /// Tests set this to false: a native map cannot be built in a widget test.
  @visibleForTesting
  static bool? nativeOverride;

  static bool get nativeSupported =>
      nativeOverride ??
      (kIsWeb ||
          defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static String _configuredToken() {
    try {
      return AppConfig.instance.mapboxToken.trim();
    } on Object {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = (token ?? _configuredToken()).trim();
    if (t.isEmpty || !nativeSupported) {
      return FoxMapFlat(
        centerLat: centerLat,
        centerLng: centerLng,
        zoom: zoom,
        markers: markers,
        controller: controller,
        onTap: onTap,
        onTapAt: onTapAt,
        onZoom: onZoom,
      );
    }
    return FoxMapNative(
      token: t,
      centerLat: centerLat,
      centerLng: centerLng,
      zoom: zoom,
      pitch: pitch,
      minZoom: minZoom,
      maxZoom: maxZoom,
      night: night,
      interactive: interactive,
      markers: markers,
      lines: lines,
      areas: areas,
      controller: controller,
      onTap: onTap,
      onTapAt: onTapAt,
      onIdle: onIdle,
      onZoom: onZoom,
    );
  }
}

/// Lays [markers] at [positions] (null: not on screen).
class FoxMapMarkers extends StatelessWidget {
  const FoxMapMarkers({
    required this.markers,
    required this.positions,
    super.key,
  });

  final List<FoxMapMarker> markers;
  final List<Offset?> positions;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (var i = 0; i < markers.length && i < positions.length; i++)
          if (positions[i] case final at?)
            Positioned(
              left: at.dx - markers[i].width * (markers[i].anchor.x + 1) / 2,
              top: at.dy - markers[i].height * (markers[i].anchor.y + 1) / 2,
              width: markers[i].width,
              height: markers[i].height,
              child: markers[i].child,
            ),
      ],
    );
  }
}
