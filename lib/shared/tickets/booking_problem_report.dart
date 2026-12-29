class BookingProblemReport {
  const BookingProblemReport({
    required this.id,
    required this.details,
    required this.status,
    required this.createdAt,
    this.decision,
  });

  factory BookingProblemReport.fromJson(Map<String, dynamic> json) =>
      BookingProblemReport(
        id: '${json['id'] ?? ''}',
        details: '${json['details'] ?? ''}',
        status: '${json['status'] ?? 'open'}',
        createdAt: DateTime.tryParse('${json['createdAt']}')?.toLocal(),
        decision: (json['decision'] as String?)?.trim(),
      );

  final String id;
  final String details;
  final String status;
  final DateTime? createdAt;
  final String? decision;
}
