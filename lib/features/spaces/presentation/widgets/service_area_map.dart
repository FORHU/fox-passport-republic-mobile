import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/domain/venue_detail.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// A map where the host taps to drop the venue's pin. Around the pin it draws
/// the service area, and in a warning colour the areas of venues nearby. When
/// the pin is set from elsewhere, such as the phone's position, the map moves
/// to it.
class ServiceAreaMap extends StatefulWidget {
  const ServiceAreaMap({
    required this.center,
    required this.neighbours,
    required this.onPin,
    this.radiusMeters,
    this.mapboxToken,
    super.key,
  });

  final GeoPoint? center;

  /// A circle drawn around the pin; none when null (venues choose a coverage
  /// area instead, mobile#498).
  final double? radiusMeters;
  final List<VenueBoundary> neighbours;
  final ValueChanged<GeoPoint> onPin;

  /// The Mapbox public token; the app's configured one unless a test sets it.
  @visibleForTesting
  final String? mapboxToken;

  @override
  State<ServiceAreaMap> createState() => _ServiceAreaMapState();
}

class _ServiceAreaMapState extends State<ServiceAreaMap> {
  // Manila: somewhere to start before the host has placed a pin.
  static const FoxMapPoint _start = (lat: 14.5995, lng: 120.9842);

  final _controller = FoxMapController();

  /// The last point the host tapped, which already shows under the finger.
  GeoPoint? _tapped;

  static String _configuredToken() {
    try {
      return AppConfig.instance.mapboxToken;
    } on Object {
      return '';
    }
  }

  static List<FoxMapPoint> _points(List<List<double>> ring) => [
        for (final p in ring) (lat: p[1], lng: p[0]),
      ];

  @override
  void didUpdateWidget(ServiceAreaMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final pin = widget.center;
    // A tap already shows under the finger; a pin set from elsewhere (the
    // phone's position) needs the map brought to it.
    if (pin != null && pin != oldWidget.center && pin != _tapped) {
      unawaited(_controller.moveTo(pin.lat, pin.lng, zoom: 15));
    }
  }

  @override
  Widget build(BuildContext context) {
    final token = (widget.mapboxToken ?? _configuredToken()).trim();
    final pin = widget.center;
    if (token.isEmpty) {
      return _Frame(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              context.l10n.studioMapNeedsToken,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
          ),
        ),
      );
    }

    return _Frame(
      child: FoxMap(
        token: token,
        controller: _controller,
        centerLat: pin?.lat ?? _start.lat,
        centerLng: pin?.lng ?? _start.lng,
        zoom: pin == null ? 11 : 15,
        pitch: 45,
        night: true,
        onTapAt: (point) {
          _tapped = point;
          widget.onPin(point);
        },
        areas: [
          for (final n in widget.neighbours)
            FoxMapArea(
              ring: _points(n.ring),
              fill: AppColors.warning.withValues(alpha: 0.18),
              stroke: AppColors.warning,
              strokeWidth: 1.5,
            ),
          if (pin != null && widget.radiusMeters != null)
            FoxMapArea(
              ring: _points(circlePolygon(pin, widget.radiusMeters!)),
              fill: AppColors.accent.withValues(alpha: 0.2),
              stroke: AppColors.accent,
            ),
        ],
        markers: [
          if (pin != null)
            FoxMapMarker(
              lat: pin.lat,
              lng: pin.lng,
              width: 36,
              height: 44,
              anchor: Alignment.bottomCenter,
              child: const Icon(
                Icons.location_on_rounded,
                size: 40,
                color: AppColors.accent,
              ),
            ),
        ],
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: AppRadius.brCard,
        child: Container(
          height: 280,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
          ),
          child: child,
        ),
      );
}
