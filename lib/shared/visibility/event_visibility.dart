import 'package:equatable/equatable.dart';

/// Who can come to a booked event (mobile#561): private, the default, or
/// public with what people would see. What was typed is kept when switching
/// back to private.
class EventVisibility extends Equatable {
  const EventVisibility({
    this.isPublic = false,
    this.name = '',
    this.description = '',
    this.openSpots = 0,
    this.leftCount = 0,
  });

  /// As `GET /bookings/:id/visibility` answers.
  factory EventVisibility.fromJson(Map<String, dynamic> json) =>
      EventVisibility(
        isPublic: json['visibility'] == 'public',
        name: '${json['name'] ?? ''}',
        description: '${json['description'] ?? ''}',
        openSpots: (json['openSpots'] as num?)?.toInt() ?? 0,
        leftCount: (json['leftCount'] as num?)?.toInt() ?? 0,
      );

  /// The API's limits.
  static const minName = 3;
  static const maxName = 100;
  static const maxDescription = 1000;

  final bool isPublic;
  final String name;
  final String description;
  final int openSpots;

  /// How many left the public event on their own (api#601). Read only:
  /// never sent back when saving.
  final int leftCount;

  /// It can be booked like this when [room] places are not on the guest list.
  bool fits(int room) =>
      !isPublic ||
      (name.trim().length >= minName &&
          description.trim().isNotEmpty &&
          openSpots >= 1 &&
          openSpots <= room);

  EventVisibility copyWith({
    bool? isPublic,
    String? name,
    String? description,
    int? openSpots,
  }) =>
      EventVisibility(
        isPublic: isPublic ?? this.isPublic,
        name: name ?? this.name,
        description: description ?? this.description,
        openSpots: openSpots ?? this.openSpots,
      );

  Map<String, dynamic> toJson() => isPublic
      ? {
          'visibility': 'public',
          'name': name.trim(),
          'description': description.trim(),
          'openSpots': openSpots,
        }
      : {'visibility': 'private'};

  @override
  List<Object?> get props => [isPublic, name, description, openSpots];
}
