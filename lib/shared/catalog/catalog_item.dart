import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/currency/currency.dart';

/// What Search lists, and what Home's "Picked for you" draws from.
enum CatalogKind {
  events,
  venues,
  foxers,
  gear,
  services;

  /// Reads the `kind` query parameter of a deep link; unknown values fall back
  /// to venues.
  static CatalogKind fromParam(String? value) => CatalogKind.values.firstWhere(
        (k) => k.name == value,
        orElse: () => CatalogKind.venues,
      );
}

/// One row in a results list: a venue, event, Foxer or piece of gear.
///
/// Kept as raw fields (a price and a currency code, not a formatted string) so
/// the screen decides how to word it for the user's locale.
class CatalogItem extends Equatable {
  const CatalogItem({
    required this.id,
    required this.kind,
    required this.title,
    this.city,
    this.venueName,
    this.capacity,
    this.price,
    this.eventStartAt,
    this.currency = kBaseCurrency,
    this.billingRate,
    this.imageUrl,
    this.videoUrl,
    this.rating,
    this.category,
    this.host,
    this.tags = const [],
    this.roles = const [],
    this.verified = false,
    this.online = false,
    this.isSample = false,
    this.lat,
    this.lng,
  });

  final String id;
  final CatalogKind kind;
  final String title;
  final String? city;

  /// Where an event happens: its venue's name (api#511). Never an address.
  final String? venueName;

  /// Guests a venue holds.
  final int? capacity;
  final num? price;
  final DateTime? eventStartAt;

  /// ISO 4217 code the [price] is in.
  final String currency;

  /// `hourly` | `daily` | `weekly` | `monthly` | `yearly` | `one_time` |
  /// `flat` (gear: one price whatever the quantity).
  final String? billingRate;
  final String? imageUrl;

  /// The one video the owner added beside the photos; null for none.
  final String? videoUrl;
  final double? rating;

  /// What kind of event or space it is: `birthday`, `wedding`, `indoor`...
  final String? category;

  /// Who put an event together (its EventFoxer).
  final String? host;

  /// Venue space types, such as `indoor` or `outdoor`.
  final List<String> tags;

  /// A Foxer's role types, such as `eventFoxer`.
  final List<String> roles;

  /// A Foxer whose identity has been verified.
  final bool verified;
  final bool online;

  /// Placeholder content shown while the API has nothing to list.
  final bool isSample;

  /// Where it is, when the API says (event templates carry `lat` / `lng`).
  final double? lat;
  final double? lng;

  bool get hasPoint => lat != null && lng != null;

  @override
  List<Object?> get props => [
        id,
        kind,
        title,
        city,
        venueName,
        capacity,
        price,
        eventStartAt,
        currency,
        billingRate,
        imageUrl,
        videoUrl,
        rating,
        category,
        host,
        tags,
        roles,
        verified,
        online,
        isSample,
        lat,
        lng,
      ];
}

/// A page of results and how many there are in total.
class CatalogPage extends Equatable {
  const CatalogPage({required this.items, required this.total, this.savedAt});

  final List<CatalogItem> items;
  final int total;

  /// When this page was saved on the phone, if the server could not be reached
  /// and the saved copy is what is shown; null for a fresh answer.
  final DateTime? savedAt;

  bool get isSample => items.isNotEmpty && items.every((i) => i.isSample);

  @override
  List<Object?> get props => [items, total, savedAt];
}
