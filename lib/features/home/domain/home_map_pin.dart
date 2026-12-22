import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';

/// A place.
typedef HomeMapPoint = ({double lat, double lng});

/// One pin on the Home map (api#871 `GET /feed/map`): an event, venue or a
/// Foxer's listing, with the reel about it when there is one.
class HomeMapPin extends Equatable {
  const HomeMapPin({required this.item, this.reelPostId, this.ownerId});

  /// What the card shows and I'm in opens. Always has a place.
  final CatalogItem item;

  /// The user id of who runs it (`item.host` is their name): a Provider's
  /// pin opens their profile from Details. Null when the API did not say.
  final String? ownerId;

  /// A Provider's listing (gear or a service), not an event or a venue.
  bool get isProvider =>
      item.kind == CatalogKind.gear || item.kind == CatalogKind.services;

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
    final owner = json['ownerId'];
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
      ownerId: owner is String && owner.isNotEmpty ? owner : null,
    );
  }

  @override
  List<Object?> get props => [item, reelPostId, ownerId];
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

/// From this zoom up, pins no longer cluster: each shows on its own, apart
/// from those at the very same spot.
const homeMapClusterUntil = 17.0;

/// How close, in screen points, two pins may come before they cluster.
const homeMapClusterRadius = 52.0;

/// Pins that would crowd each other at [zoom], as lists of indexes into
/// [pins]: each pin joins the first cluster within [radius] points of it,
/// else starts one. Nearest-first pins lead their clusters. From
/// [homeMapClusterUntil] up, only pins at one spot share ([homeMapGroups]).
List<List<int>> homeMapClusters(
  List<HomeMapPin> pins,
  double zoom, {
  double radius = homeMapClusterRadius,
}) {
  if (zoom >= homeMapClusterUntil) return homeMapGroups(pins);
  // Web Mercator at Mapbox's 512-point tiles.
  final world = 512 * math.pow(2, zoom);
  Offset at(HomeMapPoint p) {
    final sin = math.sin(p.lat * math.pi / 180).clamp(-0.9999, 0.9999);
    return Offset(
      (p.lng + 180) / 360 * world,
      (0.5 - math.log((1 + sin) / (1 - sin)) / (4 * math.pi)) * world,
    );
  }

  final clusters = <({Offset at, List<int> members})>[];
  for (final (i, p) in pins.indexed) {
    final here = at(p.at);
    final home =
        clusters.where((c) => (c.at - here).distance <= radius).firstOrNull;
    if (home == null) {
      clusters.add((at: here, members: [i]));
    } else {
      home.members.add(i);
    }
  }
  return [for (final c in clusters) c.members];
}

/// True when every pin in [members] is at the same spot (to about 11 m).
bool homeMapSameSpot(List<HomeMapPin> pins, List<int> members) {
  String key(HomeMapPoint p) =>
      '${p.lat.toStringAsFixed(4)},${p.lng.toStringAsFixed(4)}';
  final first = key(pins[members.first].at);
  return members.every((i) => key(pins[i].at) == first);
}

/// The middle of [members]' places: where a cluster's bubble sits.
HomeMapPoint homeMapCentre(List<HomeMapPin> pins, List<int> members) {
  var lat = 0.0;
  var lng = 0.0;
  for (final i in members) {
    lat += pins[i].at.lat;
    lng += pins[i].at.lng;
  }
  return (lat: lat / members.length, lng: lng / members.length);
}
