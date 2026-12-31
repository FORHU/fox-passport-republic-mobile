import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';

/// The map with no Mapbox behind it: a plain background, markers placed
/// around the camera centre at the Web Mercator scale of the zoom. Lines and
/// areas are not drawn.
class FoxMapFlat extends StatefulWidget {
  const FoxMapFlat({
    required this.centerLat,
    required this.centerLng,
    required this.zoom,
    required this.markers,
    this.controller,
    this.onTap,
    this.onTapAt,
    this.onZoom,
    super.key,
  });

  final double centerLat;
  final double centerLng;
  final double zoom;
  final List<FoxMapMarker> markers;
  final FoxMapController? controller;
  final VoidCallback? onTap;
  final ValueChanged<FoxMapPoint>? onTapAt;
  final ValueChanged<double>? onZoom;

  @override
  State<FoxMapFlat> createState() => _FoxMapFlatState();
}

class _FoxMapFlatState extends State<FoxMapFlat> implements FoxMapDriver {
  late double _lat = widget.centerLat;
  late double _lng = widget.centerLng;
  late double _zoom = widget.zoom;
  Size _size = const Size(400, 800);

  // Degrees to pixels at the current zoom.
  double get _scale => 256 * math.pow(2, _zoom) / 360;

  @override
  void initState() {
    super.initState();
    widget.controller?.driver = this;
    WidgetsBinding.instance.addPostFrameCallback((_) => _zoomed());
  }

  /// Tells [FoxMapFlat.onZoom] the zoom after it may have changed.
  void _zoomed() {
    if (mounted) widget.onZoom?.call(_zoom);
  }

  @override
  void didUpdateWidget(FoxMapFlat old) {
    super.didUpdateWidget(old);
    widget.controller?.driver = this;
  }

  @override
  void dispose() {
    if (widget.controller?.driver == this) widget.controller?.driver = null;
    super.dispose();
  }

  @override
  Future<void> moveTo(
    double lat,
    double lng, {
    double? zoom,
    double? bearing,
    double? pitch,
  }) async {
    setState(() {
      _lat = lat;
      _lng = lng;
      _zoom = zoom ?? _zoom;
    });
    if (zoom != null) _zoomed();
  }

  @override
  Future<void> fit(
    List<FoxMapPoint> points, {
    required EdgeInsets padding,
    required double maxZoom,
    double? bearing,
    double? pitch,
  }) async {
    if (points.isEmpty) return;
    final lats = points.map((p) => p.lat);
    final lngs = points.map((p) => p.lng);
    final spanLat = lats.reduce(math.max) - lats.reduce(math.min);
    final spanLng = lngs.reduce(math.max) - lngs.reduce(math.min);
    final w = math.max(1, _size.width - padding.horizontal);
    final h = math.max(1, _size.height - padding.vertical);
    final zoomX =
        spanLng == 0 ? maxZoom : math.log(w / (spanLng * 256 / 360)) / math.ln2;
    final zoomY =
        spanLat == 0 ? maxZoom : math.log(h / (spanLat * 256 / 360)) / math.ln2;
    setState(() {
      _lat = (lats.reduce(math.max) + lats.reduce(math.min)) / 2;
      _lng = (lngs.reduce(math.max) + lngs.reduce(math.min)) / 2;
      _zoom = math.min(maxZoom, math.min(zoomX, zoomY));
    });
    _zoomed();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        _size = box.biggest;
        final centre = Offset(box.maxWidth / 2, box.maxHeight / 2);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTapUp: (d) {
                  widget.onTap?.call();
                  final at = d.localPosition - centre;
                  widget.onTapAt?.call(
                    (lat: _lat - at.dy / _scale, lng: _lng + at.dx / _scale),
                  );
                },
                child: ColoredBox(color: context.fox.mapLand),
              ),
            ),
            FoxMapMarkers(
              markers: widget.markers,
              positions: [
                for (final m in widget.markers)
                  centre +
                      Offset(
                        (m.lng - _lng) * _scale,
                        -(m.lat - _lat) * _scale,
                      ),
              ],
            ),
          ],
        );
      },
    );
  }
}
