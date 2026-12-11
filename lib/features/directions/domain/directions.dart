import 'package:latlong2/latlong.dart';

/// How the person travels. Mapbox has no public transit, so there is no
/// Commute mode (HANDOFF `FlowDirections`).
enum TravelMode { drive, walk }

/// One route from the person to the venue.
class TravelRoute {
  const TravelRoute({
    required this.distanceMeters,
    required this.duration,
    required this.points,
  });

  final double distanceMeters;
  final Duration duration;

  /// The line to draw, from the start to the venue.
  final List<LatLng> points;
}

/// Finds a route between two points. Returns null when there is none, or the
/// service cannot be reached.
abstract class DirectionsRepository {
  Future<TravelRoute?> route(LatLng from, LatLng to, TravelMode mode);
}
