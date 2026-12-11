import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/area_pin_page.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "Where are you?" (`FlowArea`): the device position, a spot on the map,
/// saved places, recent areas, the profile city, or a city typed in.
/// Nothing here asks for a permission until a row is tapped.
Future<void> showAreaSheet(BuildContext context) => showFoxSheet<void>(
      context: context,
      title: context.l10n.areaTitle,
      builder: (_) => const _AreaSheet(),
    );

/// The last few cities picked here, newest first.
class RecentAreas extends Notifier<List<String>> {
  static const _key = 'area_recent_v1';
  static const max = 3;

  StorageService? get _storage {
    try {
      return ref.read(storageServiceProvider);
    } on Object {
      return null; // Tests without storage keep recents in memory.
    }
  }

  @override
  List<String> build() {
    final raw = _storage?.getString(_key);
    if (raw == null) return const [];
    try {
      return [for (final c in jsonDecode(raw) as List) c.toString()];
    } on Object {
      return const [];
    }
  }

  Future<void> add(String city) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return;
    state = [trimmed, ...state.where((c) => c != trimmed)].take(max).toList();
    await _storage?.setString(_key, jsonEncode(state));
  }
}

final recentAreasProvider = NotifierProvider<RecentAreas, List<String>>(
  RecentAreas.new,
);

class _AreaSheet extends ConsumerStatefulWidget {
  const _AreaSheet();

  @override
  ConsumerState<_AreaSheet> createState() => _AreaSheetState();
}

class _AreaSheetState extends ConsumerState<_AreaSheet> {
  final _controller = TextEditingController();
  bool _locating = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _useDevice() async {
    final l10n = context.l10n;
    setState(() => _locating = true);
    final outcome = await ref.read(areaProvider.notifier).useDevice();
    if (!mounted) return;
    setState(() => _locating = false);
    switch (outcome) {
      case LocateOutcome.ok:
        Navigator.of(context).pop();
      case LocateOutcome.denied:
        showTopToast(context, l10n.areaLocationDenied);
      case LocateOutcome.serviceOff:
        showTopToast(context, l10n.areaLocationOff);
      case LocateOutcome.failed:
        showTopToast(context, l10n.areaLocationFailed);
    }
  }

  Future<void> _useProfile() async {
    await ref.read(areaProvider.notifier).useProfile();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _useCity(String city) async {
    if (city.trim().isEmpty) return;
    await ref.read(areaProvider.notifier).useCity(city);
    await ref.read(recentAreasProvider.notifier).add(city);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _setOnMap() async {
    final area = ref.read(areaProvider);
    final city = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => AreaPinPage(
          start: area.lat != null && area.lng != null
              ? (lat: area.lat!, lng: area.lng!)
              : null,
        ),
      ),
    );
    if (city != null) await _useCity(city);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final area = ref.watch(areaProvider);
    final profileCity = ref.watch(profileCityProvider).value;
    final places = ref.watch(myPlacesProvider).value ?? const [];
    final recent = ref.watch(recentAreasProvider);
    final current = ref.watch(areaFilterProvider).label;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Option(
              icon: Icons.my_location_rounded,
              title: l10n.areaUseDevice,
              subtitle:
                  area.source == AreaSource.device && area.deviceCity != null
                      ? area.deviceCity!
                      : l10n.areaUseDeviceHint,
              selected: area.source == AreaSource.device,
              busy: _locating,
              onTap: _locating ? null : _useDevice,
            ),
            _Option(
              icon: Icons.push_pin_outlined,
              title: l10n.areaSetOnMap,
              subtitle: l10n.areaSetOnMapHint,
              selected: false,
              onTap: _setOnMap,
            ),
            if (profileCity != null)
              _Option(
                icon: Icons.home_outlined,
                title: l10n.areaUseProfile(profileCity),
                selected: area.source == AreaSource.profile,
                onTap: _useProfile,
              ),
            if (places.any((p) => p.city != null)) ...[
              const SizedBox(height: 14),
              EyebrowLabel(l10n.areaSavedPlaces),
              for (final place in places)
                if (place.city case final city?)
                  _Option(
                    icon: Icons.bookmark_border_rounded,
                    title: place.name,
                    subtitle: city,
                    selected: false,
                    onTap: () => _useCity(city),
                  ),
            ],
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 14),
              EyebrowLabel(l10n.areaRecent),
              for (final city in recent)
                _Option(
                  icon: Icons.history_rounded,
                  title: city,
                  subtitle: area.source == AreaSource.manual &&
                          area.manualCity == city
                      ? l10n.areaShowingHere
                      : null,
                  selected: area.source == AreaSource.manual &&
                      area.manualCity == city,
                  onTap: () => _useCity(city),
                ),
            ],
            const SizedBox(height: 14),
            EyebrowLabel(l10n.areaOtherCity),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _useCity,
                    cursorColor: fox.primary,
                    style: AppTypography.body(color: fox.ink),
                    decoration: InputDecoration(
                      hintText: l10n.areaOtherCityHint,
                      hintStyle: AppTypography.body(color: fox.muted),
                      filled: true,
                      fillColor: fox.ground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: fox.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: fox.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: fox.ink, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FoxButton(
                  label: l10n.areaGo,
                  variant: FoxButtonVariant.secondary,
                  onPressed: () => _useCity(_controller.text),
                ),
              ],
            ),
            if (current != null) ...[
              const SizedBox(height: 16),
              FoxButton(
                label: l10n.areaShowEventsIn(current),
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One choice: a round icon, a title and an optional line under it.
class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final subtitle = this.subtitle;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brSm,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: fox.line)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected ? fox.primarySoft : fox.chip,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: selected ? fox.primaryText : fox.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.display(size: 14, color: fox.ink),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppTypography.body(size: 12, color: fox.muted),
                      ),
                  ],
                ),
              ),
              if (busy)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: fox.primary,
                  ),
                )
              else if (selected)
                Icon(Icons.check_circle_rounded, size: 20, color: fox.primary),
            ],
          ),
        ),
      ),
    );
  }
}
