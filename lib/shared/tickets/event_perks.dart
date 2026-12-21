import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// A perk someone booked on an event can get there, as a ticket lists it:
/// what it is and what it costs in Tokens.
class EventPerk extends Equatable {
  const EventPerk({
    required this.id,
    required this.title,
    required this.tokenCost,
    this.description,
  });

  factory EventPerk.fromJson(Map<String, dynamic> json) => EventPerk(
        id: '${json['id']}',
        title: '${json['title'] ?? ''}'.trim(),
        description: (json['description'] as String?)?.trim(),
        tokenCost: (json['tokenCost'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String title;
  final String? description;
  final int tokenCost;

  @override
  List<Object?> get props => [id, title, description, tokenCost];
}

/// The perks of one event package, by its template id
/// (`GET /perks?templateId`).
// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final eventPerksProvider =
    FutureProvider.autoDispose.family<List<EventPerk>, String>(
  (ref, templateId) async {
    final body = await ref
        .watch(apiServiceProvider)
        .get(ApiEndpoints.perks, query: {'templateId': templateId});
    final data = body is Map ? body['data'] : null;
    final rows = data is Map ? data['perks'] : null;
    return [
      for (final row in rows is List ? rows : const [])
        if (row is Map) EventPerk.fromJson(row.cast<String, dynamic>()),
    ].where((p) => p.title.isNotEmpty).toList();
  },
);
