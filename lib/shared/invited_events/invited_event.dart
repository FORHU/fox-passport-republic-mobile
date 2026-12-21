import 'package:equatable/equatable.dart';

/// Which half of the list: events still to end, or over.
enum InvitedWhen { upcoming, past }

/// Where a guest stands with an event (api#844).
enum InvitedState {
  /// No answer yet.
  invited,
  going,
  declined,
  checkedIn,

  /// They asked for an invitation sent to another email.
  awaitingHost,

  /// The host said no to that.
  hostDeclined,
  cancelled,

  /// One this version doesn't know: shown without a status.
  unknown;

  static InvitedState parse(Object? value) => switch (value) {
        'invited' => invited,
        'going' => going,
        'declined' => declined,
        'checked_in' => checkedIn,
        'awaiting_host' => awaitingHost,
        'host_declined' => hostDeclined,
        'cancelled' => cancelled,
        _ => unknown,
      };
}

/// An event this person is a guest at. Its private address is never here: the
/// API sends only the place's name and city.
class InvitedEvent extends Equatable {
  const InvitedEvent({
    required this.state,
    required this.startAt,
    required this.endAt,
    this.attendeeId,
    this.eventName,
    this.placeName,
    this.city,
    this.hostFirstName,
    this.canAnswer = false,
  });

  /// Null when [json] isn't one.
  static InvitedEvent? tryParse(Object? json) {
    if (json is! Map) return null;
    final startAt = DateTime.tryParse('${json['startAt']}');
    final endAt = DateTime.tryParse('${json['endAt']}');
    if (startAt == null || endAt == null) return null;
    String? text(Object? v) => v is String && v.isNotEmpty ? v : null;
    final event = json['event'];
    final place = json['place'];
    return InvitedEvent(
      state: InvitedState.parse(json['state']),
      startAt: startAt.toLocal(),
      endAt: endAt.toLocal(),
      attendeeId: text(json['attendeeId']),
      eventName: event is Map ? text(event['name']) : null,
      placeName: place is Map ? text(place['name']) : null,
      city: place is Map ? text(place['city']) : null,
      hostFirstName: text(json['hostFirstName']),
      canAnswer: json['canAnswer'] == true,
    );
  }

  final InvitedState state;
  final DateTime startAt;
  final DateTime endAt;

  /// Opens the invitation. Null while the account only asked for it.
  final String? attendeeId;
  final String? eventName;
  final String? placeName;
  final String? city;
  final String? hostFirstName;
  final bool canAnswer;

  /// The door scans this guest: they said yes and the event isn't over.
  bool showsQrAt(DateTime now) =>
      state == InvitedState.going && endAt.isAfter(now);

  @override
  List<Object?> get props => [
        state,
        startAt,
        endAt,
        attendeeId,
        eventName,
        placeName,
        city,
        hostFirstName,
        canAnswer,
      ];
}
