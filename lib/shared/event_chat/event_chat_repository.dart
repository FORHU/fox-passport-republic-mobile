import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';

/// The group chat of a booked event (api#645): the person who booked and the
/// guests who joined or accepted. It takes voice messages only.
class EventChatRepository {
  const EventChatRepository(this._api);

  final ApiService _api;

  /// The conversation's id, or null when there is no chat this person is in.
  Future<String?> find(String bookingId) async {
    try {
      final body = await _api.get(ApiEndpoints.bookingChat(bookingId));
      final data = body is Map ? body['data'] : null;
      final id = data is Map ? data['conversationId'] : null;
      return id is String ? id : null;
    } on ServerException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }
}

final eventChatRepositoryProvider = Provider<EventChatRepository>(
  (ref) => EventChatRepository(ref.watch(apiServiceProvider)),
);

/// Not retried: the card that reads it just stays away when this fails.
// The family type has no public name to write; as elsewhere in the app.
// ignore: specify_nonobvious_property_types
final eventChatProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, bookingId) {
    ref.watch(currentUserIdProvider);
    return ref.watch(eventChatRepositoryProvider).find(bookingId);
  },
  retry: (_, __) => null,
);
