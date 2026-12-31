import 'package:equatable/equatable.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/domain/venue_draft.dart';
import 'package:flutter_template/shared/catalog/provider_specialties.dart';
import 'package:flutter_template/shared/currency/currency.dart';

/// The categories a provider can list under, as the API names them. The
/// legacy `entertainment` is left out: new listings use the finer ones.
const serviceCategories = <String>[
  'design',
  'catering',
  'service_staff',
  'photography',
  'videography',
  'dj',
  'live_band',
  'mc',
  'other',
];

/// The performer service categories (listed under `performer:manage`); the
/// rest need `service:manage`. A Provider holds both.
const performerCategories = <String>[
  'photography',
  'videography',
  'dj',
  'live_band',
  'mc',
];

const gearCategories = <String>[
  'furnitures',
  'sound_system',
  'decorations',
  'equipment',
  'other',
];

/// The categories a gear or service listing can go under: the catalog's
/// subcategories of that kind (api#506), by main category, then `other`. With
/// a catalog that names no kind (an older API) it is the fixed list above.
/// [current] stays in, so an existing listing never loses its category.
List<String> listingCategoryOptions({
  required bool gear,
  List<ProviderSpecialty>? catalog,
  String? current,
}) {
  final kind = gear ? 'asset' : 'service';
  final fromCatalog = [
    for (final s in catalog ?? const <ProviderSpecialty>[])
      if (s.listingKind == kind) s.slug,
  ];
  final base = fromCatalog.isEmpty
      ? (gear ? gearCategories : serviceCategories)
      : [...fromCatalog, 'other'];
  return [
    if (current != null && !base.contains(current)) current,
    ...base,
  ];
}

const gearConditions = <String>['new', 'good', 'fair', 'refurbished'];

const billingRates = <String>[
  'hourly',
  'daily',
  'weekly',
  'monthly',
  'yearly',
  'one_time',
  'flat',
];

/// What a provider fills in while adding or editing a service or a piece of
/// gear. The two share the form: gear adds a quantity and a condition,
/// a service adds whether they will travel.
class ListingDraft extends Equatable {
  const ListingDraft({
    this.category,
    this.name = '',
    this.description = '',
    this.price,
    this.currency = kBaseCurrency,
    this.billingRate = 'hourly',
    this.quantity = 1,
    this.condition = 'good',
    this.willingToTravel = false,
    this.country = '',
    this.state = '',
    this.city = '',
    this.lat,
    this.lng,
    this.photos = const [],
    this.video,
    this.videoRemoved = false,
  });

  /// Reads a service or an asset as the API returns it, to edit.
  factory ListingDraft.fromJson(Map<String, dynamic> json) {
    String text(String key) {
      final v = json[key];
      return v is String ? v : '';
    }

    num? number(String key) {
      final v = json[key];
      return v is num ? v : num.tryParse('$v');
    }

    final images = json['images'];
    return ListingDraft(
      category: json['category'] is String ? json['category'] as String : null,
      name: text('name'),
      description: text('description'),
      price: number('price'),
      currency: text('currency').isEmpty ? kBaseCurrency : text('currency'),
      billingRate: text('billingRate').isEmpty ? 'hourly' : text('billingRate'),
      quantity: number('quantity')?.toInt() ?? 1,
      condition: text('condition').isEmpty ? 'good' : text('condition'),
      willingToTravel: json['isWillingToTravel'] == true,
      country: text('country'),
      state: text('state'),
      city: text('city'),
      lat: number('lat')?.toDouble(),
      lng: number('lng')?.toDouble(),
      photos: [
        if (images is List)
          for (final i in images)
            if (i is Map && i['id'] is String && i['url'] is String)
              VenuePhoto(fileId: i['id'] as String, url: i['url'] as String),
      ],
      video: DraftVideo.tryParse(json['video']),
    );
  }

  final String? category;
  final String name;
  final String description;
  final num? price;
  final String currency;
  final String billingRate;

  /// Gear only.
  final int quantity;
  final String condition;

  /// Services only.
  final bool willingToTravel;

  final String country;
  final String state;
  final String city;
  final double? lat;
  final double? lng;
  final List<VenuePhoto> photos;

  /// One optional video beside the photos; the cover stays a photo.
  final DraftVideo? video;

  /// A saved video was taken off, so the save must say so.
  final bool videoRemoved;

  /// What it still lacks to be sent for review, in the order the studio
  /// asks for it: `category`, `name`, `description`, `place` (a service's
  /// town; gear's place is optional), `price` and `photos`.
  List<String> missing(ProviderKind kind) => [
        if (category == null) 'category',
        if (name.trim().isEmpty) 'name',
        if (description.trim().isEmpty) 'description',
        if (!kind.isGear && (city.trim().isEmpty || country.trim().isEmpty))
          'place',
        if (price == null || price! < 0) 'price',
        if (photos.isEmpty) 'photos',
      ];

  /// Whether it has what the API asks for to send it for review.
  bool isComplete(ProviderKind kind) => missing(kind).isEmpty;

  /// A draft needs only what the API needs to keep one: a name and a
  /// category.
  bool get canSaveDraft => category != null && name.trim().isNotEmpty;

  ListingDraft copyWith({
    String? category,
    String? name,
    String? description,
    num? price,
    bool clearPrice = false,
    String? currency,
    String? billingRate,
    int? quantity,
    String? condition,
    bool? willingToTravel,
    String? country,
    String? state,
    String? city,
    double? lat,
    double? lng,
    List<VenuePhoto>? photos,
    DraftVideo? video,
    bool clearVideo = false,
  }) =>
      ListingDraft(
        category: category ?? this.category,
        name: name ?? this.name,
        description: description ?? this.description,
        price: clearPrice ? null : price ?? this.price,
        currency: currency ?? this.currency,
        billingRate: billingRate ?? this.billingRate,
        quantity: quantity ?? this.quantity,
        condition: condition ?? this.condition,
        willingToTravel: willingToTravel ?? this.willingToTravel,
        country: country ?? this.country,
        state: state ?? this.state,
        city: city ?? this.city,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        photos: photos ?? this.photos,
        video: clearVideo ? null : video ?? this.video,
        videoRemoved: video == null && (clearVideo || videoRemoved),
      );

  /// The body of the create or update call. [status] is left out for a live
  /// listing, so it stays live. [withPhotos] off leaves the saved photos as
  /// they are: the API's update replaces them when sent, and refuses none.
  Map<String, dynamic> toJson(
    ProviderKind kind, {
    String? status,
    bool withPhotos = true,
  }) =>
      {
        'category': category,
        'name': name.trim(),
        'description': description.trim(),
        'price': price ?? 0,
        'currency': currency,
        'billingRate': billingRate,
        if (city.trim().isNotEmpty) 'city': city.trim(),
        if (state.trim().isNotEmpty) 'state': state.trim(),
        if (country.trim().isNotEmpty) 'country': country.trim(),
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (kind.isGear) ...{
          'quantity': quantity,
          'condition': condition,
        } else
          'isWillingToTravel': willingToTravel,
        if (withPhotos) 'imgIds': [for (final p in photos) p.fileId],
        ...videoJson(video, removed: videoRemoved),
        if (status != null) 'status': status,
      };

  @override
  List<Object?> get props => [
        category,
        name,
        description,
        price,
        currency,
        billingRate,
        quantity,
        condition,
        willingToTravel,
        country,
        state,
        city,
        lat,
        lng,
        photos.map((p) => p.fileId).toList(),
        video?.fileId,
        videoRemoved,
      ];
}
