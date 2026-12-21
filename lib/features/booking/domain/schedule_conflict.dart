/// Something the person already has booked over the days they are choosing.
class ScheduleConflict {
  const ScheduleConflict({required this.type, required this.title});

  factory ScheduleConflict.fromJson(Map<String, dynamic> json) =>
      ScheduleConflict(
        type: '${json['type']}',
        title: '${json['title'] ?? ''}'.trim(),
      );

  /// `venue`, `event`, `asset` or `service`.
  final String type;
  final String title;
}
