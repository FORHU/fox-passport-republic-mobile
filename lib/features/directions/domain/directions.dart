import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// How the person travels. Mapbox has no public transit, so there is no
/// Commute mode (HANDOFF `FlowDirections`).
enum TravelMode { drive, walk }

/// One manoeuvre of a route: where it happens, what to do there, and how far
/// the road runs from it to the next one.
@immutable
class RouteStep {
  const RouteStep({
    required this.location,
    required this.distanceMeters,
    this.instruction = '',
    this.street = '',
    this.type = '',
    this.modifier = '',
  });

  /// Where the manoeuvre is.
  final LatLng location;

  /// From this manoeuvre to the next.
  final double distanceMeters;

  /// "Turn right onto Meralco Avenue"; empty when the provider gave none.
  final String instruction;

  /// The road this step follows; empty when it has no name.
  final String street;

  /// Mapbox's manoeuvre type (`depart`, `turn`, `arrive`, …) and modifier
  /// (`left`, `slight right`, `uturn`, …), for the turn icon.
  final String type;
  final String modifier;

  bool get isArrival => type == 'arrive';
}

/// One route from the person to the venue.
class TravelRoute {
  const TravelRoute({
    required this.distanceMeters,
    required this.duration,
    required this.points,
    this.steps = const [],
  });

  final double distanceMeters;
  final Duration duration;

  /// The line to draw, from the start to the venue.
  final List<LatLng> points;

  /// The manoeuvres in order, from leaving to arriving; may be empty.
  final List<RouteStep> steps;
}

/// Finds a route between two points. Returns null when there is none, or the
/// service cannot be reached.
abstract class DirectionsRepository {
  Future<TravelRoute?> route(LatLng from, LatLng to, TravelMode mode);
}

/// Where someone is along a route's steps while navigating.
@immutable
class NavProgress {
  const NavProgress({
    required this.next,
    required this.toNextMeters,
    required this.remainingMeters,
  });

  /// The index of the next manoeuvre to make.
  final int next;

  /// Straight-line distance to it.
  final double toNextMeters;

  /// To it, then along the rest of the route.
  final double remainingMeters;
}

/// How close to a manoeuvre counts as having made it.
const double stepReachedWithinMeters = 25;

/// Moves [next] on past every manoeuvre [at] has reached, looking up to two
/// ahead so a missed GPS fix does not stall it, and measures what is left.
/// Never moves past the last step (the arrival).
NavProgress navProgress(List<RouteStep> steps, int next, LatLng at) {
  assert(steps.isNotEmpty, 'a route to navigate has at least one step');
  const distance = Distance();
  final from = next.clamp(0, steps.length - 1);
  var upcoming = from;
  for (var i = from; i < steps.length - 1 && i <= from + 2; i++) {
    if (distance(at, steps[i].location) <= stepReachedWithinMeters) {
      upcoming = i + 1;
    }
  }
  final toNext = distance(at, steps[upcoming].location);
  var remaining = toNext;
  for (var i = upcoming; i < steps.length; i++) {
    remaining += steps[i].distanceMeters;
  }
  return NavProgress(
    next: upcoming,
    toNextMeters: toNext,
    remainingMeters: remaining,
  );
}
