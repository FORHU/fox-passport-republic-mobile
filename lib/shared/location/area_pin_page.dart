import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Set on map (`FlowAreaPin`): move the map under a fixed pin (or search, or
/// jump to where you are), then confirm. It can be saved as Home, Work or
/// another place on the way. Pops with the city under the pin.
class AreaPinPage extends ConsumerStatefulWidget {
  const AreaPinPage({this.start, super.key});

  /// Where the map opens; Manila when unknown.
  final ({double lat, double lng})? start;

  @override
  ConsumerState<AreaPinPage> createState() => _AreaPinPageState();
}

class _AreaPinPageState extends ConsumerState<AreaPinPage> {
  static const FoxMapPoint _manila = (lat: 14.5995, lng: 120.9842);

  late FoxMapPoint _centre = widget.start ?? _manila;
  DevicePlace? _place;
  bool _resolving = true;
  Timer? _debounce;
  int _lookup = 0;
  final _map = FoxMapController();
  final _search = TextEditingController();
  bool _busy = false;

  /// What to save the spot as: `home`, `work`, `other`, or nothing.
  String? _saveAs;

  @override
  void initState() {
    super.initState();
    unawaited(_resolve());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Moves the map, and the pin's place, to [lat], [lng].
  Future<void> _goTo(double lat, double lng) async {
    _centre = (lat: lat, lng: lng);
    _debounce?.cancel();
    setState(() => _resolving = true);
    await _map.moveTo(lat, lng, zoom: 15);
    await _resolve();
  }

  Future<void> _find(String query) async {
    final text = query.trim();
    if (text.isEmpty) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final hit = await ref.read(placeGeocoderProvider).find(text);
    if (!mounted) return;
    if (hit == null) {
      showTopToast(context, l10n.areaSearchNotFound);
      return;
    }
    await _goTo(hit.lat, hit.lng);
  }

  Future<void> _locate() async {
    final l10n = context.l10n;
    final result = await ref.read(deviceLocatorProvider).locate();
    if (!mounted) return;
    if (!result.isOk) {
      showTopToast(
        context,
        switch (result.outcome) {
          LocateOutcome.denied => l10n.areaLocationDenied,
          LocateOutcome.serviceOff => l10n.areaLocationOff,
          _ => l10n.areaLocationFailed,
        },
      );
      return;
    }
    await _goTo(result.lat!, result.lng!);
  }

  /// Saves the spot as [_saveAs] when one is picked, then pops with [city].
  /// A failed save says so and still sets the area.
  Future<void> _confirm(String city) async {
    final saveAs = _saveAs;
    if (saveAs != null) {
      final l10n = context.l10n;
      setState(() => _busy = true);
      try {
        await ref.read(placesRepositoryProvider).create(
              NewPlace(
                name: switch (saveAs) {
                  'home' => l10n.areaSaveHome,
                  'work' => l10n.areaSaveWork,
                  _ => l10n.areaSaveOther,
                },
                addressLine: city,
                city: city,
                state: _place?.province ?? city,
                lat: _centre.lat,
                lng: _centre.lng,
              ),
            );
        ref.invalidate(myPlacesProvider);
      } on Object {
        if (mounted) showTopToast(context, l10n.areaSaveFailed);
      }
    }
    if (mounted) Navigator.of(context).pop(city);
  }

  void _moved(FoxMapPoint centre) {
    // The map also reports when it first settles: only a real move counts.
    if ((centre.lat - _centre.lat).abs() < 1e-5 &&
        (centre.lng - _centre.lng).abs() < 1e-5) {
      return;
    }
    _centre = centre;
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
          .placeAt(_centre.lat, _centre.lng);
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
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
            child: FoxMap(
              centerLat: _centre.lat,
              centerLng: _centre.lng,
              zoom: 14,
              controller: _map,
              onIdle: _moved,
            ),
          ),
          // The pin stays in the middle; its tip marks the spot. The hint
          // floats above it.
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: fox.ink,
                        borderRadius: AppRadius.brPill,
                      ),
                      child: Text(
                        l10n.areaPinHint,
                        style: AppTypography.body(
                          size: 13,
                          color: fox.surface,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Icon(
                      Icons.location_on_rounded,
                      size: 44,
                      color: fox.primary,
                      semanticLabel: l10n.areaPinLabel,
                    ),
                  ],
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
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fox.surface,
                        borderRadius: AppRadius.brPill,
                        boxShadow: AppEffects.floatShadow,
                      ),
                      child: TextField(
                        key: const Key('area-pin-search'),
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _find,
                        style: AppTypography.body(color: fox.ink),
                        decoration: InputDecoration(
                          hintText: l10n.areaPinSearchHint,
                          hintStyle: AppTypography.body(color: fox.muted),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: fox.muted,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 16, 12),
                  child: FoxIconButton(
                    key: const Key('area-pin-locate'),
                    icon: Icons.near_me_rounded,
                    tooltip: l10n.areaUseDevice,
                    variant: FoxIconButtonVariant.floating,
                    onPressed: () => unawaited(_locate()),
                  ),
                ),
                Container(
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
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: fox.primarySoft,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.location_on_rounded,
                                  size: 20,
                                  color: fox.primaryStrong,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _resolving
                                      ? l10n.areaPinFinding
                                      : label.isEmpty
                                          ? l10n.areaPinUnknown
                                          : label,
                                  style: AppTypography.display(
                                    size: 18,
                                    color: fox.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          EyebrowLabel(l10n.areaSaveAs),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final (key, name) in [
                                ('home', l10n.areaSaveHome),
                                ('work', l10n.areaSaveWork),
                                ('other', l10n.areaSaveOther),
                              ])
                                FoxChip(
                                  key: Key('area-save-$key'),
                                  label: name,
                                  selected: _saveAs == key,
                                  onTap: () => setState(
                                    () => _saveAs = _saveAs == key ? null : key,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          FoxButton(
                            label: l10n.areaPinConfirm,
                            expand: true,
                            onPressed: _resolving || city == null || _busy
                                ? null
                                : () => unawaited(_confirm(city)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
