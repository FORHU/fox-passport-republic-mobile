import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/domain/home_categories.dart';
import 'package:flutter_template/features/home/presentation/controllers/home_filter.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_shortcuts.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart'
    hide categoryLabel;
import 'package:flutter_template/shared/catalog/catalog_repository.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/categories/provider_categories.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The Home map (HANDOFF Phase 2, `FlowMap`, `FlowMapPin`): events near the
/// area as round photo pins. With a category chosen in Home's row (shared
/// with Home), the pins are that category's Foxers' listings instead, each
/// at its exact place (mobile#748). Tapping one selects it and shows its card;
/// the cards page side to side with the pins.
class HomeMapPage extends ConsumerStatefulWidget {
  const HomeMapPage({
    required this.onDetails,
    required this.onPlay,
    required this.unreadOf,
    super.key,
  });

  /// Opens the event's page (Details, and I'm in, which books from there),
  /// or a listing's.
  final ValueChanged<CatalogItem> onDetails;

  /// Plays a video about the event when there is one; the routes know the
  /// Republic's videos, Home doesn't.
  final ValueChanged<CatalogItem> onPlay;

  /// Unread notifications for the header's bell; the routes know the inbox.
  final int Function(WidgetRef ref) unreadOf;

  /// How many events the map asks for at once.
  static const limit = 50;

  @override
  ConsumerState<HomeMapPage> createState() => _HomeMapPageState();
}

class _HomeMapPageState extends ConsumerState<HomeMapPage> {
  static const ({double lat, double lng}) _manila = (
    lat: 14.5995,
    lng: 120.9842,
  );

  final _map = FoxMapController();
  var _pages = PageController(viewportFraction: 0.92);
  String? _selectedId;
  bool _locating = false;

  /// The category and pins the camera last framed, so it moves once per
  /// change rather than on every rebuild.
  String? _framed;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _select(List<CatalogItem> events, int index, {bool fromPin = false}) {
    final event = events[index];
    setState(() => _selectedId = event.id);
    unawaited(_map.moveTo(event.lat!, event.lng!));
    if (!fromPin) return;
    if (!_pages.hasClients) {
      // The cards aren't showing yet: open them on this pin's card.
      _pages.dispose();
      _pages = PageController(viewportFraction: 0.92, initialPage: index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  /// Frames the nearest pins (the list is nearest first), so a category
  /// whose Foxers are elsewhere does not leave an empty map.
  void _frame(List<CatalogItem> pins) {
    if (pins.isEmpty) return;
    final near = pins.take(homeMapFramed).toList();
    if (near.length == 1) {
      unawaited(_map.moveTo(near.first.lat!, near.first.lng!, zoom: 14));
      return;
    }
    unawaited(
      _map.fit(
        [for (final p in near) (lat: p.lat!, lng: p.lng!)],
        // Room for the header and row above, the buttons and card below.
        padding: const EdgeInsets.fromLTRB(48, 240, 48, 280),
        maxZoom: 15,
      ),
    );
  }

  Future<void> _locate() async {
    final l10n = context.l10n;
    setState(() => _locating = true);
    final found = await ref.read(deviceLocatorProvider).locate();
    if (!mounted) return;
    setState(() => _locating = false);
    if (!found.isOk) {
      showTopToast(context, l10n.areaLocationFailed);
      return;
    }
    unawaited(_map.moveTo(found.lat!, found.lng!, zoom: 14));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final area = ref.watch(areaFilterProvider);
    final source = ref.watch(areaProvider.select((a) => a.source));
    final unread = widget.unreadOf(ref);
    final category = ref.watch(homeCategoryProvider);
    // Another category: other pins, none chosen.
    ref.listen(homeCategoryProvider, (_, __) {
      setState(() => _selectedId = null);
    });
    final queries = homeMapQueries(category, city: area.city);
    final all = [for (final q in queries) ref.watch(catalogProvider(q))];
    final results = (
      hasValue: all.any((r) => r.hasValue),
      isLoading: all.any((r) => r.isLoading),
      hasError: all.isNotEmpty && all.every((r) => r.hasError),
    );
    final seen = <String>{};
    final from = area.hasPoint ? (lat: area.lat!, lng: area.lng!) : null;
    final events = homeMapPins(
      [
        for (final r in all)
          for (final e in r.value?.items ?? const <CatalogItem>[])
            if (e.hasPoint && seen.add('${e.kind.name}:${e.id}')) e,
      ],
      from: category == null ? null : from,
    );
    // Another category (or its pins arrived): show them, nearest first.
    final frame = '$category|${events.map((e) => e.id).join(',')}';
    if (results.hasValue && !results.isLoading && frame != _framed) {
      _framed = frame;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _frame(events);
      });
    }
    final selected = events.indexWhere((e) => e.id == _selectedId);
    final start = events.isNotEmpty
        ? (lat: events.first.lat!, lng: events.first.lng!)
        : area.hasPoint
            ? (lat: area.lat!, lng: area.lng!)
            : _manila;

    return Scaffold(
      backgroundColor: fox.mapLand,
      body: Stack(
        children: [
          Positioned.fill(
            child: FoxMap(
              controller: _map,
              centerLat: start.lat,
              centerLng: start.lng,
              pitch: 50,
              onTap: () => setState(() => _selectedId = null),
              markers: [
                for (final (i, e) in events.indexed)
                  FoxMapMarker(
                    lat: e.lat!,
                    lng: e.lng!,
                    width: 64,
                    height: 72,
                    anchor: Alignment.bottomCenter,
                    child: _Pin(
                      event: e,
                      selected: i == selected,
                      onTap: () => _select(events, i, fromPin: true),
                    ),
                  ),
              ],
            ),
          ),
          // The colour sits outside the SafeArea so it fills the status-bar
          // inset too; opaque, so the map never shows through above the header.
          ColoredBox(
            color: fox.ground,
            child: SafeArea(
              bottom: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: HomeHeader(
                      area: homeAreaLabel(l10n, area, source),
                      unread: unread,
                    ),
                  ),
                  const HomeShortcuts(),
                  const SizedBox(height: 8),
                  if (results.hasValue)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _CountChip(
                          label: category == null
                              ? l10n.homeMapCount(events.length)
                              : l10n.homeMapFoxers(events.length),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (results.isLoading && !results.hasValue)
            Center(child: CircularProgressIndicator(color: fox.primary)),
          if (results.hasError && !results.isLoading)
            Center(
              child: AppStateView(
                kind: AppStateKind.error,
                title: l10n.apiLoadFailed,
                actionLabel: l10n.retry,
                onAction: () {
                  for (final q in queries) {
                    ref.invalidate(catalogProvider(q));
                  }
                },
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Spacer(),
                          _ListPill(onTap: () => Navigator.of(context).pop()),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _locating
                                  ? SizedBox(
                                      width: 44,
                                      height: 44,
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: fox.primary,
                                        ),
                                      ),
                                    )
                                  : FoxIconButton(
                                      icon: Icons.my_location_rounded,
                                      tooltip: l10n.homeMapLocate,
                                      variant: FoxIconButtonVariant.floating,
                                      onPressed: _locate,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected >= 0) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 196,
                        child: PageView.builder(
                          controller: _pages,
                          itemCount: events.length,
                          onPageChanged: (i) => _select(events, i),
                          itemBuilder: (context, i) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _EventCard(
                              event: events[i],
                              position: l10n.homeMapPager(i + 1, events.length),
                              onDetails: () => widget.onDetails(events[i]),
                              onPlay: () => widget.onPlay(events[i]),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A round photo with a white ring and a small tail; bigger, with a
/// `primary` ring, when selected.
class _Pin extends StatelessWidget {
  const _Pin({
    required this.event,
    required this.selected,
    required this.onTap,
  });

  final CatalogItem event;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final size = selected ? 60.0 : 48.0;
    final ring = selected ? fox.primary : fox.surface;
    return Semantics(
      button: true,
      selected: selected,
      label: event.title,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: ring,
                shape: BoxShape.circle,
                boxShadow: AppEffects.floatShadow,
              ),
              child: ClipOval(
                child: PhotoBox(url: event.imageUrl, radius: size),
              ),
            ),
            CustomPaint(
              size: const Size(12, 7),
              painter: _TailPainter(ring),
            ),
          ],
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color;
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brPill,
        boxShadow: AppEffects.floatShadow,
      ),
      child: Text(
        label,
        style: AppTypography.body(
          size: 13,
          color: fox.ink,
          weight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// "List": back to the grid. The same ink pill as Home's Map button.
class _ListPill extends StatelessWidget {
  const _ListPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.brPill,
        boxShadow: AppEffects.floatShadow,
      ),
      child: Material(
        color: fox.ink,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.view_list_rounded, size: 18, color: fox.onMedia),
                const SizedBox(width: 8),
                Text(
                  context.l10n.homeMapList,
                  style: AppTypography.display(size: 14, color: fox.onMedia),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The selected event: "3 of 10", photo, category, title, where and when,
/// price, then Details and I'm in.
class _EventCard extends ConsumerWidget {
  const _EventCard({
    required this.event,
    required this.position,
    required this.onDetails,
    required this.onPlay,
  });

  final CatalogItem event;
  final String position;
  final VoidCallback onDetails;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final occasion = Occasion.fromName(event.category);
    // A listing says what it is: Venues, or its Provider category.
    final kindLabel = switch (event.kind) {
      CatalogKind.events => null,
      CatalogKind.venues => categoryLabel(l10n, 'venues'),
      _ => event.category == null ? null : categoryLabel(l10n, event.category!),
    };
    final price = catalogPriceLabel(
      l10n,
      event,
      locale: locale,
      formatter: ref.watch(moneyFormatterProvider),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppEffects.sheetShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(position),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                button: true,
                label: l10n.homeMapPlay(event.title),
                child: GestureDetector(
                  onTap: onPlay,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PhotoBox(
                        url: event.imageUrl,
                        width: 72,
                        height: 96,
                        radius: 12,
                      ),
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 32,
                        color: fox.onMedia,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (occasion != null || kindLabel != null)
                      Text(
                        kindLabel ?? occasionLabel(l10n, occasion!),
                        style: AppTypography.body(
                          size: 12,
                          color: fox.primaryText,
                          weight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(color: fox.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      catalogSubtitle(l10n, event, locale: locale),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                    if (price != null)
                      Text(
                        price,
                        style: AppTypography.display(size: 14, color: fox.ink),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: FoxButton(
                  label: l10n.homeMapDetails,
                  variant: FoxButtonVariant.secondary,
                  height: 40,
                  expand: true,
                  onPressed: onDetails,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FoxButton(
                  label: l10n.homeMapImIn,
                  height: 40,
                  expand: true,
                  onPressed: onDetails,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What the map asks for: events near [city] for All; for a category, the
/// listings of each API category behind it (venues near [city]; services and
/// gear wherever they are, each pinned at its own place).
List<CatalogQuery> homeMapQueries(String? category, {String? city}) {
  if (category == null) {
    return [
      CatalogQuery(CatalogKind.events, city: city, limit: HomeMapPage.limit),
    ];
  }
  return [
    for (final name in homeApiNames(category))
      if (name == 'venues')
        CatalogQuery(CatalogKind.venues, city: city, limit: HomeMapPage.limit)
      else
        CatalogQuery(
          providerKindFor(name),
          category: name,
          limit: HomeMapPage.limit,
        ),
  ];
}

/// How many of the nearest pins the camera frames.
const homeMapFramed = 8;

/// [pins] nearest [from] first; as they came when [from] is unknown.
List<CatalogItem> homeMapPins(
  List<CatalogItem> pins, {
  ({double lat, double lng})? from,
}) {
  if (from == null) return pins;
  double away(CatalogItem p) {
    // Flat-earth distance is enough to order pins.
    final dLat = p.lat! - from.lat;
    final dLng = (p.lng! - from.lng) * math.cos(from.lat * math.pi / 180);
    return dLat * dLat + dLng * dLng;
  }

  return [...pins]..sort((a, b) => away(a).compareTo(away(b)));
}
