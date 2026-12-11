import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/directions/data/directions_repository.dart';
import 'package:flutter_template/features/directions/domain/directions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/tickets/directions_link.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

/// How close counts as arrived.
const double arrivedWithinMeters = 50;

/// The route preview to a booking (HANDOFF `FlowDirections`): the map with the
/// route, a From/To card, and a sheet with Drive and Walk times, the arrival
/// time and Start. Start turns it into turn-by-turn (`FlowNavigating`): the
/// map follows the person heading-up, with the next turn on top and the time
/// left and End below, and shows the Arrived sheet (`FlowArrived`) once they
/// are there. There is no voice guidance.
class DirectionsPage extends ConsumerStatefulWidget {
  const DirectionsPage({required this.ticket, this.tileProvider, super.key});

  /// Must have coordinates (`hasPin`).
  final Ticket ticket;

  /// Where the map tiles come from; the network unless a test swaps it.
  final TileProvider? tileProvider;

  @override
  ConsumerState<DirectionsPage> createState() => _DirectionsPageState();
}

enum _Stage { locating, noLocation, ready }

class _DirectionsPageState extends ConsumerState<DirectionsPage> {
  final _map = MapController();
  _Stage _stage = _Stage.locating;
  LatLng? _me;
  TravelMode _mode = TravelMode.drive;
  final _routes = <TravelMode, TravelRoute?>{};
  var _loadingRoutes = false;
  StreamSubscription<LatLng>? _follow;
  var _arrived = false;

  /// While navigating: the next manoeuvre, how far things are, and whether
  /// the person is looking at the whole route instead of following.
  var _next = 0;
  NavProgress? _progress;
  var _overview = false;

  LatLng get _venue => LatLng(widget.ticket.lat!, widget.ticket.lng!);

  @override
  void initState() {
    super.initState();
    unawaited(_locate());
  }

  @override
  void dispose() {
    unawaited(_follow?.cancel());
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _stage = _Stage.locating);
    final result = await ref.read(deviceLocatorProvider).locate();
    if (!mounted) return;
    if (!result.isOk) {
      setState(() => _stage = _Stage.noLocation);
      return;
    }
    setState(() {
      _me = LatLng(result.lat!, result.lng!);
      _stage = _Stage.ready;
    });
    await _loadRoutes();
  }

  Future<void> _loadRoutes() async {
    final me = _me;
    if (me == null) return;
    setState(() => _loadingRoutes = true);
    final repo = ref.read(directionsRepositoryProvider);
    final found = await Future.wait([
      for (final mode in TravelMode.values) repo.route(me, _venue, mode),
    ]);
    if (!mounted) return;
    setState(() {
      for (final mode in TravelMode.values) {
        _routes[mode] = found[mode.index];
      }
      _loadingRoutes = false;
    });
    _fit();
  }

  /// Frames the whole route, or the venue alone.
  void _fit() {
    final points = _routes[_mode]?.points ?? [if (_me != null) _me!, _venue];
    if (points.length < 2) {
      _moveSafely(_venue, 15);
      return;
    }
    try {
      _map.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          // Room for the From/To card above and the sheet below.
          padding: const EdgeInsets.fromLTRB(48, 180, 48, 300),
          maxZoom: 17,
        ),
      );
    } on Object {
      // The map is not laid out yet; it opens framed on the venue.
    }
  }

  void _moveSafely(LatLng to, double zoom) {
    try {
      _map.move(to, zoom);
    } on Object {
      // The map is not laid out yet.
    }
  }

  void _rotateSafely(double degrees) {
    try {
      _map.rotate(degrees);
    } on Object {
      // The map is not laid out yet.
    }
  }

  /// Close in on the person, turned so the next manoeuvre is straight up.
  void _followCamera() {
    final me = _me;
    final route = _routes[_mode];
    if (me == null || route == null) return;
    final steps = _steps(route);
    final target = steps[_next.clamp(0, steps.length - 1)].location;
    final bearing = me == target ? 0.0 : const Distance().bearing(me, target);
    try {
      _map.moveAndRotate(me, 17, -bearing);
    } on Object {
      // The map is not laid out yet.
    }
  }

  void _showOverview() {
    setState(() => _overview = true);
    _rotateSafely(0);
    _fit();
  }

  void _recenterNav() {
    setState(() => _overview = false);
    _followCamera();
  }

  /// The route's manoeuvres, or leave-then-arrive when the provider gave
  /// none.
  List<RouteStep> _steps(TravelRoute route) => route.steps.isNotEmpty
      ? route.steps
      : [
          RouteStep(
            location: _me ?? _venue,
            distanceMeters: route.distanceMeters,
            type: 'depart',
          ),
          RouteStep(location: _venue, distanceMeters: 0, type: 'arrive'),
        ];

  void _toggleFollow() {
    final follow = _follow;
    if (follow != null) {
      unawaited(follow.cancel());
      setState(() {
        _follow = null;
        _progress = null;
      });
      _rotateSafely(0);
      _fit();
      return;
    }
    final route = _routes[_mode];
    final stream = ref.read(followPositionProvider)();
    setState(() {
      // Step 0 is leaving, so the first turn to make is step 1.
      _next = route != null && _steps(route).length > 1 ? 1 : 0;
      _overview = false;
      _follow = stream.listen(_onPosition, onError: (Object _) {});
    });
    // Navigate from where they are now, before the first new fix.
    final me = _me;
    if (me != null) _onPosition(me);
  }

  void _onPosition(LatLng position) {
    if (!mounted) return;
    final route = _routes[_mode];
    final progress =
        route == null ? null : navProgress(_steps(route), _next, position);
    setState(() {
      _me = position;
      if (progress != null) {
        _progress = progress;
        _next = progress.next;
      }
    });
    if (!_overview) _followCamera();
    if (!_arrived &&
        const Distance()(position, _venue) <= arrivedWithinMeters) {
      _arrived = true;
      unawaited(_follow?.cancel());
      setState(() {
        _follow = null;
        _progress = null;
      });
      _rotateSafely(0);
      unawaited(_showArrived());
    }
  }

  Future<void> _showArrived() async {
    final openPass = await showFoxSheet<bool>(
      context: context,
      builder: (context) => _ArrivedSheet(ticket: widget.ticket),
    );
    // The pass is on the booking this page was opened from.
    if ((openPass ?? false) && mounted) Navigator.of(context).pop();
  }

  Future<void> _openMaps() async {
    final opened = await openExternalDirections(widget.ticket);
    if (!opened && mounted) {
      showTopToast(context, context.l10n.comingSoonMap);
    }
  }

  static String _tileUrl(String token) =>
      'https://api.mapbox.com/styles/v1/mapbox/light-v11/tiles/256/'
      '{z}/{x}/{y}{r}?access_token=$token';

  static String _configuredToken() {
    try {
      return AppConfig.instance.mapboxToken.trim();
    } on Object {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final route = _routes[_mode];
    final token = _configuredToken();
    final me = _me;
    final progress = _progress;
    final steps = route == null ? const <RouteStep>[] : _steps(route);
    final navigating = _follow != null && progress != null && route != null;
    return Scaffold(
      backgroundColor: fox.mapLand,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _venue,
                initialZoom: 14,
                minZoom: 3,
                maxZoom: 18,
                backgroundColor: fox.mapLand,
              ),
              children: [
                if (token.isNotEmpty)
                  TileLayer(
                    urlTemplate: _tileUrl(token),
                    userAgentPackageName: 'com.example.flutter_template',
                    retinaMode: RetinaMode.isHighDensity(context),
                    tileProvider: widget.tileProvider,
                  ),
                if (route != null && route.points.length > 1)
                  PolylineLayer(
                    polylines: [
                      // A white casing under the line keeps it readable.
                      Polyline(
                        points: route.points,
                        strokeWidth: 9,
                        color: fox.surface,
                      ),
                      Polyline(
                        points: route.points,
                        strokeWidth: 5,
                        color: fox.primaryStrong,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _venue,
                      width: 160,
                      height: 64,
                      alignment: Alignment.topCenter,
                      child: _VenuePin(name: widget.ticket.eventName),
                    ),
                    if (me != null && navigating)
                      // Kept upright, so it points up the heading-up map.
                      Marker(
                        point: me,
                        width: 48,
                        height: 48,
                        rotate: true,
                        child: const _MeArrow(),
                      )
                    else if (me != null)
                      Marker(
                        point: me,
                        width: 22,
                        height: 22,
                        child: const _MeDot(),
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 6, 2),
                    child: Text(
                      '© Mapbox © OpenStreetMap',
                      style: AppTypography.body(size: 11, color: fox.muted),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (navigating)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _InstructionCard(
                  step: steps[progress.next],
                  then: progress.next + 1 < steps.length
                      ? steps[progress.next + 1]
                      : null,
                  toNextMeters: progress.toNextMeters,
                  place: widget.ticket.eventName,
                ),
              ),
            )
          else
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FoxIconButton(
                      icon: Icons.arrow_back,
                      tooltip:
                          MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                      variant: FoxIconButtonVariant.floating,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _FromToCard(to: widget.ticket.eventName)),
                  ],
                ),
              ),
            ),
          if (navigating)
            Align(
              alignment: Alignment.bottomCenter,
              child: _NavPanel(
                route: route,
                progress: progress,
                // The road they are on: the one the last manoeuvre turned
                // onto.
                street: steps[(progress.next - 1).clamp(0, steps.length - 1)]
                    .street,
                onOverview: _showOverview,
                onRecenter: _recenterNav,
                onEnd: _toggleFollow,
              ),
            )
          else
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomPanel(
                stage: _stage,
                mode: _mode,
                routes: _routes,
                loading: _loadingRoutes,
                following: _follow != null,
                startsAt: widget.ticket.startAt,
                onMode: (mode) {
                  setState(() => _mode = mode);
                  _fit();
                },
                onStart: _toggleFollow,
                onRetry: _me == null ? _locate : _loadRoutes,
                onOpenMaps: _openMaps,
                onRecenter: _follow != null && me != null
                    ? () => _moveSafely(me, 17)
                    : _fit,
              ),
            ),
        ],
      ),
    );
  }
}

/// "Your location" to the venue, in a floating card.
class _FromToCard extends StatelessWidget {
  const _FromToCard({required this.to});

  final String to;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    Widget row(Color dot, String text, {bool square = false}) => Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: dot,
                shape: square ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: square ? AppRadius.brXs : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(color: fox.ink),
              ),
            ),
          ],
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brTile,
        boxShadow: AppEffects.floatShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row(fox.location, context.l10n.directionsFrom),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: fox.line),
          ),
          row(fox.primaryStrong, to, square: true),
        ],
      ),
    );
  }
}

/// The sheet under the map: loading, no location or route, or the route.
class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.stage,
    required this.mode,
    required this.routes,
    required this.loading,
    required this.following,
    required this.startsAt,
    required this.onMode,
    required this.onStart,
    required this.onRetry,
    required this.onOpenMaps,
    required this.onRecenter,
  });

  final _Stage stage;
  final TravelMode mode;
  final Map<TravelMode, TravelRoute?> routes;
  final bool loading;
  final bool following;
  final DateTime startsAt;
  final ValueChanged<TravelMode> onMode;
  final VoidCallback onStart;
  final VoidCallback onRetry;
  final VoidCallback onOpenMaps;
  final VoidCallback onRecenter;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final route = routes[mode];
    final time = DateFormat.jm(Localizations.localeOf(context).toString());

    final Widget body;
    if (stage == _Stage.locating || (stage == _Stage.ready && loading)) {
      body = Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fox.primaryStrong,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            l10n.directionsLocating,
            style: AppTypography.body(color: fox.muted),
          ),
        ],
      );
    } else if (stage == _Stage.noLocation || route == null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            stage == _Stage.noLocation
                ? l10n.directionsNoLocation
                : l10n.directionsNoRoute,
            style: AppTypography.body(color: fox.ink),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FoxButton(
                  label: l10n.retry,
                  onPressed: onRetry,
                  variant: FoxButtonVariant.secondary,
                  expand: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FoxButton(
                  label: l10n.directionsOpenMaps,
                  onPressed: onOpenMaps,
                  expand: true,
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedControl(
            labels: [
              for (final m in TravelMode.values) _modeLabel(l10n, m, routes[m]),
            ],
            selected: mode.index,
            onChanged: (i) => onMode(TravelMode.values[i]),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.directionsArriveAt(
              time.format(DateTime.now().add(route.duration)),
            ),
            style: AppTypography.sectionTitle(color: fox.ink, size: 20),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatTravelTime(l10n, route.duration)} · '
                  '${formatTravelDistance(l10n, route.distanceMeters)}',
                  style: AppTypography.body(color: fox.muted),
                ),
              ),
              StatusChip(
                label: l10n.directionsStartsAt(time.format(startsAt)),
                colors: fox.statusPending,
              ),
            ],
          ),
          if (following) ...[
            const SizedBox(height: 10),
            Text(
              l10n.directionsFollowing,
              style: AppTypography.body(size: 12, color: fox.successText),
            ),
          ],
          const SizedBox(height: 14),
          FoxButton(
            label: following ? l10n.directionsEnd : l10n.directionsStart,
            icon: following ? Icons.stop_rounded : Icons.navigation_rounded,
            onPressed: onStart,
            variant: following
                ? FoxButtonVariant.secondary
                : FoxButtonVariant.primary,
            expand: true,
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (stage == _Stage.ready)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 16, 12),
            child: FoxIconButton(
              icon: Icons.my_location_rounded,
              tooltip: l10n.directionsRecenter,
              onPressed: onRecenter,
              variant: FoxIconButtonVariant.floating,
            ),
          ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: AppEffects.sheetShadow,
          ),
          child: body,
        ),
      ],
    );
  }

  static String _modeLabel(
    AppLocalizations l10n,
    TravelMode mode,
    TravelRoute? route,
  ) {
    final name =
        mode == TravelMode.drive ? l10n.directionsDrive : l10n.directionsWalk;
    return route == null
        ? name
        : '$name · ${formatTravelTime(l10n, route.duration)}';
  }
}

/// "12 min", or "1 h 5 min"; never under a minute.
String formatTravelTime(AppLocalizations l10n, Duration duration) {
  final minutes = (duration.inSeconds / 60).ceil();
  if (minutes < 1) return l10n.directionsMinutes(1);
  if (minutes < 60) return l10n.directionsMinutes(minutes);
  return l10n.directionsHoursMinutes(minutes ~/ 60, minutes % 60);
}

/// "850 m" under a kilometre, otherwise "2.4 km".
String formatTravelDistance(AppLocalizations l10n, double meters) {
  if (meters < 1000) return l10n.directionsMeters((meters / 10).round() * 10);
  return l10n.directionsKm((meters / 1000).toStringAsFixed(1));
}

/// The venue: a primary pin with its name in a pill above.
class _VenuePin extends StatelessWidget {
  const _VenuePin({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: AppRadius.brPill,
            boxShadow: AppEffects.floatShadow,
          ),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(size: 12, color: fox.ink),
          ),
        ),
        Icon(Icons.location_on, size: 32, color: fox.primaryStrong),
      ],
    );
  }
}

/// The person: a `location` dot on a white ring.
class _MeDot extends StatelessWidget {
  const _MeDot();

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.location,
        shape: BoxShape.circle,
        border: Border.all(color: fox.surface, width: 3),
        boxShadow: AppEffects.floatShadow,
      ),
    );
  }
}

/// "You're here" (HANDOFF `FlowArrived`). Pops true for Open pass.
class _ArrivedSheet extends StatelessWidget {
  const _ArrivedSheet({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.where_to_vote_rounded, size: 44, color: fox.primaryStrong),
          const SizedBox(height: 10),
          Text(
            l10n.directionsArrivedTitle,
            textAlign: TextAlign.center,
            style: AppTypography.sheetTitle(color: fox.ink, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.directionsArrivedBody(ticket.eventName),
            textAlign: TextAlign.center,
            style: AppTypography.body(color: fox.muted),
          ),
          const SizedBox(height: 18),
          FoxButton(
            label: l10n.directionsOpenPass,
            icon: Icons.qr_code_rounded,
            onPressed: () => Navigator.of(context).pop(true),
            expand: true,
          ),
          const SizedBox(height: 10),
          FoxButton(
            label: l10n.directionsDone,
            onPressed: () => Navigator.of(context).pop(false),
            variant: FoxButtonVariant.secondary,
            expand: true,
          ),
        ],
      ),
    );
  }
}

/// What a step says: the provider's words, or Head to / Arrive at [place].
String stepText(AppLocalizations l10n, RouteStep step, String place) {
  if (step.instruction.isNotEmpty) return step.instruction;
  return step.isArrival
      ? l10n.directionsNavArrive(place)
      : l10n.directionsNavHeadTo(place);
}

/// The arrow for a manoeuvre.
IconData turnIcon(RouteStep step) {
  if (step.isArrival) return Icons.flag_rounded;
  if (step.type.startsWith('roundabout') || step.type == 'rotary') {
    return Icons.roundabout_right;
  }
  return switch (step.modifier) {
    'uturn' => Icons.u_turn_left,
    'sharp right' => Icons.turn_sharp_right,
    'right' => Icons.turn_right,
    'slight right' => Icons.turn_slight_right,
    'sharp left' => Icons.turn_sharp_left,
    'left' => Icons.turn_left,
    'slight left' => Icons.turn_slight_left,
    _ => Icons.straight,
  };
}

/// The next turn (HANDOFF `FlowNavigating`): its arrow in a 56 tile, how far
/// it is and what to do, then a darker strip with the turn after it.
class _InstructionCard extends StatelessWidget {
  const _InstructionCard({
    required this.step,
    required this.then,
    required this.toNextMeters,
    required this.place,
  });

  final RouteStep step;
  final RouteStep? then;
  final double toNextMeters;
  final String place;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final after = then;
    final afterText = after == null ? null : stepText(l10n, after, place);
    return Semantics(
      liveRegion: true,
      child: InkCard(
        padding: EdgeInsets.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: fox.primaryStrong,
                      borderRadius: AppRadius.brTile,
                    ),
                    child: Icon(turnIcon(step), size: 32, color: fox.onPrimary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatTravelDistance(l10n, toNextMeters),
                          style: AppTypography.bigNumber(color: fox.onMedia),
                        ),
                        Text(
                          stepText(l10n, step, place),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 15,
                            weight: FontWeight.w600,
                            color: fox.onMedia,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (after != null && afterText != null)
              Container(
                width: double.infinity,
                color: fox.mediaBg,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(turnIcon(after), size: 18, color: fox.inkCardMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.directionsNavThen(
                          '${afterText[0].toLowerCase()}'
                          '${afterText.substring(1)}',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 13,
                          color: fox.inkCardMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Under the map while navigating: the street chip and Re-center, then the
/// time left, distance and arrival, Route overview and End.
class _NavPanel extends StatelessWidget {
  const _NavPanel({
    required this.route,
    required this.progress,
    required this.street,
    required this.onOverview,
    required this.onRecenter,
    required this.onEnd,
  });

  final TravelRoute route;
  final NavProgress progress;
  final String street;
  final VoidCallback onOverview;
  final VoidCallback onRecenter;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final time = DateFormat.jm(Localizations.localeOf(context).toString());
    // The route's own pace, over what is left of it.
    final share = route.distanceMeters <= 0
        ? 1.0
        : (progress.remainingMeters / route.distanceMeters).clamp(0.0, 1.0);
    final left = route.duration * share;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: street.isEmpty
                      ? const SizedBox.shrink()
                      : Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: fox.surface,
                            borderRadius: AppRadius.brPill,
                            boxShadow: AppEffects.floatShadow,
                          ),
                          child: Text(
                            street,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 13,
                              weight: FontWeight.w600,
                              color: fox.ink,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              FoxIconButton(
                icon: Icons.my_location_rounded,
                tooltip: l10n.directionsRecenter,
                onPressed: onRecenter,
                variant: FoxIconButtonVariant.floating,
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            14 + MediaQuery.paddingOf(context).bottom,
          ),
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: AppEffects.sheetShadow,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatTravelTime(l10n, left),
                      style: AppTypography.sectionTitle(
                        color: fox.successText,
                        size: 22,
                      ),
                    ),
                    Text(
                      l10n.directionsNavLeft(
                        formatTravelDistance(l10n, progress.remainingMeters),
                        time.format(DateTime.now().add(left)),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 13, color: fox.muted),
                    ),
                  ],
                ),
              ),
              FoxIconButton(
                icon: Icons.alt_route_rounded,
                tooltip: l10n.directionsNavOverview,
                onPressed: onOverview,
              ),
              const SizedBox(width: 10),
              FoxButton(
                label: l10n.directionsEnd,
                onPressed: onEnd,
                variant: FoxButtonVariant.danger,
                height: 44,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The person while navigating: an arrow in a soft `location` halo.
class _MeArrow extends StatelessWidget {
  const _MeArrow();

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fox.location.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: fox.location,
            shape: BoxShape.circle,
            border: Border.all(color: fox.surface, width: 3),
            boxShadow: AppEffects.floatShadow,
          ),
          child: Icon(Icons.navigation_rounded, size: 16, color: fox.surface),
        ),
      ),
    );
  }
}
