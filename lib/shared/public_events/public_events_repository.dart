import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/public_events/public_event.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';

/// Free public events (api#566): the list, one event, joining and leaving.
/// The server keeps every rule (full, own event, already a guest, started)
/// and its refusals are shown as they come.
class PublicEventsRepository {
  PublicEventsRepository(this._api);

  final ApiService _api;

  /// How many the list asks for; the server caps a page at 50.
  static const pageSize = 50;

  Future<List<PublicEvent>> list([
    PublicEventFilters filters = const PublicEventFilters(),
  ]) async {
    final body = await _api.get(
      ApiEndpoints.publicEvents,
      query: {'limit': pageSize, ...filters.toQuery()},
    );
    final data = body is Map ? body['data'] : null;
    if (data is! List) {
      throw const FormatException('Public events response is not a list');
    }
    return [
      for (final row in data)
        if (row is Map) PublicEvent.fromJson(row.cast<String, dynamic>()),
    ];
  }

  Future<PublicEvent> find(String id) async =>
      _event(await _api.get(ApiEndpoints.publicEvent(id)));

  /// Joins and returns the event with this person's ticket and the address.
  Future<PublicEvent> join(String id) async =>
      _event(await _api.post(ApiEndpoints.publicEventJoin(id)));

  Future<void> leave(String id) async {
    await _api.delete(ApiEndpoints.publicEventJoin(id));
  }

  /// Still going after it turned private, or not (api#577).
  Future<void> answer(String id, {required bool stay}) async {
    await _api.post(ApiEndpoints.publicEventAnswer(id), {'stay': stay});
  }

  static PublicEvent _event(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) {
      throw const FormatException('Public event response is not an object');
    }
    return PublicEvent.fromJson(data.cast<String, dynamic>());
  }
}

/// What the free events list is narrowed to (api#601): words in the name or
/// description, a city, and a range of days. Empty means everything.
class PublicEventFilters extends Equatable {
  const PublicEventFilters({
    this.query = '',
    this.city = '',
    this.from,
    this.to,
  });

  final String query;
  final String city;

  /// The first and last day to show, both included.
  final DateTime? from;
  final DateTime? to;

  bool get isEmpty =>
      query.trim().isEmpty && city.trim().isEmpty && from == null && to == null;

  PublicEventFilters copyWith({
    String? query,
    String? city,
    DateTime? Function()? from,
    DateTime? Function()? to,
  }) =>
      PublicEventFilters(
        query: query ?? this.query,
        city: city ?? this.city,
        from: from == null ? this.from : from(),
        to: to == null ? this.to : to(),
      );

  Map<String, Object> toQuery() {
    String day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    return {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (city.trim().isNotEmpty) 'city': city.trim(),
      if (from != null) 'from': day(from!),
      if (to != null) 'to': day(to!),
    };
  }

  @override
  List<Object?> get props => [query.trim(), city.trim(), from, to];
}

final publicEventsRepositoryProvider = Provider<PublicEventsRepository>(
  (ref) => PublicEventsRepository(ref.watch(apiServiceProvider)),
);

/// The free events to join; empty while public events are off (mobile#561).
final FutureProvider<List<PublicEvent>> publicEventsProvider =
    FutureProvider.autoDispose<List<PublicEvent>>((ref) async {
  ref.watch(currentUserIdProvider);
  if (!ref.watch(publicEventsEnabledProvider)) return const [];
  return ref.watch(publicEventsRepositoryProvider).list();
});

/// The list page, narrowed by [PublicEventFilters] (api#601).
// The family type has no public name to write; as elsewhere in the app.
// ignore: specify_nonobvious_property_types
final publicEventSearchProvider = FutureProvider.autoDispose
    .family<List<PublicEvent>, PublicEventFilters>((ref, filters) async {
  ref.watch(currentUserIdProvider);
  if (!ref.watch(publicEventsEnabledProvider)) return const [];
  return ref.watch(publicEventsRepositoryProvider).list(filters);
});

// The family type has no public name to write; as elsewhere in the app.
// ignore: specify_nonobvious_property_types
final publicEventProvider =
    FutureProvider.autoDispose.family<PublicEvent, String>((ref, id) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(publicEventsRepositoryProvider).find(id);
});

/// Joining and leaving, with the server's refusal as the message.
class PublicEventActions {
  PublicEventActions(this._ref);

  final Ref _ref;

  /// The joined event, or the reason it couldn't be joined.
  Future<({PublicEvent? event, String? error})> join(String id) async {
    try {
      final event = await _ref.read(publicEventsRepositoryProvider).join(id);
      _refresh(id);
      return (event: event, error: null);
    } on AppException catch (e) {
      _refresh(id);
      return (event: null, error: e.message);
    } on Object {
      return (event: null, error: '');
    }
  }

  /// null when left, or the reason it couldn't be.
  Future<String?> leave(String id) async {
    try {
      await _ref.read(publicEventsRepositoryProvider).leave(id);
      _refresh(id);
      return null;
    } on AppException catch (e) {
      return e.message;
    } on Object {
      return '';
    }
  }

  /// null when answered, or the reason it couldn't be.
  Future<String?> answer(String id, {required bool stay}) async {
    try {
      await _ref.read(publicEventsRepositoryProvider).answer(id, stay: stay);
      _refresh(id);
      return null;
    } on AppException catch (e) {
      return e.message;
    } on Object {
      return '';
    }
  }

  void _refresh(String id) {
    _ref
      ..invalidate(publicEventProvider(id))
      ..invalidate(publicEventsProvider);
  }
}

final publicEventActionsProvider =
    Provider<PublicEventActions>(PublicEventActions.new);
