import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:latlong2/latlong.dart';

/// Set on map (`FlowAreaPin`): move the map under a fixed pin, then confirm.
/// Pops with the city under the pin.
class AreaPinPage extends ConsumerStatefulWidget {
  const AreaPinPage({this.start, this.tileProvider, super.key});

  /// Where the map opens; Manila when unknown.
  final ({double lat, double lng})? start;

  /// Tests swap in a provider that never touches the network.
  final TileProvider? tileProvider;

  @override
  ConsumerState<AreaPinPage> createState() => _AreaPinPageState();
}

class _AreaPinPageState extends ConsumerState<AreaPinPage> {
  static const _manila = LatLng(14.5995, 120.9842);

  late LatLng _centre = widget.start == null
      ? _manila
      : LatLng(widget.start!.lat, widget.start!.lng);
  DevicePlace? _place;
  bool _resolving = true;
  Timer? _debounce;
  int _lookup = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_resolve());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _moved(MapCamera camera) {
    _centre = camera.center;
    _debounce?.cancel();
    setState(() => _resolving = true);
    _debounce = Timer(const Duration(milliseconds: 500), _resolve);
  }

  Future<void> _resolve() async {
    final id = ++_lookup;
    DevicePlace? place;
    try {
      place = await ref
          .read(deviceLocatorProvider)
          .placeAt(_centre.latitude, _centre.longitude);
    } on Object {
      place = null;
    }
    // A later move may have started a newer lookup.
    if (!mounted || id != _lookup) return;
    setState(() {
      _place = place;
      _resolving = false;
    });
  }

  static String _token() {
    try {
      return AppConfig.instance.mapboxToken.trim();
    } on Object {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final token = _token();
    final city = _place?.city;
    final label = [
      if (city != null) city,
      if (_place?.province case final p? when p != city) p,
    ].join(', ');

    return Scaffold(
      backgroundColor: fox.mapLand,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _centre,
                initialZoom: 14,
                onPositionChanged: (camera, hasGesture) {
                  if (hasGesture) _moved(camera);
                },
              ),
              children: [
                if (token.isNotEmpty)
                  TileLayer(
                    urlTemplate:
                        'https://api.mapbox.com/styles/v1/mapbox/light-v11/'
                        'tiles/256/{z}/{x}/{y}{r}?access_token=$token',
                    userAgentPackageName: 'com.example.flutter_template',
                    retinaMode: RetinaMode.isHighDensity(context),
                    tileProvider: widget.tileProvider,
                  ),
              ],
            ),
          ),
          // The pin stays in the middle; its tip marks the spot.
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 44,
                  color: fox.primary,
                  semanticLabel: l10n.areaPinLabel,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  FoxIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    variant: FoxIconButtonVariant.floating,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: fox.surface,
                        borderRadius: AppRadius.brPill,
                        boxShadow: AppEffects.floatShadow,
                      ),
                      child: Text(
                        l10n.areaPinHint,
                        style: AppTypography.body(
                          size: 13,
                          color: fox.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              decoration: BoxDecoration(
                color: fox.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
                boxShadow: AppEffects.sheetShadow,
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EyebrowLabel(l10n.areaPinYourSpot),
                      const SizedBox(height: 6),
                      Text(
                        _resolving
                            ? l10n.areaPinFinding
                            : label.isEmpty
                                ? l10n.areaPinUnknown
                                : label,
                        style: AppTypography.display(size: 18, color: fox.ink),
                      ),
                      const SizedBox(height: 16),
                      FoxButton(
                        label: l10n.areaPinConfirm,
                        expand: true,
                        onPressed: _resolving || city == null
                            ? null
                            : () => Navigator.of(context).pop(city),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
