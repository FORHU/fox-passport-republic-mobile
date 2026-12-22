import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';

/// A Foxer with a listing in a category and no reel yet, shown on Home among
/// the reels with a photo instead (mobile#748, api#871).
class ProviderCard extends Equatable {
  const ProviderCard({
    required this.foxerId,
    required this.foxerName,
    required this.kind,
    required this.listingId,
    required this.listingName,
    required this.category,
    this.foxerImage,
    this.foxerCity,
    this.listingCity,
    this.price,
    this.billingRate,
    this.listingImage,
  });

  /// One card from `GET /feed/providers`; null when it is not one.
  static ProviderCard? fromJson(Map<String, dynamic> json) {
    final foxer = json['foxer'];
    final listing = json['listing'];
    if (foxer is! Map || listing is! Map) return null;
    final kind = switch (listing['kind']) {
      'venue' => CatalogKind.venues,
      'service' => CatalogKind.services,
      'asset' => CatalogKind.gear,
      _ => null,
    };
    final foxerId = foxer['id'];
    final listingId = listing['id'];
    if (kind == null || foxerId is! String || listingId is! String) {
      return null;
    }
    String? text(Object? v) => v is String && v.isNotEmpty ? v : null;
    return ProviderCard(
      foxerId: foxerId,
      foxerName: text(foxer['name']) ?? '',
      foxerImage: text(foxer['image']),
      foxerCity: text(foxer['city']),
      kind: kind,
      listingId: listingId,
      listingName: text(listing['name']) ?? '',
      category: text(listing['category']) ?? '',
      listingCity: text(listing['city']),
      price: num.tryParse('${listing['price']}'),
      billingRate: text(listing['billingRate']),
      listingImage: text(listing['imageUrl']),
    );
  }

  final String foxerId;
  final String foxerName;
  final String? foxerImage;
  final String? foxerCity;
  final CatalogKind kind;
  final String listingId;
  final String listingName;

  /// The API category of the listing (`photography`, `venues`, ...).
  final String category;
  final String? listingCity;
  final num? price;
  final String? billingRate;
  final String? listingImage;

  /// The listing's photo, else the Foxer's own.
  String? get photoUrl => listingImage ?? foxerImage;

  /// Where they are: the listing's city, else the Foxer's.
  String? get city => listingCity ?? foxerCity;

  /// The listing, for the pages a catalog item opens.
  CatalogItem toCatalogItem() => CatalogItem(
        id: listingId,
        kind: kind,
        title: listingName,
        city: city,
        price: price,
        billingRate: billingRate,
        imageUrl: listingImage,
        category: category,
        host: foxerName,
      );

  @override
  List<Object?> get props => [
        foxerId,
        foxerName,
        foxerImage,
        foxerCity,
        kind,
        listingId,
        listingName,
        category,
        listingCity,
        price,
        billingRate,
        listingImage,
      ];
}

/// One page of [ProviderCard]s.
class ProviderCardPage extends Equatable {
  const ProviderCardPage({required this.cards, this.nextCursor});

  final List<ProviderCard> cards;
  final String? nextCursor;

  @override
  List<Object?> get props => [cards, nextCursor];
}
