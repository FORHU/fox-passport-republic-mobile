import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/features/directions/domain/directions.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Routes from the Mapbox Directions API, with the app's Mapbox token.
class MapboxDirectionsRepository implements DirectionsRepository {
  MapboxDirectionsRepository(this._token, {Dio? dio}) : _dio = dio ?? Dio();

  final String _token;
  final Dio _dio;

  @override
  Future<TravelRoute?> route(LatLng from, LatLng to, TravelMode mode) async {
    final profile = mode == TravelMode.drive ? 'driving' : 'walking';
    final spots = '${from.longitude},${from.latitude};'
        '${to.longitude},${to.latitude}';
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://api.mapbox.com/directions/v5/mapbox/$profile/$spots',
        queryParameters: {
          'geometries': 'geojson',
          'overview': 'full',
          'access_token': _token,
        },
      );
      return parseMapboxRoute(response.data);
    } on Object {
      return null;
    }
  }
}

/// The first route of a Mapbox Directions response, or null.
TravelRoute? parseMapboxRoute(Map<String, dynamic>? json) {
  final routes = json?['routes'];
  if (routes is! List || routes.isEmpty) return null;
  final first = routes.first;
  if (first is! Map) return null;
  final coordinates = (first['geometry'] as Map?)?['coordinates'];
  if (coordinates is! List) return null;
  return TravelRoute(
    distanceMeters: (first['distance'] as num?)?.toDouble() ?? 0,
    duration: Duration(seconds: (first['duration'] as num?)?.round() ?? 0),
    points: [
      for (final c in coordinates)
        if (c is List && c.length >= 2)
          LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
    ],
  );
}

/// A straight line at a typical speed, for the mock backend and for a build
/// with no Mapbox token.
class FakeDirectionsRepository implements DirectionsRepository {
  const FakeDirectionsRepository();

  @override
  Future<TravelRoute?> route(LatLng from, LatLng to, TravelMode mode) async {
    final meters = const Distance()(from, to);
    // About 25 km/h in city traffic, 4.5 km/h on foot.
    final metersPerSecond = mode == TravelMode.drive ? 7.0 : 1.25;
    return TravelRoute(
      distanceMeters: meters,
      duration: Duration(seconds: (meters / metersPerSecond).round()),
      points: [from, to],
    );
  }
}

final directionsRepositoryProvider = Provider<DirectionsRepository>((ref) {
  final config = AppConfig.instance;
  if (config.useMock || config.mapboxToken.isEmpty) {
    return const FakeDirectionsRepository();
  }
  return MapboxDirectionsRepository(config.mapboxToken);
});

/// The person's position as they move, once they press Start. Precise, unlike
/// the city-level `DeviceLocator`, so arriving can be noticed.
final followPositionProvider = Provider<Stream<LatLng> Function()>(
  (ref) => () => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(distanceFilter: 10),
      ).map((p) => LatLng(p.latitude, p.longitude)),
);
