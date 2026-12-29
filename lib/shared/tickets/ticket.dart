import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

/// A booking the user holds, as the Tickets and Home screens show it.
class Ticket extends Equatable {
  const Ticket({
    required this.id,
    required this.eventName,
    required this.startAt,
    required this.endAt,
    required this.status,
    this.city,
    this.guestCount = 1,
    this.ticketCode,
    this.templateId,
    this.hostId,
    this.hasReview = false,
    this.isSample = false,
    this.lat,
    this.lng,
    this.imageUrl,
    this.venueName,
    this.venueAddress,
    this.isPrivatePlace = false,
    this.placeNotes,
    this.cachedAt,
    this.payBy,
  });

  /// Reads a booking as `GET /bookings/upcoming` returns it.
  ///
  /// An event at a private Place has an `event.place` (api#840): its name and
  /// city for everyone, its address, spot and notes only while this person may
  /// see them. Then it is the one place read, whatever else the event carries.
  factory Ticket.fromBooking(Map<String, dynamic> json) {
    final event = json['event'];
    final eventMap = event is Map ? event.cast<String, dynamic>() : null;
    final placeJson = eventMap?['place'];
    final place = placeJson is Map ? placeJson.cast<String, dynamic>() : null;
    final at = place ?? eventMap;
    final start = DateTime.tryParse('${json['startAt']}')?.toLocal();
    final end = DateTime.tryParse('${json['endAt']}')?.toLocal();
    return Ticket(
      id: '${json['id']}',
      eventName: (eventMap?['name'] ?? json['eventName'] ?? '').toString(),
      startAt: start ?? DateTime.now(),
      endAt: end ?? start ?? DateTime.now(),
      status: (json['status'] ?? 'pending').toString(),
      city: (place?['city'] ?? eventMap?['targetCity'] ?? eventMap?['city'])
          ?.toString(),
      guestCount: (json['guestCount'] as num?)?.toInt() ?? 1,
      ticketCode: json['ticketCode']?.toString(),
      templateId: eventMap?['templateId']?.toString(),
      hostId: eventMap?['organizerId']?.toString(),
      hasReview: json['hasReview'] == true,
      lat: (at?['lat'] as num?)?.toDouble(),
      lng: (at?['lng'] as num?)?.toDouble(),
      imageUrl: _text(eventMap?['imageUrl']),
      venueName: _text(place?['name'] ?? eventMap?['venueName']),
      venueAddress: place == null
          ? _text(eventMap?['venueAddress'])
          : _placeAddress(place),
      isPrivatePlace: place != null || eventMap?['placeId'] != null,
      placeNotes: _text(place?['notes']),
      payBy: DateTime.tryParse('${json['payBy']}')?.toLocal(),
    );
  }

  /// Reads a ticket saved on the phone by [toCache], marked as the saved copy
  /// it is, made at [cachedAt]. A copy saved by an older version doesn't say
  /// whether it was at a private Place, so without a venue its spot is left
  /// out.
  factory Ticket.fromCache(Map<String, dynamic> json, DateTime cachedAt) {
    final start = DateTime.tryParse('${json['startAt']}')?.toLocal();
    final end = DateTime.tryParse('${json['endAt']}')?.toLocal();
    final private = json['isPrivatePlace'] as bool?;
    final hasSpot = !(private ?? json['venueName'] == null);
    return Ticket(
      id: '${json['id']}',
      eventName: '${json['eventName'] ?? ''}',
      startAt: start ?? cachedAt,
      endAt: end ?? start ?? cachedAt,
      status: '${json['status'] ?? 'pending'}',
      city: json['city'] as String?,
      guestCount: (json['guestCount'] as num?)?.toInt() ?? 1,
      ticketCode: json['ticketCode'] as String?,
      templateId: json['templateId'] as String?,
      hostId: json['hostId'] as String?,
      hasReview: json['hasReview'] == true,
      lat: hasSpot ? (json['lat'] as num?)?.toDouble() : null,
      lng: hasSpot ? (json['lng'] as num?)?.toDouble() : null,
      imageUrl: _text(json['imageUrl']),
      venueName: _text(json['venueName']),
      venueAddress: (private ?? false) ? null : _text(json['venueAddress']),
      isPrivatePlace: private ?? false,
      cachedAt: cachedAt,
    );
  }

  /// A believable ticket three days out, for when the user has none yet.
  factory Ticket.sample([DateTime? now]) {
    final base = now ?? DateTime.now();
    final day = DateTime(base.year, base.month, base.day + 3, 19);
    return Ticket(
      id: 'sample-ticket',
      eventName: 'Sky Hall',
      startAt: day,
      endAt: day.add(const Duration(hours: 5)),
      status: 'confirmed',
      city: 'Davao City',
      guestCount: 2,
      ticketCode: 'FXP-0000-SAMPLE',
      isSample: true,
    );
  }

  final String id;
  final String eventName;
  final DateTime startAt;
  final DateTime endAt;

  /// `pending` | `confirmed` | `completed` | `cancelled` | …
  final String status;
  final String? city;
  final int guestCount;
  final String? ticketCode;

  /// The event package this booking was made from, so it can be booked again.
  /// Null for a booking made straight on a venue, gear or a service.
  final String? templateId;

  /// The event's host (its Event Foxer), to ask about the booking. Null on a
  /// sample and on a ticket saved before this was kept.
  final String? hostId;

  /// When an agreed but unpaid private booking is cancelled if it is still
  /// not paid (api#815): null while a Supplier is still deciding, once the
  /// time has passed, on a public event and on a saved copy.
  final DateTime? payBy;

  /// [payBy] while it still means something: the booking is unpaid and the
  /// time is ahead.
  DateTime? payByFrom(DateTime now) {
    final by = payBy;
    return status == 'pending' && by != null && by.isAfter(now) ? by : null;
  }

  /// The person already reviewed this booking.
  final bool hasReview;
  final bool isSample;

  /// Where the event is, for directions. The API gives them only for a
  /// confirmed booking; null before that, and null on an older API.
  final double? lat;
  final double? lng;

  /// The event's photo (the venue's, else the package's); null when it has
  /// none or on an older API.
  final String? imageUrl;

  /// The booked venue's name and "address, city". The API gives them only for
  /// a confirmed booking, like [lat] and [lng]. At a private Place, its name,
  /// and its address only while this person may see it.
  final String? venueName;
  final String? venueAddress;

  /// The event is at someone's private Place (api#840): where exactly is never
  /// saved on the phone.
  final bool isPrivatePlace;

  /// The Place's own directions, such as a gate code. Shown, never saved.
  final String? placeNotes;

  /// The saved copy of a ticket at a private Place: where exactly was left out
  /// and needs a connection.
  bool get isPlaceWithheldOffline => isPrivatePlace && cachedAt != null;

  /// This ticket without where its private Place is.
  Ticket withoutPlace() => Ticket(
        id: id,
        eventName: eventName,
        startAt: startAt,
        endAt: endAt,
        status: status,
        city: city,
        guestCount: guestCount,
        ticketCode: ticketCode,
        templateId: templateId,
        hostId: hostId,
        hasReview: hasReview,
        isSample: isSample,
        imageUrl: imageUrl,
        venueName: venueName,
        isPrivatePlace: isPrivatePlace,
        cachedAt: cachedAt,
      );

  static String? _placeAddress(Map<String, dynamic> place) {
    final line = _text(place['addressLine']);
    if (line == null) return null;
    return [line, _text(place['city'])].whereType<String>().join(', ');
  }

  static String? _text(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  /// Both coordinates are known.
  bool get hasPin => lat != null && lng != null;

  /// The last calendar day the booking runs on. The end is exclusive, so an
  /// evening ending at midnight is still the same day.
  DateTime get lastDay {
    final end = endAt.isAfter(startAt)
        ? endAt.subtract(const Duration(milliseconds: 1))
        : startAt;
    return DateTime(end.year, end.month, end.day);
  }

  /// It runs over more than one calendar day.
  bool get isMultiDay =>
      lastDay.isAfter(DateTime(startAt.year, startAt.month, startAt.day));

  /// The day for a ticket's Date: "Fri 20 Nov", or "20 – 22 Nov" (short, to
  /// fit) when it runs over several days.
  String dateLabel(String locale) {
    if (!isMultiDay) return DateFormat('EEE d MMM', locale).format(startAt);
    final last = lastDay;
    final sameMonth = startAt.year == last.year && startAt.month == last.month;
    final head = DateFormat(sameMonth ? 'd' : 'd MMM', locale).format(startAt);
    return '$head – ${DateFormat('d MMM', locale).format(last)}';
  }

  /// Set when this is the copy saved on the phone, not what the server just
  /// said: when it was saved.
  final DateTime? cachedAt;

  /// What is saved to show this ticket with no signal. Never where a private
  /// Place is: the right to see it can end while the phone is offline.
  Map<String, dynamic> toCache() => {
        'id': id,
        'eventName': eventName,
        'startAt': startAt.toUtc().toIso8601String(),
        'endAt': endAt.toUtc().toIso8601String(),
        'status': status,
        'city': city,
        'guestCount': guestCount,
        'ticketCode': ticketCode,
        'templateId': templateId,
        'hostId': hostId,
        'hasReview': hasReview,
        'lat': isPrivatePlace ? null : lat,
        'lng': isPrivatePlace ? null : lng,
        'imageUrl': imageUrl,
        'venueName': venueName,
        'venueAddress': isPrivatePlace ? null : venueAddress,
        'isPrivatePlace': isPrivatePlace,
      };

  /// Whole calendar days from [now] to the start; 0 is today.
  int daysUntil([DateTime? now]) {
    final today = now ?? DateTime.now();
    final a = DateTime(today.year, today.month, today.day);
    final b = DateTime(startAt.year, startAt.month, startAt.day);
    return b.difference(a).inDays;
  }

  @override
  List<Object?> get props => [
        id,
        eventName,
        startAt,
        endAt,
        status,
        city,
        guestCount,
        ticketCode,
        templateId,
        hostId,
        hasReview,
        isSample,
        lat,
        lng,
        imageUrl,
        venueName,
        venueAddress,
        isPrivatePlace,
        placeNotes,
        cachedAt,
        payBy,
      ];
}
