import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/home/domain/home_map_pin.dart';

/// How many pins the map asks for at once.
const homeMapLimit = 50;

/// The Home map's pins nearest a place, nearest first (api#871
/// `GET /feed/map`). With no categories: events, venues and Foxers together.
// ignore: specify_nonobvious_property_types
final homeMapPinsProvider = FutureProvider.autoDispose
    .family<List<HomeMapPin>, HomeMapQuery>((ref, query) async {
  final body = await ref.watch(apiServiceProvider).get(
    ApiEndpoints.feedMap,
    query: {
      'lat': query.at.lat,
      'lng': query.at.lng,
      'limit': homeMapLimit,
      if (query.categories.isNotEmpty) 'categories': query.categories.join(','),
    },
  );
  final rows = body is Map ? body['data'] : null;
  return [
    if (rows is List)
      for (final row in rows)
        if (row is Map) HomeMapPin.fromJson(row.cast<String, dynamic>()),
  ].whereType<HomeMapPin>().toList();
});
