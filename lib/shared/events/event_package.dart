import 'package:equatable/equatable.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency.dart';

enum PackageItemKind { gear, service, venue }

/// One thing in an event package: a venue, a piece of gear or a service.
class PackageItem extends Equatable {
  const PackageItem({
    required this.id,
    required this.kind,
    required this.name,
    required this.price,
    required this.isOptional,
    this.charge,
  });

  /// The id of the link between the event and the item, which is what an
  /// exclusion refers to.
  final String id;
  final PackageItemKind kind;
  final String name;
  final num price;

  /// An optional item can be left out of the booking.
  final bool isOptional;

  /// What this item adds to the price, from the API's breakdown; null when
  /// the response had none.
  final PackageCharge? charge;

  @override
  List<Object?> get props => [id, kind, name, price, isOptional, charge];
}

/// One line of the API's price breakdown (api#264): the Supplier's price and
/// what is added on top of it. Percentages are in percent.
class PackageCharge extends Equatable {
  const PackageCharge({
    required this.price,
    required this.commission,
    required this.commissionPct,
    required this.platformFee,
    required this.processingFee,
    required this.processingFeePct,
    required this.total,
  });

  /// The Supplier's price for the line, paid to them in full.
  final num price;

  /// The Event Foxer's commission.
  final num commission;
  final num commissionPct;

  /// What FoxPassport keeps.
  final num platformFee;

  /// What covers the card payment.
  final num processingFee;
  final num processingFeePct;

  /// What the line costs the booker: all of the above.
  final num total;

  @override
  List<Object?> get props => [
        price,
        commission,
        commissionPct,
        platformFee,
        processingFee,
        processingFeePct,
        total,
      ];
}

/// What the citizen pays for a package once some optional items are left out.
class PackageQuote extends Equatable {
  const PackageQuote({
    required this.package,
    required this.fee,
    required this.total,
    this.breakdown,
  });

  /// Everything but the FoxPassport fee.
  final num package;
  final num fee;
  final num total;

  /// The parts of the price, when the API sent its breakdown; then the
  /// amounts above are exact rather than an estimate.
  final QuoteBreakdown? breakdown;

  @override
  List<Object?> get props => [package, fee, total, breakdown];
}

/// The price of the items still in a package, split as the API splits it.
class QuoteBreakdown extends Equatable {
  const QuoteBreakdown({
    required this.items,
    required this.commission,
    required this.commissionPct,
    required this.platformFee,
    required this.processingFee,
    required this.processingFeePct,
  });

  /// Each included item and its price.
  final List<({String name, num price})> items;
  final num commission;

  /// The rate, when every line has the same one (the API uses one per Event
  /// Foxer); otherwise null.
  final num? commissionPct;
  final num platformFee;
  final num processingFee;
  final num? processingFeePct;

  /// The same parts for a stay of [days], as a package costs its price for
  /// each day.
  QuoteBreakdown times(int days) => QuoteBreakdown(
        items: [
          for (final item in items)
            (
              name: item.name,
              price: item.price * days,
            ),
        ],
        commission: commission * days,
        commissionPct: commissionPct,
        platformFee: platformFee * days,
        processingFee: processingFee * days,
        processingFeePct: processingFeePct,
      );

  @override
  List<Object?> get props => [
        items,
        commission,
        commissionPct,
        platformFee,
        processingFee,
        processingFeePct,
      ];
}

/// An event an EventFoxer has put together (venue, gear and services) that a
/// citizen can book as it is, or with its optional items left out.
class EventPackage extends Equatable {
  const EventPackage({
    required this.id,
    required this.name,
    required this.estimatedTotal,
    required this.platformFeeAmount,
    this.description,
    this.category,
    this.city,
    this.state,
    this.lat,
    this.lng,
    this.imageUrl,
    this.videoUrl,
    this.hostName,
    this.hostId,
    this.placeName,
    this.maxAttendees,
    this.billing = 'per_day',
    this.currentAttendees = 0,
    this.items = const [],
    this.unavailableItemCount = 0,
    this.currency = kBaseCurrency,
    this.isSample = false,
    this.priorityOpenAt,
    this.publicOpenAt,
    this.cancellationPolicyId,
  });

  /// Reads `GET /event-templates/browse/:id`.
  factory EventPackage.fromJson(Map<String, dynamic> json) {
    num n(Object? v) => v is num ? v : num.tryParse('$v') ?? 0;

    // The breakdown's lines, by the template row they price.
    final breakdown = json['breakdown'];
    final lines = breakdown is Map ? breakdown['lines'] : null;
    final charges = <String, PackageCharge>{
      if (lines is List)
        for (final line in lines)
          if (line is Map && line['itemId'] != null)
            '${line['itemId']}': PackageCharge(
              price: n(line['price']),
              commission: n(line['commission']),
              commissionPct: n(line['commissionPct']),
              platformFee: n(line['platformFee']),
              processingFee: n(line['processingFee']),
              processingFeePct: n(line['processingFeePct']),
              total: n(line['lineTotal']),
            ),
    };

    List<PackageItem> read(String key, String nested, PackageItemKind kind) {
      final rows = json[key];
      if (rows is! List) return const [];
      return [
        for (final row in rows)
          if (row is Map &&
              row['id'] != null &&
              row['supplierWithdrawnAt'] == null)
            PackageItem(
              id: '${row['id']}',
              kind: kind,
              name: (row[nested] is Map ? (row[nested] as Map)['name'] : null)
                      ?.toString() ??
                  '',
              price: n(row['agreedPrice']),
              // Every event has a venue (api#477): never optional.
              isOptional:
                  kind != PackageItemKind.venue && row['isOptional'] == true,
              charge: charges['${row['id']}'],
            ),
      ];
    }

    int unavailableIn(Object? value) {
      if (value is! List<dynamic>) return 0;
      return value
          .where((row) => row is Map && row['supplierWithdrawnAt'] != null)
          .length;
    }

    final unavailableItemCount = unavailableIn(json['templateAssets']) +
        unavailableIn(json['templateServices']) +
        unavailableIn(json['templateVenues']);

    String? text(String key) {
      final v = json[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    // The policy a refund follows, found the way the API stamps it when
    // payment starts (`stampAgreedPolicies`): the package's own, else its
    // first venue's, else its first service's. Only the first row counts,
    // even when it has no policy and a later one does. Null: none, so a full
    // refund before the start.
    String? policyOf(String key, String nested) {
      final rows = json[key];
      final first = rows is List && rows.isNotEmpty ? rows.first : null;
      final listing = first is Map ? first[nested] : null;
      final id = listing is Map ? listing['cancellationPolicyId'] : null;
      return id is String && id.isNotEmpty ? id : null;
    }

    // A missing pin stays null; `n` would turn it into 0, 0.
    double? coordinate(Object? v) => v is num ? v.toDouble() : null;

    // Booking windows (api#675), ISO dates in UTC; null when not set.
    DateTime? date(String key) {
      final v = json[key];
      return v is String ? DateTime.tryParse(v)?.toUtc() : null;
    }

    final images = json['images'];
    String? image;
    if (images is List && images.isNotEmpty) {
      final first = images.first;
      image = first is Map ? first['url']?.toString() : first?.toString();
    }
    final owner = json['owner'];
    // An event held at the host's own Place has no venue line; only the
    // Place's name and city are public.
    final place = json['place'] is Map ? json['place'] as Map : null;
    String? placeText(String key) {
      final v = place?[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    final video = json['video'];
    return EventPackage(
      id: '${json['id']}',
      name: text('name') ?? '',
      description: text('description'),
      category: text('category'),
      city: text('targetCity') ?? placeText('city'),
      state: text('targetState') ?? placeText('state'),
      placeName: placeText('name'),
      lat: coordinate(json['lat']),
      lng: coordinate(json['lng']),
      imageUrl: image,
      videoUrl: video is Map && video['url'] is String
          ? video['url'] as String
          : null,
      hostName: owner is Map ? owner['name']?.toString() : null,
      hostId:
          (owner is Map ? owner['id'] : null)?.toString() ?? text('ownerId'),
      maxAttendees: (json['maxAttendees'] as num?)?.toInt(),
      billing: json['billing'] == 'per_event' ? 'per_event' : 'per_day',
      currentAttendees: (json['currentAttendees'] as num?)?.toInt() ?? 0,
      estimatedTotal: n(json['estimatedTotal']),
      platformFeeAmount: n(json['platformFeeAmount']),
      priorityOpenAt: date('priorityOpenAt'),
      publicOpenAt: date('publicOpenAt'),
      items: [
        ...read('templateVenues', 'venue', PackageItemKind.venue),
        ...read('templateAssets', 'asset', PackageItemKind.gear),
        ...read('templateServices', 'service', PackageItemKind.service),
      ],
      unavailableItemCount: unavailableItemCount,
      cancellationPolicyId: text('cancellationPolicyId') ??
          policyOf('templateVenues', 'venue') ??
          policyOf('templateServices', 'service'),
    );
  }

  /// Placeholder content for a sample catalog row, so the screen can show
  /// how a package works while the API has none.
  factory EventPackage.sample(CatalogItem item) => EventPackage(
        id: item.id,
        name: item.title,
        description: 'A sample package: a hall, sound and a photographer.',
        category: item.category,
        city: item.city,
        hostName: item.host,
        estimatedTotal: 40950,
        platformFeeAmount: 1950,
        items: const [
          PackageItem(
            id: 'sample-venue',
            kind: PackageItemKind.venue,
            name: 'Sky Hall',
            price: 25000,
            isOptional: false,
          ),
          PackageItem(
            id: 'sample-gear',
            kind: PackageItemKind.gear,
            name: 'Sound system',
            price: 8000,
            isOptional: true,
          ),
          PackageItem(
            id: 'sample-service',
            kind: PackageItemKind.service,
            name: 'Photographer',
            price: 6000,
            isOptional: true,
          ),
        ],
        isSample: true,
      );

  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? city;
  final String? state;

  /// The host's own Place the event is held at, instead of a venue.
  final String? placeName;

  /// The event's pin, when the EventFoxer has set one.
  final double? lat;
  final double? lng;
  final String? imageUrl;

  /// The one video the host added beside the photos; null for none.
  final String? videoUrl;
  final String? hostName;

  /// The host's (the Event Foxer's) user id, to message them.
  final String? hostId;
  final int? maxAttendees;

  /// How the price is charged (api#858): `per_day` (for each day booked, and
  /// what an older API means) or `per_event` (once for the whole event).
  final String billing;
  final int currentAttendees;

  /// The API's estimate for the whole package, platform fee included.
  final num estimatedTotal;
  final num platformFeeAmount;
  final List<PackageItem> items;
  final int unavailableItemCount;
  final String currency;
  final bool isSample;

  /// Booking windows (api#675), in UTC: Citizens with a verified identity
  /// book from [priorityOpenAt], everyone from [publicOpenAt]. Neither set:
  /// open to all. See [bookingOpening].
  final DateTime? priorityOpenAt;
  final DateTime? publicOpenAt;

  /// The cancellation policy a booking of this package follows, or null when
  /// there is none (a full refund before the start).
  final String? cancellationPolicyId;

  /// Whether this viewer can book now, and if not, from when. Mirrors the
  /// API's rule (`booking-window.ts`) for display only: the API decides every
  /// booking and refuses one that isn't open with its own message.
  BookingOpening bookingOpening({
    required bool identityVerified,
    required DateTime now,
  }) {
    final publicAt = publicOpenAt;
    final at = now.toUtc();
    // No public opening date, or it has passed: open to everyone.
    if (publicAt == null || !at.isBefore(publicAt)) {
      return const BookingOpening.open();
    }
    final priorityAt = priorityOpenAt;
    if (priorityAt != null && identityVerified) {
      return at.isBefore(priorityAt)
          ? BookingOpening.closed(opensAt: priorityAt)
          : const BookingOpening.open(earlyAccess: true);
    }
    return BookingOpening.closed(
      opensAt: publicAt,
      verifiedCanBookNow: priorityAt != null && !at.isBefore(priorityAt),
    );
  }

  List<PackageItem> get optionalItems =>
      items.where((i) => i.isOptional).toList(growable: false);

  bool get isFull => maxAttendees != null && currentAttendees >= maxAttendees!;

  /// Spots left, or null when the event has no limit.
  int? get spotsLeft =>
      maxAttendees == null ? null : (maxAttendees! - currentAttendees);

  /// Whether the API gave this package a price at all. One without is not
  /// bookable yet.
  bool get isPriced => estimatedTotal > 0;

  /// The package price and fee with [excluded] item ids left out.
  ///
  /// When the API sent its breakdown, the included lines are added up.
  /// Otherwise it follows the web app: the API's estimate already carries the
  /// fee, so it is split out, the savings from left-out items come off the
  /// package, and the fee is taken again at the same rate. The server
  /// computes the real total when the booking is made; this is the preview.
  PackageQuote quote(Set<String> excluded) {
    // One price the Event Foxer set, fees inside: leaving an item out doesn't
    // change it (api#858).
    if (billing == 'per_event') {
      return PackageQuote(
        package: estimatedTotal,
        fee: 0,
        total: estimatedTotal,
      );
    }
    // With the API's breakdown for every item, add up the lines still in:
    // the same sums the server charges (api#264), each line rounded alone.
    if (items.isNotEmpty && items.every((i) => i.charge != null)) {
      final kept = [
        for (final i in items)
          if (!(i.isOptional && excluded.contains(i.id))) i,
      ];
      num sum(num Function(PackageCharge c) f) =>
          kept.fold<num>(0, (total, i) => total + f(i.charge!));
      num? same(num Function(PackageCharge c) f) {
        final rates = {for (final i in kept) f(i.charge!)};
        return rates.length == 1 ? rates.first : null;
      }

      final fee = sum((c) => c.platformFee);
      final total = sum((c) => c.total);
      return PackageQuote(
        package: total - fee,
        fee: fee,
        total: total,
        breakdown: QuoteBreakdown(
          items: [
            for (final i in kept) (name: i.name, price: i.charge!.price),
          ],
          commission: sum((c) => c.commission),
          commissionPct: same((c) => c.commissionPct),
          platformFee: fee,
          processingFee: sum((c) => c.processingFee),
          processingFeePct: same((c) => c.processingFeePct),
        ),
      );
    }
    final base = estimatedTotal - platformFeeAmount;
    final rate =
        platformFeeAmount > 0 && base > 0 ? platformFeeAmount / base : null;
    final saved = items
        .where((i) => i.isOptional && excluded.contains(i.id))
        .fold<num>(0, (sum, i) => sum + i.price);
    final package = (platformFeeAmount > 0 ? base : estimatedTotal) - saved;
    final clamped = package < 0 ? 0 : package;
    final fee = rate == null ? 0 : clamped * rate;
    return PackageQuote(package: clamped, fee: fee, total: clamped + fee);
  }

  /// Ids of the left-out items of one kind, as the booking request wants.
  List<String> excludedOf(PackageItemKind kind, Set<String> excluded) => [
        for (final item in items)
          if (item.kind == kind &&
              item.isOptional &&
              excluded.contains(item.id))
            item.id,
      ];

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        city,
        state,
        placeName,
        lat,
        lng,
        imageUrl,
        videoUrl,
        hostName,
        hostId,
        maxAttendees,
        currentAttendees,
        billing,
        estimatedTotal,
        platformFeeAmount,
        items,
        unavailableItemCount,
        currency,
        isSample,
        priorityOpenAt,
        publicOpenAt,
        cancellationPolicyId,
      ];
}

/// Whether a package can be booked now by one viewer (api#675).
class BookingOpening extends Equatable {
  /// Bookable now. [earlyAccess]: only because the viewer's identity is
  /// verified and the priority window is open.
  const BookingOpening.open({this.earlyAccess = false})
      : isOpen = true,
        opensAt = null,
        verifiedCanBookNow = false;

  /// Not bookable yet by this viewer: it opens for them at [opensAt]. With
  /// [verifiedCanBookNow], Citizens with a verified ID can already book.
  const BookingOpening.closed({
    required DateTime this.opensAt,
    this.verifiedCanBookNow = false,
  })  : isOpen = false,
        earlyAccess = false;

  final bool isOpen;
  final bool earlyAccess;
  final DateTime? opensAt;
  final bool verifiedCanBookNow;

  @override
  List<Object?> get props => [isOpen, earlyAccess, opensAt, verifiedCanBookNow];
}

/// What the event screen hands to the booking flow.
class EventBookingArgs extends Equatable {
  const EventBookingArgs({
    required this.item,
    required this.package,
    this.excluded = const {},
  });

  final CatalogItem item;
  final EventPackage package;
  final Set<String> excluded;

  @override
  List<Object?> get props => [item, package, excluded];
}
