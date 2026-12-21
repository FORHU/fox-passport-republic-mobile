import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';

/// A place.
typedef HomeMapPoint = ({double lat, double lng});

/// One pin on the Home map (api#871 `GET /feed/map`): an event, venue or a
/// Foxer's listing, with the reel about it when there is one.
class HomeMapPin extends Equatable {
  const HomeMapPin({required this.item, this.reelPostId});

  /// What the card shows and Details opens. Always has a place.
  final CatalogItem item;

  /// The newest video about it, played by the card's Play; null hides Play.
  final String? reelPostId;

  HomeMapPoint get at => (lat: item.lat!, lng: item.lng!);

  /// One row of the API's answer; null when it has no place or no id.
  static HomeMapPin? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final lat = (json['lat'] as num?)?.toDouble();
    final lng = (json['lng'] as num?)?.toDouble();
    if (id is! String || lat == null || lng == null) return null;
    final kind = switch (json['kind']) {
      'event' => CatalogKind.events,
      'venue' => CatalogKind.venues,
      'asset' => CatalogKind.gear,
      _ => CatalogKind.services,
    };
    final reel = json['reelPostId'];
    return HomeMapPin(
      item: CatalogItem(
        id: id,
        kind: kind,
        title: (json['name'] as String?) ?? '',
        city: json['city'] as String?,
        category: json['category'] as String?,
        price: json['price'] as num?,
        billingRate: json['billingRate'] as String?,
        imageUrl: json['imageUrl'] as String?,
        host: json['ownerName'] as String?,
        lat: lat,
        lng: lng,
      ),
      reelPostId: reel is String && reel.isNotEmpty ? reel : null,
    );
  }

  @override
  List<Object?> get props => [item, reelPostId];
}

/// What the map asks for: the pins nearest [at] (the phone, the area, or
/// the middle of the map after "Search this area"), in [categories] (the
/// API's names; empty is everything: events, venues and Foxers).
class HomeMapQuery extends Equatable {
  const HomeMapQuery({required this.at, this.categories = const []});

  final HomeMapPoint at;
  final List<String> categories;

  @override
  List<Object?> get props => [at, categories.join(',')];
}

/// Kilometres between two places, over the earth's surface.
double homeMapKm(HomeMapPoint a, HomeMapPoint b) {
  const radius = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.lat)) *
          math.cos(rad(b.lat)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * radius * math.asin(math.sqrt(h));
}

/// Within this many kilometres of the phone, the pins are "near you".
const homeMapNearKm = 25.0;

/// The pins that share a spot (to about 11 m), as lists of indexes into
/// [pins], in the order their first pin comes. One map pin stands for each.
List<List<int>> homeMapGroups(List<HomeMapPin> pins) {
  final groups = <String, List<int>>{};
  for (final (i, p) in pins.indexed) {
    final key = '${p.at.lat.toStringAsFixed(4)},${p.at.lng.toStringAsFixed(4)}';
    groups.putIfAbsent(key, () => []).add(i);
  }
  return groups.values.toList();
}
