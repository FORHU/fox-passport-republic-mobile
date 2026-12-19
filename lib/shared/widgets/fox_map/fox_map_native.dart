import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

/// Mapbox Standard through the native SDK. Widget markers are laid over the
/// map; their screen positions come from the map after every camera change.
/// Painted markers ([FoxMapMarker.painted]) are point annotations the map
/// draws itself, so they stay put while it moves. Lines and areas are
/// GeoJSON layers in the style.
class FoxMapNative extends StatefulWidget {
  const FoxMapNative({
    required this.token,
    required this.centerLat,
    required this.centerLng,
    required this.zoom,
    required this.pitch,
    required this.minZoom,
    required this.maxZoom,
    required this.night,
    required this.interactive,
    required this.markers,
    required this.lines,
    required this.areas,
    this.controller,
    this.onTap,
    this.onTapAt,
    this.onIdle,
    super.key,
  });

  final String token;
  final double centerLat;
  final double centerLng;
  final double zoom;
  final double pitch;
  final double minZoom;
  final double maxZoom;
  final bool night;
  final bool interactive;
  final List<FoxMapMarker> markers;
  final List<FoxMapLine> lines;
  final List<FoxMapArea> areas;
  final FoxMapController? controller;
  final VoidCallback? onTap;
  final ValueChanged<FoxMapPoint>? onTapAt;
  final ValueChanged<FoxMapPoint>? onIdle;

  @override
  State<FoxMapNative> createState() => _FoxMapNativeState();
}

class _FoxMapNativeState extends State<FoxMapNative> implements FoxMapDriver {
  static const _linesSource = 'fox-lines';
  static const _areasSource = 'fox-areas';

  MapboxMap? _map;
  PointAnnotationManager? _pins;
  bool _pinning = false;
  bool _pinAgain = false;
  List<Offset?> _positions = const [];
  bool _projecting = false;
  bool _again = false;
  bool _styleReady = false;
  String? _linesJson;
  String? _areasJson;

  @override
  void initState() {
    super.initState();
    MapboxOptions.setAccessToken(widget.token);
    widget.controller?.driver = this;
  }

  @override
  void didUpdateWidget(FoxMapNative old) {
    super.didUpdateWidget(old);
    widget.controller?.driver = this;
    if (!_sameMarkers(old.markers, widget.markers)) {
      unawaited(_project());
      unawaited(_syncPins());
    }
    unawaited(_syncOverlays());
  }

  @override
  void dispose() {
    if (widget.controller?.driver == this) widget.controller?.driver = null;
    super.dispose();
  }

  static bool _sameMarkers(List<FoxMapMarker> a, List<FoxMapMarker> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].lat != b[i].lat || a[i].lng != b[i].lng) return false;
    }
    return true;
  }

  static Point _point(double lat, double lng) =>
      Point(coordinates: Position(lng, lat));

  /// The markers laid over the map as widgets.
  List<FoxMapMarker> get _overlay => [
        for (final m in widget.markers)
          if (m.painter == null) m,
      ];

  /// Draws the painted markers as point annotations, replacing the last set.
  /// One sync at a time; a change meanwhile asks for one more.
  Future<void> _syncPins() async {
    final map = _map;
    if (map == null || !_styleReady || !mounted) return;
    if (_pinning) {
      _pinAgain = true;
      return;
    }
    _pinning = true;
    try {
      final ratio = View.of(context).devicePixelRatio;
      final painted = [
        for (final m in widget.markers)
          if (m.painter != null) m,
      ];
      final pins = _pins ??=
          await map.annotations.createPointAnnotationManager(id: 'fox-pins');
      await pins.setIconAllowOverlap(true);
      await pins.setIconIgnorePlacement(true);
      await pins.deleteAll();
      if (painted.isNotEmpty) {
        await pins.createMulti([
          for (final m in painted)
            PointAnnotationOptions(
              geometry: _point(m.lat, m.lng),
              image: await _render(m, ratio),
              iconAnchor: _iconAnchor(m.anchor),
            ),
        ]);
      }
    } on Object catch (e) {
      debugPrint('FoxMap: painted markers not drawn: $e');
    } finally {
      _pinning = false;
    }
    if (_pinAgain) {
      _pinAgain = false;
      await _syncPins();
    }
  }

  /// A painted marker as a PNG at the screen's pixel ratio: iOS reads it at
  /// that scale, so it shows at the marker's size.
  static Future<Uint8List> _render(FoxMapMarker m, double ratio) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(ratio);
    m.painter!.paint(canvas, ui.Size(m.width, m.height));
    final image = await recorder.endRecording().toImage(
          (m.width * ratio).ceil(),
          (m.height * ratio).ceil(),
        );
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// The point of the image that sits on the coordinate.
  static IconAnchor _iconAnchor(Alignment a) {
    final top = a.y < 0;
    final bottom = a.y > 0;
    final left = a.x < 0;
    final right = a.x > 0;
    return switch ((top, bottom, left, right)) {
      (true, _, true, _) => IconAnchor.TOP_LEFT,
      (true, _, _, true) => IconAnchor.TOP_RIGHT,
      (true, _, _, _) => IconAnchor.TOP,
      (_, true, true, _) => IconAnchor.BOTTOM_LEFT,
      (_, true, _, true) => IconAnchor.BOTTOM_RIGHT,
      (_, true, _, _) => IconAnchor.BOTTOM,
      (_, _, true, _) => IconAnchor.LEFT,
      (_, _, _, true) => IconAnchor.RIGHT,
      _ => IconAnchor.CENTER,
    };
  }

  @override
  Future<void> moveTo(
    double lat,
    double lng, {
    double? zoom,
    double? bearing,
    double? pitch,
  }) async {
    await _map?.easeTo(
      CameraOptions(
        center: _point(lat, lng),
        zoom: zoom,
        bearing: bearing,
        pitch: pitch,
      ),
      MapAnimationOptions(duration: 600),
    );
  }

  @override
  Future<void> fit(
    List<FoxMapPoint> points, {
    required EdgeInsets padding,
    required double maxZoom,
    double? bearing,
    double? pitch,
  }) async {
    final map = _map;
    if (map == null || points.isEmpty) return;
    final camera = await map.cameraForCoordinatesPadding(
      [for (final p in points) _point(p.lat, p.lng)],
      CameraOptions(bearing: bearing ?? 0, pitch: pitch ?? 0),
      MbxEdgeInsets(
        top: padding.top,
        left: padding.left,
        bottom: padding.bottom,
        right: padding.right,
      ),
      maxZoom,
      null,
    );
    await map.easeTo(camera, MapAnimationOptions(duration: 600));
  }

  Future<void> _onCreated(MapboxMap map) async {
    _map = map;
    await map.setBounds(
      CameraBoundsOptions(minZoom: widget.minZoom, maxZoom: widget.maxZoom),
    );
    await map.scaleBar.updateSettings(ScaleBarSettings(enabled: false));
    if (!widget.interactive) {
      await map.gestures.updateSettings(
        GesturesSettings(
          scrollEnabled: false,
          rotateEnabled: false,
          pitchEnabled: false,
          pinchToZoomEnabled: false,
          pinchPanEnabled: false,
          doubleTapToZoomInEnabled: false,
          doubleTouchToZoomOutEnabled: false,
          quickZoomEnabled: false,
        ),
      );
    }
    map.addInteraction(
      TapInteraction.onMap((context) {
        widget.onTap?.call();
        final at = context.point.coordinates;
        widget.onTapAt?.call((lat: at.lat.toDouble(), lng: at.lng.toDouble()));
      }),
    );
    await _project();
  }

  Future<void> _onStyleLoaded(StyleLoadedEventData _) async {
    final map = _map;
    if (map == null) return;
    await map.setStyleImportConfigProperty(
      'basemap',
      'lightPreset',
      widget.night ? 'night' : 'day',
    );
    // A new style drops what was added to the old one.
    _styleReady = true;
    _linesJson = null;
    _areasJson = null;
    await _syncOverlays();
    await _syncPins();
  }

  Future<void> _onIdle(MapIdleEventData _) async {
    final cb = widget.onIdle;
    final map = _map;
    if (cb == null || map == null) return;
    final at = (await map.getCameraState()).center.coordinates;
    cb((lat: at.lat.toDouble(), lng: at.lng.toDouble()));
  }

  /// One projection at a time; a camera change meanwhile asks for one more.
  Future<void> _project() async {
    final map = _map;
    if (map == null || !mounted) return;
    if (_projecting) {
      _again = true;
      return;
    }
    _projecting = true;
    try {
      final markers = _overlay;
      final pixels = markers.isEmpty
          ? const <ScreenCoordinate>[]
          : await map.pixelsForCoordinates(
              [for (final m in markers) _point(m.lat, m.lng)],
            );
      if (!mounted) return;
      setState(() {
        _positions = [for (final p in pixels) Offset(p.x, p.y)];
      });
    } finally {
      _projecting = false;
    }
    if (_again) {
      _again = false;
      await _project();
    }
  }

  static String _css(Color c) =>
      'rgba(${(c.r * 255).round()},${(c.g * 255).round()},'
      '${(c.b * 255).round()},${c.a})';

  static List<List<double>> _coords(List<FoxMapPoint> ps) => [
        for (final p in ps) [p.lng, p.lat],
      ];

  Future<void> _syncOverlays() async {
    final map = _map;
    if (map == null || !_styleReady) return;
    final lines = jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        for (final (i, l) in widget.lines.indexed)
          if (l.points.length > 1)
            {
              'type': 'Feature',
              'properties': {
                'color': _css(l.color),
                'width': l.width,
                'z': i,
              },
              'geometry': {
                'type': 'LineString',
                'coordinates': _coords(l.points),
              },
            },
      ],
    });
    if (lines != _linesJson) {
      _linesJson = lines;
      if (await map.styleSourceExists(_linesSource)) {
        await map.setStyleSourceProperty(_linesSource, 'data', lines);
      } else {
        await map.addStyleSource(
          _linesSource,
          jsonEncode({'type': 'geojson', 'data': jsonDecode(lines)}),
        );
        await map.addStyleLayer(
          jsonEncode({
            'id': 'fox-lines-layer',
            'type': 'line',
            'source': _linesSource,
            'slot': 'middle',
            'layout': {
              'line-cap': 'round',
              'line-join': 'round',
              'line-sort-key': ['get', 'z'],
            },
            'paint': {
              'line-color': ['get', 'color'],
              'line-width': ['get', 'width'],
              'line-emissive-strength': 1,
            },
          }),
          null,
        );
      }
    }

    final areas = jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        for (final a in widget.areas)
          if (a.ring.length > 2)
            {
              'type': 'Feature',
              'properties': {
                'fill': _css(a.fill),
                'stroke': _css(a.stroke),
                'strokeWidth': a.strokeWidth,
              },
              'geometry': {
                'type': 'Polygon',
                'coordinates': [_coords(a.ring)],
              },
            },
      ],
    });
    if (areas != _areasJson) {
      _areasJson = areas;
      if (await map.styleSourceExists(_areasSource)) {
        await map.setStyleSourceProperty(_areasSource, 'data', areas);
      } else {
        await map.addStyleSource(
          _areasSource,
          jsonEncode({'type': 'geojson', 'data': jsonDecode(areas)}),
        );
        await map.addStyleLayer(
          jsonEncode({
            'id': 'fox-areas-fill',
            'type': 'fill',
            'source': _areasSource,
            'slot': 'middle',
            'paint': {
              'fill-color': ['get', 'fill'],
              'fill-emissive-strength': 1,
            },
          }),
          null,
        );
        await map.addStyleLayer(
          jsonEncode({
            'id': 'fox-areas-edge',
            'type': 'line',
            'source': _areasSource,
            'slot': 'middle',
            'paint': {
              'line-color': ['get', 'stroke'],
              'line-width': ['get', 'strokeWidth'],
              'line-emissive-strength': 1,
            },
          }),
          null,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !widget.interactive,
            child: MapWidget(
              viewport: CameraViewportState(
                center: _point(widget.centerLat, widget.centerLng),
                zoom: widget.zoom,
                pitch: widget.pitch,
              ),
              onMapCreated: _onCreated,
              onStyleLoadedListener: _onStyleLoaded,
              onCameraChangeListener: (_) => unawaited(_project()),
              onMapIdleListener: _onIdle,
            ),
          ),
        ),
        FoxMapMarkers(markers: _overlay, positions: _positions),
      ],
    );
  }
}
