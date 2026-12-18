import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/fox/fox_buttons.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Where a venue or event is: a heading, the place, and a map with a lime pin,
/// as the web draws it. The exact spot is only given after booking, so there
/// is no way to open directions from here. Tapping the map opens it full
/// screen, where it can be moved and zoomed (mobile#713).
///
/// The map is Mapbox Standard at night, with 3D buildings, and needs the
/// app's public token. With no coordinates, or no token, the map is a
/// placeholder panel. Draws nothing when there is no place and no coordinates
/// either.
class LocationCard extends StatelessWidget {
  const LocationCard({
    required this.title,
    required this.place,
    this.lat,
    this.lng,
    this.mapboxToken,
    super.key,
  });

  final String title;

  /// "Baguio, Benguet": the town the place is in.
  final String place;
  final double? lat;
  final double? lng;

  /// The Mapbox public token; the app's configured one unless a test sets it.
  @visibleForTesting
  final String? mapboxToken;

  static String _configuredToken() {
    try {
      return AppConfig.instance.mapboxToken;
    } on Object {
      // Config not loaded (some tests): no map.
      return '';
    }
  }

  bool get _hasPin => lat != null && lng != null;

  @override
  Widget build(BuildContext context) {
    final hasPlace = place.trim().isNotEmpty;
    if (!hasPlace && !_hasPin) return const SizedBox.shrink();
    final l10n = context.l10n;
    final token = (mapboxToken ?? _configuredToken()).trim();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.display(size: 18)),
          if (hasPlace) ...[
            const SizedBox(height: 4),
            Text(place.trim(), style: AppTypography.body(size: 13)),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: AppRadius.brCard,
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.brCard,
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                children: [
                  if (_hasPin && token.isNotEmpty) ...[
                    _PinMap(lat: lat!, lng: lng!, token: token),
                    Positioned.fill(
                      child: Semantics(
                        button: true,
                        label: l10n.locationOpenMap,
                        child: GestureDetector(
                          key: const Key('location-open-map'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              fullscreenDialog: true,
                              builder: (_) => _MapPage(
                                title: title,
                                place: place.trim(),
                                lat: lat!,
                                lng: lng!,
                                token: token,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      top: 10,
                      right: 10,
                      child: IgnorePointer(child: _ExpandBadge()),
                    ),
                  ] else
                    const _NoPin(),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _Chip(text: l10n.locationAfterBooking),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinMap extends StatelessWidget {
  const _PinMap({
    required this.lat,
    required this.lng,
    required this.token,
    this.interactive = false,
  });

  final double lat;
  final double lng;
  final String token;

  /// Off for the preview inside a scrolling page, so one finger keeps
  /// scrolling the page; on for the full-screen map.
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    // Mapbox draws its own logo and credit.
    return FoxMap(
      token: token,
      centerLat: lat,
      centerLng: lng,
      zoom: 15,
      pitch: 45,
      night: true,
      interactive: interactive,
      markers: [
        FoxMapMarker(
          lat: lat,
          lng: lng,
          width: 28,
          height: 36,
          anchor: Alignment.bottomCenter,
          child: const CustomPaint(painter: _PinPainter()),
        ),
      ],
    );
  }
}

/// The map on its own screen, to move and zoom; the exact spot is still only
/// given after booking.
class _MapPage extends StatelessWidget {
  const _MapPage({
    required this.title,
    required this.place,
    required this.lat,
    required this.lng,
    required this.token,
  });

  final String title;
  final String place;
  final double lat;
  final double lng;
  final String token;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _PinMap(lat: lat, lng: lng, token: token, interactive: true),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  FoxIconButton(
                    key: const Key('location-close-map'),
                    icon: Icons.close_rounded,
                    tooltip: l10n.locationCloseMap,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  // On a card in the app's own colours, so it reads on any
                  // map style and follows the app into dark mode.
                  Expanded(
                    child: Container(
                      key: const Key('location-map-heading'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: fox.surface,
                        borderRadius: AppRadius.brCard,
                        border: Border.all(color: fox.line),
                        boxShadow: AppEffects.floatShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.display(
                              size: 16,
                              color: fox.ink,
                            ),
                          ),
                          if (place.isNotEmpty)
                            Text(
                              place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(
                                size: 13,
                                color: fox.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _Chip(text: l10n.locationAfterBooking),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The small "open full screen" mark on the preview.
class _ExpandBadge extends StatelessWidget {
  const _ExpandBadge();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.canvas.withValues(alpha: 0.8),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderStrong),
        ),
        child: const Icon(
          Icons.open_in_full_rounded,
          size: 16,
          color: AppColors.textPrimary,
        ),
      );
}

/// Shown when the venue or event has no pin yet.
class _NoPin extends StatelessWidget {
  const _NoPin();

  @override
  Widget build(BuildContext context) => const Center(
        child: Icon(
          Icons.location_off_outlined,
          size: 34,
          color: AppColors.textFaint,
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: AppRadius.brPill,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.canvas.withValues(alpha: 0.8),
              borderRadius: AppRadius.brPill,
              border: Border.all(color: AppColors.borderStrong),
            ),
            child: Text(
              text,
              style: AppTypography.label(color: AppColors.textPrimary),
            ),
          ),
        ),
      );
}

/// The web's map pin: a lime teardrop with a dark centre.
class _PinPainter extends CustomPainter {
  const _PinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn in the web's 28 x 36 box, scaled to fit.
    canvas.scale(size.width / 28, size.height / 36);
    final drop = Path()
      ..moveTo(14, 35)
      ..cubicTo(14, 35, 26.5, 20.8, 26.5, 13.5)
      ..cubicTo(26.5, 6.6, 20.9, 1, 14, 1)
      ..cubicTo(7.1, 1, 1.5, 6.6, 1.5, 13.5)
      ..cubicTo(1.5, 20.8, 14, 35, 14, 35)
      ..close();
    canvas
      ..drawShadow(drop, AppColors.accent, 4, false)
      ..drawPath(drop, Paint()..color = AppColors.accent)
      ..drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.canvas,
      )
      ..drawCircle(
        const Offset(14, 13.5),
        5,
        Paint()..color = AppColors.canvas,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
