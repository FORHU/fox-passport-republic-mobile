import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';

/// Whether people can choose to make an event public. Off everywhere until
/// `bootstrap` turns it on from `PUBLIC_EVENTS` (mobile#561).
final publicEventsEnabledProvider = Provider<bool>((_) => false);

class VisibilityRepository {
  VisibilityRepository(this._api);

  final ApiService _api;

  Future<EventVisibility> fetch(String bookingId) async {
    final body = await _api.get(ApiEndpoints.bookingVisibility(bookingId));
    final data = body is Map ? body['data'] : null;
    if (data is! Map) {
      throw const FormatException('Visibility response is not an object');
    }
    return EventVisibility.fromJson(data.cast<String, dynamic>());
  }

  Future<void> save(String bookingId, EventVisibility visibility) async {
    await _api.put(
      ApiEndpoints.bookingVisibility(bookingId),
      visibility.toJson(),
    );
  }
}

final visibilityRepositoryProvider = Provider<VisibilityRepository>(
  (ref) => VisibilityRepository(ref.watch(apiServiceProvider)),
);

/// Who can come to one booking, for the citizen who booked it.
// The family type has no public name to write; as elsewhere in the app.
// ignore: specify_nonobvious_property_types
final bookingVisibilityProvider =
    FutureProvider.autoDispose.family<EventVisibility, String>(
  (ref, bookingId) {
    ref.watch(currentUserIdProvider);
    return ref.watch(visibilityRepositoryProvider).fetch(bookingId);
  },
);

/// A choice made while booking that the server doesn't have yet.
class UnsavedVisibility {
  const UnsavedVisibility(
    this.visibility, {
    this.saving = true,
    this.message = '',
  });

  final EventVisibility visibility;
  final bool saving;

  /// Why the last attempt failed; '' for a general message.
  final String message;
}

/// Saves the choice made while booking, once the booking exists. It stays
/// here, by booking id, until the server has it. Signing out forgets it.
class UnsavedVisibilityController
    extends Notifier<Map<String, UnsavedVisibility>> {
  @override
  Map<String, UnsavedVisibility> build() {
    ref.watch(currentUserIdProvider);
    return const {};
  }

  Future<void> save(String bookingId, EventVisibility visibility) async {
    // Private is what a booking already is.
    if (!visibility.isPublic || (state[bookingId]?.saving ?? false)) return;
    await _send(bookingId, visibility);
  }

  Future<void> retry(String bookingId) async {
    final unsaved = state[bookingId];
    if (unsaved == null || unsaved.saving) return;
    await _send(bookingId, unsaved.visibility);
  }

  Future<void> _send(String bookingId, EventVisibility visibility) async {
    state = {...state, bookingId: UnsavedVisibility(visibility)};
    try {
      await ref.read(visibilityRepositoryProvider).save(bookingId, visibility);
      if (!ref.mounted || !state.containsKey(bookingId)) return;
      state = {...state}..remove(bookingId);
    } on Object catch (e) {
      // Not there any more after signing out.
      if (!ref.mounted || !state.containsKey(bookingId)) return;
      state = {
        ...state,
        bookingId: UnsavedVisibility(
          visibility,
          saving: false,
          message: e is AppException ? e.message : '',
        ),
      };
    }
  }
}

final unsavedVisibilityProvider = NotifierProvider<UnsavedVisibilityController,
    Map<String, UnsavedVisibility>>(UnsavedVisibilityController.new);
