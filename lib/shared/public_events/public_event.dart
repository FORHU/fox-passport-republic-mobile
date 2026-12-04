/// A free public event a citizen can join (api#566): what the server lets
/// anyone see, plus the ticket and full address once this person has joined.
class PublicEvent {
  const PublicEvent({
    required this.id,
    required this.name,
    required this.description,
    required this.startAt,
    required this.endAt,
    required this.spotsLeft,
    this.placeName,
    this.city,
    this.hostFirstName,
    this.joined = false,
    this.ticketCode,
    this.address,
    this.isPublic = true,
    this.askedToStay = false,
    this.stays,
    this.houseRules,
    this.photoUrl,
  });

  factory PublicEvent.fromJson(Map<String, dynamic> json) {
    String? text(Object? v) =>
        v is String && v.trim().isNotEmpty ? v.trim() : null;
    final start = DateTime.tryParse('${json['startAt']}');
    if (start == null) {
      throw const FormatException('Public event has no start');
    }
    final spots = json['spotsLeft'];
    return PublicEvent(
      id: '${json['id']}',
      name: text(json['name']) ?? '',
      description: text(json['description']) ?? '',
      startAt: start.toLocal(),
      endAt: DateTime.tryParse('${json['endAt']}')?.toLocal(),
      spotsLeft: spots is num ? spots.toInt() : 0,
      placeName: text(json['placeName']),
      city: text(json['city']),
      hostFirstName: text(json['hostFirstName']),
      joined: json['joined'] == true,
      ticketCode: text(json['ticketCode']),
      address: text(json['address']),
      isPublic: json['isPublic'] != false,
      askedToStay: json['askedToStay'] == true,
      stays: json['stays'] is bool ? json['stays'] as bool : null,
      houseRules: text(json['houseRules']),
      photoUrl: text(json['photoUrl']),
    );
  }

  final String id;
  final String name;
  final String description;
  final DateTime startAt;
  final DateTime? endAt;
  final int spotsLeft;
  final String? placeName;
  final String? city;
  final String? hostFirstName;

  /// This person is on the guest list from the public list.
  final bool joined;

  /// Their own ticket, only once they joined.
  final String? ticketCode;

  /// The full address, only once they joined.
  final String? address;

  /// Still public; false once the citizen who booked made it private.
  final bool isPublic;

  /// Asked whether they still go after it turned private, no answer yet.
  final bool askedToStay;

  /// Their answer once given: true = still going.
  final bool? stays;

  /// House rules agreed with the venue owner, if any.
  final String? houseRules;

  /// The package's photo, else the venue's; null when neither has one.
  final String? photoUrl;

  bool get isFull => spotsLeft < 1;

  /// "The Glass Pavilion, Quezon City", or whichever of the two is known.
  String? get where {
    final parts = [placeName, city].whereType<String>().toList();
    return parts.isEmpty ? null : parts.join(', ');
  }
}
