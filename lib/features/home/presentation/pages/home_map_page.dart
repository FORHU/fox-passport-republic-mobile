import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/data/home_map_photos.dart';
import 'package:flutter_template/features/home/data/home_map_repository.dart';
import 'package:flutter_template/features/home/domain/home_categories.dart';
import 'package:flutter_template/features/home/domain/home_map_pin.dart';
import 'package:flutter_template/features/home/presentation/controllers/home_filter.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_map_painters.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_shortcuts.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_labels.dart'
    hide categoryLabel;
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_map/fox_map.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// The Home map (HANDOFF Phase 2, `FlowMap`, `FlowMapPin`): what is around
/// the person, nearest first (mobile#748). All shows events, venues and
/// Foxers together; a category in Home's row (shared with Home) shows that
/// category's Foxers, each at its own place. The nearest one's card shows
/// from the start; the cards page side to side with the pins.
class HomeMapPage extends ConsumerStatefulWidget {
  const HomeMapPage({
    required this.onDetails,
    required this.onPlay,
    required this.unreadOf,
    this.onProvider,
    super.key,
  });

  /// I'm in: the event's page, the venue's, or a Provider's listing's
  /// booking. Details too, except on a Provider's pin.
  final ValueChanged<CatalogItem> onDetails;

  /// Details on a Provider's pin: their profile, by user id. Without it, or
  /// without the id, Details does what I'm in does.
  final ValueChanged<String>? onProvider;

  /// Plays the video with this post id; the routes know the Republic's
  /// videos, Home doesn't.
  final ValueChanged<String> onPlay;

  /// Unread notifications for the header's bell; the routes know the inbox.
  final int Function(WidgetRef ref) unreadOf;

  @override
  ConsumerState<HomeMapPage> createState() => _HomeMapPageState();
}

class _HomeMapPageState extends ConsumerState<HomeMapPage> {
  static const HomeMapPoint _manila = (lat: 14.5995, lng: 120.9842);

  /// How far, in km, the map must move before "Search this area" shows.
  static const _searchAfterKm = 2.0;

  final _map = FoxMapController();
  final _pages = PageController(viewportFraction: 0.92);
  late final AppLifecycleListener _life;

  /// The selected pin, as `kind:id`; the nearest when none is chosen.
  String? _selectedKey;
  bool _locating = false;

  /// Where the phone is, once found: a pin of its own, and the place the
  /// pins are found, ordered and measured from.
  HomeMapPoint? _me;

  /// Why the phone's place is unknown, when the person can fix it.
  LocateOutcome? _blocked;
  bool _bannerClosed = false;

  /// The middle of the map when the person last asked to search there.
  HomeMapPoint? _searchAt;

  /// The person picked another area: its pins, not the phone's.
  bool _preferArea = false;

  /// The camera's centre now, and where it settled after the app last moved
  /// it; far enough apart, the person has moved the map.
  HomeMapPoint? _center;
  HomeMapPoint? _anchor;
  bool _moving = false;

  /// The pins the camera last framed, so it moves once per change.
  String? _framed;

  /// The last pins shown, kept while the next ones load (same category).
  ({String? category, List<HomeMapPin> pins})? _last;

  /// The camera's zoom: pins cluster when it is high above the ground.
  double _zoom = 12;

  /// Pins' photos, by URL, for the pins the native map draws itself.
  final _photos = <String, ui.Image>{};
  final _photosAsked = <String>{};

  @override
  void initState() {
    super.initState();
    // The nearest Foxers are the first thing shown, so the map asks where
    // the phone is as it opens. Without it the area is used.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_findMe()));
    // Back from Settings with location on: look again, without asking.
    _life = AppLifecycleListener(
      onResume: () {
        if (_blocked != null) unawaited(_findMe(prompt: false));
      },
    );
  }

  @override
  void dispose() {
    _life.dispose();
    _pages.dispose();
    for (final photo in _photos.values) {
      photo.dispose();
    }
    super.dispose();
  }

  Future<void> _findMe({bool prompt = true}) async {
    final found = await ref.read(deviceLocatorProvider).locate(prompt: prompt);
    if (!mounted) return;
    setState(() => _found(found));
  }

  void _found(LocateResult found) {
    if (found.isOk) {
      _me = (lat: found.lat!, lng: found.lng!);
      _blocked = null;
    } else if (found.outcome == LocateOutcome.denied ||
        found.outcome == LocateOutcome.serviceOff) {
      _blocked = found.outcome;
    }
  }

  Future<void> _locate() async {
    final l10n = context.l10n;
    setState(() => _locating = true);
    final found = await ref.read(deviceLocatorProvider).locate();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _found(found);
      if (found.isOk) {
        // Back to the pins around the phone.
        _searchAt = null;
        _preferArea = false;
      } else {
        _bannerClosed = false;
      }
    });
    if (found.isOk) {
      _move(() => _map.moveTo(found.lat!, found.lng!, zoom: 14));
    } else if (_blocked == null) {
      showTopToast(context, l10n.areaLocationFailed);
    }
  }

  /// Loads the pins' photos for the drawings the native map shows; the
  /// flat map (tests, no token) lays photo widgets instead. Each URL is
  /// asked for once; one that fails may be asked again with the next pins.
  void _loadPhotos(List<HomeMapPin> pins) {
    if (!FoxMap.nativeSupported) return;
    final load = ref.read(homeMapPhotoLoaderProvider);
    for (final pin in pins) {
      final url = pin.item.imageUrl;
      if (url == null || url.isEmpty || !_photosAsked.add(url)) continue;
      load(url).then((image) {
        if (image == null) {
          _photosAsked.remove(url);
          return;
        }
        if (!mounted) {
          image.dispose();
          return;
        }
        setState(() => _photos[url] = image);
      }).ignore();
    }
  }

  void _onZoom(double zoom) {
    if (zoom != _zoom) setState(() => _zoom = zoom);
  }

  /// Opens a cluster: frames its pins close enough that they come apart.
  void _openCluster(List<HomeMapPin> pins, List<int> members) {
    _move(
      () => _map.fit(
        [for (final i in members) pins[i].at],
        padding: const EdgeInsets.fromLTRB(64, 200, 64, 300),
        maxZoom: homeMapClusterUntil + 1,
      ),
    );
  }

  /// The pins as markers the map keeps on their spots: a photo pin for one
  /// place (with a count when several share it), a bubble for a cluster.
  /// The one holding the chosen pin comes last, so it draws on top.
  List<FoxMapMarker> _pinMarkers(
    List<HomeMapPin> pins,
    int selected,
    HomeMapPinColors colors,
    AppLocalizations l10n,
  ) {
    final rest = <FoxMapMarker>[];
    FoxMapMarker? chosen;
    for (final members in homeMapClusters(pins, _zoom)) {
      final has = members.contains(selected);
      final FoxMapMarker marker;
      if (members.length == 1 || homeMapSameSpot(pins, members)) {
        final shown = pins[has ? selected : members.first];
        final photo = _photos[shown.item.imageUrl];
        void tap() {
          // A spot with several: each tap shows the next.
          final at = members.indexOf(selected);
          final next =
              at < 0 ? members.first : members[(at + 1) % members.length];
          _select(pins, next, fromPin: true);
        }

        marker = FoxMapMarker.sticky(
          lat: shown.at.lat,
          lng: shown.at.lng,
          width: homeMapPinSize.width,
          height: homeMapPinSize.height,
          anchor: Alignment.bottomCenter,
          id: 'pin:${_keyOf(shown)}:$has:${members.length}:${photo != null}',
          painter: HomeMapPinPainter(
            colors: colors,
            kindIcon: homeMapKindIcon(shown.item.kind),
            selected: has,
            hasReel: shown.reelPostId != null,
            count: members.length,
            photo: photo,
          ),
          onTap: tap,
          child: _Pin(
            pin: shown,
            count: members.length,
            selected: has,
            onTap: tap,
          ),
        );
      } else {
        final at = homeMapCentre(pins, members);
        void tap() => _openCluster(pins, members);
        final keys = members.map((i) => _keyOf(pins[i])).join(',');
        marker = FoxMapMarker.sticky(
          lat: at.lat,
          lng: at.lng,
          width: homeMapClusterSize.width,
          height: homeMapClusterSize.height,
          id: 'cluster:${keys.hashCode}:$has',
          painter: HomeMapClusterPainter(
            colors: colors,
            count: members.length,
            selected: has,
          ),
          onTap: tap,
          child: _ClusterPin(
            count: members.length,
            selected: has,
            label: l10n.homeMapCluster(members.length),
            onTap: tap,
          ),
        );
      }
      if (has) {
        chosen = marker;
      } else {
        rest.add(marker);
      }
    }
    return [...rest, if (chosen != null) chosen];
  }

  /// The app moves the camera: where it settles is the new resting place.
  void _move(Future<void> Function() move) {
    _moving = true;
    unawaited(move());
  }

  void _onIdle(HomeMapPoint at) {
    setState(() {
      _center = at;
      if (_moving || _anchor == null) {
        _anchor = at;
        _moving = false;
      }
    });
  }

  void _searchHere() {
    final at = _center;
    if (at == null) return;
    setState(() {
      _searchAt = at;
      _anchor = at;
      _selectedKey = null;
    });
  }

  void _select(List<HomeMapPin> pins, int index, {bool fromPin = false}) {
    final pin = pins[index];
    setState(() => _selectedKey = _keyOf(pin));
    _move(() => _map.moveTo(pin.at.lat, pin.at.lng));
    if (fromPin && _pages.hasClients) {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  /// Frames the nearest pins, with the phone when they are found around
  /// it, so the first view is what is close.
  void _frame(List<HomeMapPin> pins, {HomeMapPoint? me}) {
    final points = homeMapFrame(pins, me: me);
    if (points.isEmpty) return;
    if (points.length == 1) {
      _move(() => _map.moveTo(points.first.lat, points.first.lng, zoom: 14));
      return;
    }
    _move(
      () => _map.fit(
        points,
        // Room for the row and chip above, the buttons and card below.
        padding: const EdgeInsets.fromLTRB(48, 200, 48, 300),
        maxZoom: 15,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final area = ref.watch(areaFilterProvider);
    final source = ref.watch(areaProvider.select((a) => a.source));
    final category = ref.watch(homeCategoryProvider);
    ref.listen(homeCategoryProvider, (_, __) {
      setState(() => _selectedKey = null);
    });
    // Another area picked in the header, away from the phone: its pins.
    ref.listen(areaFilterProvider, (before, after) {
      final me = _me;
      if (me == null || !after.hasPoint || before == after) return;
      if (homeMapKm(me, (lat: after.lat!, lng: after.lng!)) > 5) {
        setState(() {
          _preferArea = true;
          _searchAt = null;
        });
      }
    });

    final areaPoint = area.hasPoint ? (lat: area.lat!, lng: area.lng!) : null;
    final aroundMe = _searchAt == null && !_preferArea && _me != null;
    final from =
        _searchAt ?? (aroundMe ? _me : null) ?? areaPoint ?? _me ?? _manila;
    final query = HomeMapQuery(
      at: from,
      categories: category == null ? const [] : homeApiNames(category),
    );
    final result = ref.watch(homeMapPinsProvider(query));
    if (result.value case final value?) {
      _last = (category: category, pins: value);
    }
    final kept = _last?.category == category ? _last?.pins : null;
    final pins = result.value ?? kept ?? const <HomeMapPin>[];
    final shown = result.hasValue || kept != null;

    // New pins: frame them, and start again from the nearest card.
    final frame = '$category|$from|${pins.map(_keyOf).join(',')}';
    if (result.hasValue && frame != _framed) {
      _framed = frame;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_searchAt == null) _frame(pins, me: aroundMe ? _me : null);
        if (_pages.hasClients && pins.isNotEmpty) _pages.jumpToPage(0);
        _loadPhotos(pins);
      });
    }

    var selected = pins.indexWhere((p) => _keyOf(p) == _selectedKey);
    if (selected < 0 && pins.isNotEmpty) selected = 0;
    final colors = HomeMapPinColors(
      ring: fox.surface,
      selectedRing: fox.primary,
      ink: fox.ink,
      onMedia: fox.onMedia,
      primary: fox.primary,
      placeholder: AppColors.surfaceRaised,
      muted: fox.muted,
    );
    final start = _me ?? (pins.isNotEmpty ? pins.first.at : from);

    final near = aroundMe &&
        pins.isNotEmpty &&
        homeMapKm(_me!, pins.first.at) <= homeMapNearKm;
    final count = category == null
        ? (near
            ? l10n.homeMapNearYou(pins.length)
            : l10n.homeMapInArea(pins.length))
        : (near
            ? l10n.homeMapFoxers(pins.length)
            : l10n.homeMapFoxersInArea(pins.length));
    final moved = _center != null &&
        _anchor != null &&
        homeMapKm(_center!, _anchor!) > _searchAfterKm;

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
              onIdle: _onIdle,
              onZoom: _onZoom,
              markers: [
                if (_me case final me?)
                  FoxMapMarker.sticky(
                    lat: me.lat,
                    lng: me.lng,
                    width: 44,
                    height: 44,
                    id: 'me',
                    painter: _MePainter(
                      dot: fox.location,
                      ring: fox.surface,
                    ),
                    child: _MePin(label: l10n.homeMapYou),
                  ),
                ..._pinMarkers(pins, selected, colors, l10n),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The colour fills the status-bar inset too; opaque, so the
                // map never shows through behind the clock.
                ColoredBox(
                  key: const Key('home-map-top'),
                  color: fox.ground,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                      child: HomeHeader(
                        area: homeAreaLabel(l10n, area, source),
                        unread: widget.unreadOf(ref),
                      ),
                    ),
                  ),
                ),
                if (shown) Center(child: _CountChip(label: count)),
                if (moved)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _SearchAreaPill(onTap: _searchHere),
                    ),
                  ),
                if (_blocked case final blocked? when !_bannerClosed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _LocationBanner(
                      onSettings: () => unawaited(
                        ref.read(locationSettingsOpenerProvider)(blocked),
                      ),
                      onClose: () => setState(() => _bannerClosed = true),
                    ),
                  ),
              ],
            ),
          ),
          if (result.isLoading && !shown)
            Center(child: CircularProgressIndicator(color: fox.primary)),
          if (result.hasError && !result.isLoading && !shown)
            Center(
              child: AppStateView(
                kind: AppStateKind.error,
                title: l10n.apiLoadFailed,
                actionLabel: l10n.retry,
                onAction: () => ref.invalidate(homeMapPinsProvider(query)),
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
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _CategoryPill(
                                category: category,
                                onTap: () => unawaited(
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    showDragHandle: true,
                                    backgroundColor: fox.surface,
                                    builder: (_) =>
                                        const HomeMoreSheet(withTop: true),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _ListPill(onTap: () => Navigator.of(context).pop()),
                          const SizedBox(width: 8),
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
                    if (pins.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: homeMapCardHeight(
                          MediaQuery.textScalerOf(context),
                        ),
                        child: PageView.builder(
                          controller: _pages,
                          itemCount: pins.length,
                          onPageChanged: (i) => _select(pins, i),
                          itemBuilder: (context, i) {
                            final pin = pins[i];
                            final me = _me;
                            final reel = pin.reelPostId;
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: _PinCard(
                                pin: pin,
                                position: l10n.homeMapPager(i + 1, pins.length),
                                away: me == null
                                    ? null
                                    : l10n.homeMapAway(
                                        homeMapDistance(
                                          l10n,
                                          homeMapKm(me, pin.at),
                                          locale: locale,
                                        ),
                                      ),
                                onDetails: () {
                                  final owner = pin.ownerId;
                                  final open = widget.onProvider;
                                  if (pin.isProvider &&
                                      owner != null &&
                                      open != null) {
                                    open(owner);
                                  } else {
                                    widget.onDetails(pin.item);
                                  }
                                },
                                onImIn: () => widget.onDetails(pin.item),
                                onPlay: reel == null
                                    ? null
                                    : () => widget.onPlay(reel),
                              ),
                            );
                          },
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

String _keyOf(HomeMapPin pin) => '${pin.item.kind.name}:${pin.item.id}';

/// Where the phone is: a dot in the location colour with a soft halo.
class _MePin extends StatelessWidget {
  const _MePin({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      label: label,
      child: Center(
        key: const Key('home-map-me'),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fox.location.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: fox.location,
              shape: BoxShape.circle,
              border: Border.all(color: fox.surface, width: 3),
              boxShadow: AppEffects.floatShadow,
            ),
          ),
        ),
      ),
    );
  }
}

/// The phone's dot as the native map draws it: a halo, then the dot.
class _MePainter extends CustomPainter {
  const _MePainter({required this.dot, required this.ring});

  final Color dot;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas
      ..drawCircle(c, 20, Paint()..color = dot.withValues(alpha: 0.2))
      ..drawCircle(c, 9, Paint()..color = ring)
      ..drawCircle(c, 6, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_MePainter old) => old.dot != dot || old.ring != ring;
}

/// A cluster on the flat map: a bubble with how many pins it holds.
class _ClusterPin extends StatelessWidget {
  const _ClusterPin({
    required this.count,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Center(
          child: Container(
            key: const Key('home-map-cluster'),
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fox.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? fox.ink : fox.surface,
                width: 3,
              ),
              boxShadow: AppEffects.floatShadow,
            ),
            child: ExcludeSemantics(
              child: Text(
                '$count',
                style: AppTypography.body(
                  size: 15,
                  color: fox.onMedia,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What a pin is, in a small badge: an event, a venue or a Foxer.
IconData homeMapKindIcon(CatalogKind kind) => switch (kind) {
      CatalogKind.events => Icons.celebration_rounded,
      CatalogKind.venues => Icons.storefront_rounded,
      _ => Icons.person_rounded,
    };

/// A round photo with a white ring and a small tail; bigger, with a
/// `primary` ring, when selected. Badges: what it is (bottom right), a
/// video (top left), and how many share the spot (top right).
class _Pin extends StatelessWidget {
  const _Pin({
    required this.pin,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final HomeMapPin pin;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final size = selected ? 60.0 : 48.0;
    final ring = selected ? fox.primary : fox.surface;
    final title = pin.item.title;
    return Semantics(
      button: true,
      selected: selected,
      label: count > 1 ? l10n.homeMapPinGroup(title, count - 1) : title,
      hint: pin.reelPostId == null ? null : l10n.homeMapHasVideo,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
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
                    child: PhotoBox(url: pin.item.imageUrl, radius: size),
                  ),
                ),
                Positioned(
                  right: -4,
                  bottom: -2,
                  child: _Badge(
                    key: Key('home-map-kind-${pin.item.kind.name}'),
                    color: fox.surface,
                    child: Icon(
                      homeMapKindIcon(pin.item.kind),
                      size: 11,
                      color: fox.ink,
                    ),
                  ),
                ),
                if (pin.reelPostId != null)
                  Positioned(
                    left: -4,
                    top: -2,
                    child: _Badge(
                      key: const Key('home-map-reel'),
                      color: fox.primary,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 12,
                        color: fox.onMedia,
                      ),
                    ),
                  ),
                if (count > 1)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: _Badge(
                      key: const Key('home-map-count'),
                      color: fox.ink,
                      wide: true,
                      child: Text(
                        '$count',
                        style: AppTypography.body(
                          size: 11,
                          color: fox.onMedia,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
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

class _Badge extends StatelessWidget {
  const _Badge({
    required this.color,
    required this.child,
    this.wide = false,
    super.key,
  });

  final Color color;
  final Widget child;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: _box(context),
    );
  }

  Widget _box(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: EdgeInsets.symmetric(horizontal: wide ? 5 : 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: context.fox.surface, width: 1.5),
        boxShadow: AppEffects.floatShadow,
      ),
      child: child,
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

/// "12 near you": how many pins, and whether they are close.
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

/// The map's category choice: what is shown now; tapping opens every
/// category (All, the row's, and the rest under their headings).
class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.category, required this.onTap});

  final String? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final id = category;
    return Tooltip(
      message: l10n.homeMapCategory,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brPill,
          boxShadow: AppEffects.floatShadow,
        ),
        child: Material(
          key: const Key('home-map-category'),
          color: fox.surface,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    id == null ? Icons.grid_view_rounded : homeCategoryIcon(id),
                    size: 18,
                    color: fox.ink,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      id == null
                          ? l10n.homeCategoryAll
                          : homeCategoryLabel(l10n, id),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(size: 14, color: fox.ink),
                    ),
                  ),
                  Icon(Icons.expand_less_rounded, size: 18, color: fox.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Search this area": after the person moves the map, its pins.
class _SearchAreaPill extends StatelessWidget {
  const _SearchAreaPill({required this.onTap});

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
        key: const Key('home-map-search-area'),
        color: fox.ink,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_rounded, size: 16, color: fox.onMedia),
                const SizedBox(width: 6),
                Text(
                  context.l10n.homeMapSearchArea,
                  style: AppTypography.display(size: 13, color: fox.onMedia),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Location is off or not allowed: say what it gives, and where to turn it on.
class _LocationBanner extends StatelessWidget {
  const _LocationBanner({required this.onSettings, required this.onClose});

  final VoidCallback onSettings;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Container(
      key: const Key('home-map-location-banner'),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppEffects.floatShadow,
      ),
      child: Row(
        children: [
          Icon(Icons.location_off_rounded, size: 20, color: fox.location),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.homeMapLocationOff,
              style: AppTypography.body(size: 13, color: fox.ink),
            ),
          ),
          TextButton(
            onPressed: onSettings,
            child: Text(
              l10n.homeMapLocationSettings,
              style: AppTypography.body(
                size: 13,
                color: fox.primaryText,
                weight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.homeMapLocationDismiss,
            icon: Icon(Icons.close_rounded, size: 18, color: fox.muted),
            onPressed: onClose,
          ),
        ],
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

/// A pin's card: "3 of 10 · 1.2 km away", photo (with Play when it has a
/// video), what it is, title, where, price, then Details and I'm in.
class _PinCard extends ConsumerWidget {
  const _PinCard({
    required this.pin,
    required this.position,
    required this.onDetails,
    required this.onImIn,
    this.away,
    this.onPlay,
  });

  final HomeMapPin pin;
  final String position;
  final String? away;

  /// What it is: a Provider's profile, or the event's or venue's page.
  final VoidCallback onDetails;

  /// Book or join it.
  final VoidCallback onImIn;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final item = pin.item;
    final occasion = Occasion.fromName(item.category);
    // A listing says what it is: Venues, or who the Provider is and what
    // they do ("Derek Perez · Catering").
    final category =
        item.category == null ? null : categoryLabel(l10n, item.category!);
    final provider = item.host?.trim();
    final kindLabel = switch (item.kind) {
      CatalogKind.events => null,
      CatalogKind.venues => categoryLabel(l10n, 'venues'),
      _ => [
          if (provider != null && provider.isNotEmpty) provider,
          if (category != null) category,
        ].join(' · '),
    };
    final kindLine = kindLabel == null || kindLabel.isEmpty ? null : kindLabel;
    final price = catalogPriceLabel(
      l10n,
      item,
      locale: locale,
      formatter: ref.watch(moneyFormatterProvider),
    );
    final photo = PhotoBox(
      url: item.imageUrl,
      width: 72,
      height: 96,
      radius: 12,
    );
    final play = onPlay;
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
          EyebrowLabel(away == null ? position : '$position · $away'),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (play == null)
                photo
              else
                Semantics(
                  button: true,
                  label: l10n.homeMapPlay(item.title),
                  child: GestureDetector(
                    key: const Key('home-map-play'),
                    onTap: play,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        photo,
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
                    if (occasion != null || kindLine != null)
                      Text(
                        kindLine ?? occasionLabel(l10n, occasion!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          color: fox.primaryText,
                          weight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(color: fox.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      catalogSubtitle(l10n, item, locale: locale),
                      maxLines: 1,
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
                  onPressed: onImIn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The card's height: room for its words at the phone's text size, which
/// may be larger than standard (about 140 of its 204 points are text).
double homeMapCardHeight(TextScaler scaler) =>
    204 + math.max(0, scaler.scale(140) - 140);

/// How many of the nearest pins the camera frames.
const homeMapFramed = 8;

/// What the camera frames: the [homeMapFramed] nearest [pins] (already
/// nearest first) and, when known, the phone ([me]), so the first view is
/// what is around the person.
List<HomeMapPoint> homeMapFrame(List<HomeMapPin> pins, {HomeMapPoint? me}) => [
      if (me != null) me,
      for (final p in pins.take(homeMapFramed)) p.at,
    ];

/// "350 m" under a kilometre (to 50 m), "1.2 km" under ten, then "12 km".
String homeMapDistance(AppLocalizations l10n, double km, {String? locale}) {
  if (km < 0.975) {
    return l10n.homeMapMeters(math.max(50, (km * 20).round() * 50));
  }
  final format = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = km < 10 ? 1 : 0;
  return l10n.homeMapKilometers(format.format(km));
}
