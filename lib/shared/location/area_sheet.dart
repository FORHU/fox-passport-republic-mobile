import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/area_pin_page.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/add_place_sheet.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "Where are you?" (`FlowArea`): a place searched for, the device position,
/// a spot on the map, saved places, recent areas, or the profile city.
/// Nothing here asks for a permission until a row is tapped.
Future<void> showAreaSheet(BuildContext context) => showFoxSheet<void>(
      context: context,
      title: context.l10n.areaTitle,
      showClose: true,
      builder: (_) => const _AreaSheet(),
    );

/// The last few cities picked here, newest first, and when each was used.
class RecentAreas extends Notifier<List<String>> {
  static const _key = 'area_recent_v1';
  static const _timesKey = 'area_recent_at_v1';
  static const max = 3;

  Map<String, DateTime> _times = const {};

  /// When [city] was last picked; null for one picked before this was kept.
  DateTime? usedAt(String city) => _times[city];

  StorageService? get _storage {
    try {
      return ref.read(storageServiceProvider);
    } on Object {
      return null; // Tests without storage keep recents in memory.
    }
  }

  @override
  List<String> build() {
    _times = _readTimes();
    final raw = _storage?.getString(_key);
    if (raw == null) return const [];
    try {
      return [for (final c in jsonDecode(raw) as List) c.toString()];
    } on Object {
      return const [];
    }
  }

  Map<String, DateTime> _readTimes() {
    final raw = _storage?.getString(_timesKey);
    if (raw == null) return const {};
    try {
      return {
        for (final e in (jsonDecode(raw) as Map).entries)
          if (DateTime.tryParse('${e.value}') case final at?) '${e.key}': at,
      };
    } on Object {
      return const {};
    }
  }

  Future<void> add(String city, {DateTime? at}) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return;
    _times = {
      for (final c in state)
        if (c != trimmed && _times[c] != null) c: _times[c]!,
      trimmed: at ?? DateTime.now(),
    };
    state = [trimmed, ...state.where((c) => c != trimmed)].take(max).toList();
    _times = {
      for (final c in state)
        if (_times[c] != null) c: _times[c]!,
    };
    await _storage?.setString(_key, jsonEncode(state));
    await _storage?.setString(
      _timesKey,
      jsonEncode({
        for (final e in _times.entries) e.key: e.value.toIso8601String(),
      }),
    );
  }
}

/// "Today", "Yesterday", "3 days ago", "Last week", "2 weeks ago" or
/// "2 months ago".
String areaUsedLabel(AppLocalizations l10n, DateTime at, DateTime now) {
  final days = DateTime(now.year, now.month, now.day)
      .difference(DateTime(at.year, at.month, at.day))
      .inDays;
  if (days <= 0) return l10n.areaUsedToday;
  if (days == 1) return l10n.areaUsedYesterday;
  if (days < 7) return l10n.areaUsedDaysAgo(days);
  if (days < 14) return l10n.areaUsedLastWeek;
  if (days < 60) return l10n.areaUsedWeeksAgo(days ~/ 7);
  return l10n.areaUsedMonthsAgo(days ~/ 30);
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
  bool _searching = false;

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

  /// A place, mall or barangay: found, then named by its city. Anything the
  /// map can't find is taken as a city name, as the old "Another city" did.
  Future<void> _search(String query) async {
    final text = query.trim();
    if (text.isEmpty) return;
    setState(() => _searching = true);
    String? city;
    try {
      final hit = await ref.read(placeGeocoderProvider).find(text);
      if (hit != null) {
        city = (await ref.read(deviceLocatorProvider).placeAt(hit.lat, hit.lng))
            .city;
      }
    } on Object {
      city = null;
    }
    if (!mounted) return;
    setState(() => _searching = false);
    await _useCity(city ?? text);
  }

  Future<void> _addPlace() async {
    final place = await showAddPlaceSheet(context);
    if (place != null) ref.invalidate(myPlacesProvider);
  }

  static IconData _placeIcon(String name) => switch (name.toLowerCase()) {
        'home' => Icons.home_rounded,
        'work' => Icons.work_rounded,
        _ => Icons.place_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final area = ref.watch(areaProvider);
    final profileCity = ref.watch(profileCityProvider).value;
    final placesAsync = ref.watch(myPlacesProvider);
    final places = placesAsync.value ?? const [];
    final recent = ref.watch(recentAreasProvider);
    final recents = ref.read(recentAreasProvider.notifier);
    final current = ref.watch(areaFilterProvider).label;
    final now = DateTime.now();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('area-search'),
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (q) => unawaited(_search(q)),
              cursorColor: fox.primary,
              style: AppTypography.body(color: fox.ink),
              decoration: InputDecoration(
                hintText: l10n.areaSearchHint,
                hintStyle: AppTypography.body(color: fox.muted),
                prefixIcon: Icon(Icons.search_rounded, color: fox.muted),
                suffixIcon: _searching
                    ? Padding(
                        padding: const EdgeInsets.all(14),
                        child: SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: fox.primary,
                          ),
                        ),
                      )
                    : null,
                filled: true,
                fillColor: fox.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: fox.ink, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: fox.ink, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: fox.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 6),
            _Option(
              key: const Key('area-use-device'),
              icon: Icons.near_me_rounded,
              filled: true,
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
              key: const Key('area-set-on-map'),
              icon: Icons.map_rounded,
              title: l10n.areaSetOnMap,
              subtitle: l10n.areaSetOnMapHint,
              selected: false,
              chevron: true,
              onTap: _setOnMap,
            ),
            if (profileCity != null)
              _Option(
                icon: Icons.home_outlined,
                title: l10n.areaUseProfile(profileCity),
                selected: area.source == AreaSource.profile,
                onTap: _useProfile,
              ),
            // Saved places need an account; signed out, the section is left
            // out rather than offering an Add that cannot work.
            if (placesAsync.hasValue) ...[
              const SizedBox(height: 16),
              EyebrowLabel(l10n.areaSavedPlaces),
              const SizedBox(height: 8),
              SizedBox(
                height: 96,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final place in places)
                      if (place.city case final city?)
                        _PlaceCard(
                          key: Key('area-place-${place.id}'),
                          icon: _placeIcon(place.name),
                          title: place.name,
                          subtitle: city,
                          onTap: () => _useCity(city),
                        ),
                    _PlaceCard(
                      key: const Key('area-add-place'),
                      icon: Icons.add_rounded,
                      title: l10n.areaAddPlace,
                      subtitle: l10n.areaAddPlaceHint,
                      dashed: true,
                      onTap: () => unawaited(_addPlace()),
                    ),
                  ],
                ),
              ),
            ],
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 16),
              EyebrowLabel(l10n.areaRecent),
              for (final city in recent)
                _Option(
                  icon: Icons.schedule_rounded,
                  title: city,
                  subtitle: area.source == AreaSource.manual &&
                          area.manualCity == city
                      ? l10n.areaShowingHere
                      : switch (recents.usedAt(city)) {
                          final at? => areaUsedLabel(l10n, at, now),
                          null => null,
                        },
                  selected: area.source == AreaSource.manual &&
                      area.manualCity == city,
                  onTap: () => _useCity(city),
                ),
            ],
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
    this.filled = false,
    this.chevron = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool busy;

  /// The icon on a solid brand circle, for the main choice.
  final bool filled;

  /// A chevron at the end, for a choice that opens a page.
  final bool chevron;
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
          constraints: const BoxConstraints(minHeight: 64),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: fox.line)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: filled ? fox.primary : fox.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: filled ? fox.onPrimary : fox.primaryStrong,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.display(size: 15, color: fox.ink),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppTypography.body(size: 13, color: fox.muted),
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
                Icon(Icons.check_circle_rounded, size: 22, color: fox.primary)
              else if (chevron)
                Icon(Icons.chevron_right_rounded, color: fox.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A saved place as a small card: its icon, name and area. The dashed one
/// adds a place.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.dashed = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final radius = BorderRadius.circular(18);
    final body = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 22, color: dashed ? fox.ink : fox.primaryStrong),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(size: 14, color: fox.ink),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(size: 12, color: fox.muted),
              ),
            ],
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: 124,
        child: Material(
          color: fox.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: dashed ? BorderSide.none : BorderSide(color: fox.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: dashed
                ? CustomPaint(
                    painter: _DashedBorder(color: fox.lineStrong),
                    child: body,
                  )
                : body,
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(18),
        ).deflate(0.75),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
