import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:geocoding/geocoding.dart';

/// Places are in the Philippines for now, as on the web.
const placeCountry = 'Philippines';
const placeCountryCode = 'PH';

/// A province, with the code its cities are listed by.
class Province {
  const Province({required this.code, required this.name});

  final String code;
  final String name;
}

/// What a new Place is made of (`POST /v1/places`).
class NewPlace {
  const NewPlace({
    required this.name,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.lat,
    required this.lng,
    this.notes,
  });

  final String name;
  final String addressLine;
  final String city;
  final String state;
  final double lat;
  final double lng;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'name': name.trim(),
        'addressLine': addressLine.trim(),
        'city': city,
        'state': state,
        'country': placeCountry,
        'lat': lat,
        'lng': lng,
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };
}

class PlacesRepository {
  PlacesRepository(this._api);

  final ApiService _api;

  static Object? _rows(Object? body) => body is Map ? body['data'] : body;

  /// The provinces a Place can be in.
  Future<List<Province>> provinces() async {
    final rows =
        _rows(await _api.get(ApiEndpoints.locationStates(placeCountryCode)));
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (row is Map && '${row['name'] ?? ''}'.trim().isNotEmpty)
          Province(code: '${row['code'] ?? ''}', name: '${row['name']}'.trim()),
    ];
  }

  /// The cities of one province, named as the API checks them.
  Future<List<String>> cities(String provinceCode) async {
    final rows = _rows(
      await _api.get(
        ApiEndpoints.locationCities(placeCountryCode),
        query: {'state': provinceCode},
      ),
    );
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if ('$row'.trim().isNotEmpty) '$row'.trim(),
    ];
  }

  Future<MyPlace> create(NewPlace place) async {
    final body = await _api.post(ApiEndpoints.places, place.toJson());
    final data = body is Map ? body['data'] ?? body : body;
    return MyPlace.tryParse(data) ??
        MyPlace(id: '', name: place.name.trim(), city: place.city);
  }

  /// Deletes a Place (`DELETE /v1/places/:id`, api#641). True when it is gone
  /// with its address; false when something uses it (an event, a package, a
  /// stamp or a match request), so the API only archived it.
  Future<bool> delete(String id) async {
    final body = await _api.delete(ApiEndpoints.place(id));
    final data = body is Map ? body['data'] : null;
    return data is Map && data['removed'] == true;
  }
}

final placesRepositoryProvider = Provider<PlacesRepository>(
  (ref) => PlacesRepository(ref.watch(apiServiceProvider)),
);

/// The provinces, loaded once while a form needs them.
final FutureProvider<List<Province>> provincesProvider =
    FutureProvider.autoDispose<List<Province>>(
  (ref) => ref.watch(placesRepositoryProvider).provinces(),
);

/// Finds where an address is. An interface so tests need no network.
abstract class PlaceGeocoder {
  /// The coordinate of [query], or null when it cannot be found.
  Future<({double lat, double lng})?> find(String query);
}

/// The phone's own geocoder first, then Mapbox (the web build has no native
/// geocoder, and some phones answer nothing).
class DevicePlaceGeocoder implements PlaceGeocoder {
  @override
  Future<({double lat, double lng})?> find(String query) async {
    if (!kIsWeb) {
      try {
        final found = await Geocoding().locationFromAddress(query);
        if (found.isNotEmpty) {
          return (lat: found.first.latitude, lng: found.first.longitude);
        }
      } on Object {
        // Falls through to Mapbox.
      }
    }
    return _mapbox(query);
  }

  Future<({double lat, double lng})?> _mapbox(String query) async {
    final token = AppConfig.instance.mapboxToken;
    if (token.isEmpty) return null;
    try {
      final response = await Dio().get<dynamic>(
        'https://api.mapbox.com/geocoding/v5/mapbox.places/'
        '${Uri.encodeComponent(query)}.json',
        queryParameters: {
          'country': placeCountryCode.toLowerCase(),
          'types': 'address,poi,locality,place',
          'limit': 1,
          'access_token': token,
        },
        options: Options(receiveTimeout: const Duration(seconds: 6)),
      );
      final data = response.data;
      final features = data is Map ? data['features'] : null;
      if (features is! List || features.isEmpty) return null;
      final first = features.first;
      final center = first is Map ? first['center'] : null;
      if (center is! List || center.length < 2) return null;
      final lng = center[0];
      final lat = center[1];
      if (lat is! num || lng is! num) return null;
      return (lat: lat.toDouble(), lng: lng.toDouble());
    } on Object {
      return null;
    }
  }
}

final placeGeocoderProvider =
    Provider<PlaceGeocoder>((ref) => DevicePlaceGeocoder());
