import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/shared/guests/guest.dart';

/// Reads and changes a booking's guest list (mobile#559).
class GuestsRepository {
  GuestsRepository(this._api, this._userId);

  final ApiService _api;
  final String? _userId;

  Future<BookingGuests> fetch(String bookingId) async {
    final body = await _api.get(ApiEndpoints.bookingById(bookingId));
    final data = body is Map ? (body['data'] ?? body) : null;
    if (data is! Map) throw const FormatException('No booking in the response');
    return BookingGuests.fromJson(data.cast<String, dynamic>(), _userId);
  }

  Future<void> add(String bookingId, Guest guest) async {
    await _api.post(ApiEndpoints.bookingAttendees(bookingId), guest.toJson());
  }

  Future<void> remove(String guestId) async {
    await _api.delete(ApiEndpoints.bookingAttendee(guestId));
  }

  /// Sends a guest a new invitation link; the old one stops working.
  Future<void> resend(String guestId) async {
    await _api.post(ApiEndpoints.bookingGuestResend(guestId));
  }

  /// Closes the list, so the host sees who is coming, or opens it again.
  Future<void> setLocked(String bookingId, {required bool locked}) async {
    await _api.post(
      locked
          ? ApiEndpoints.bookingCloseGuests(bookingId)
          : ApiEndpoints.bookingReopenGuests(bookingId),
    );
  }

  /// Checks a guest in at the door by the code on their own ticket, and
  /// returns their name when the server gives it.
  Future<String?> checkIn(String ticketCode) async {
    final body = await _api.patch(ApiEndpoints.bookingAttendeeCheckIn, {
      'ticketCode': ticketCode.trim(),
    });
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final name = Guest.fromJson(data.cast<String, dynamic>()).name;
    return name.isEmpty ? null : name;
  }

  /// Adds [guests] to a booking. A [retry] first reads what is already there
  /// and sends only the rest: the attempt before may have saved some of them,
  /// or all of them with the answer lost on the way.
  Future<void> addAll(
    String bookingId,
    List<Guest> guests, {
    bool retry = false,
  }) async {
    var rest = guests;
    if (retry) {
      rest = guestsNotIn((await fetch(bookingId)).guests, guests);
    }
    if (rest.isEmpty) return;
    await _api.put(ApiEndpoints.bookingAttendees(bookingId), {
      'attendees': [for (final g in rest) g.toJson()],
    });
  }
}

final guestsRepositoryProvider = Provider<GuestsRepository>(
  (ref) => GuestsRepository(
    ref.watch(apiServiceProvider),
    ref.watch(currentUserIdProvider),
  ),
);

/// What to tell the person about [error]: the server's own words, or '' when
/// it gave none, for the screen's general message.
String _messageOf(Object error) => error is AppException ? error.message : '';

/// One booking's guest list, and changes to it. Each change returns null when
/// it worked, else what to say ('' for a general message).
class BookingGuestsController extends AsyncNotifier<BookingGuests> {
  BookingGuestsController(this.bookingId);

  final String bookingId;

  @override
  Future<BookingGuests> build() =>
      ref.watch(guestsRepositoryProvider).fetch(bookingId);

  Future<String?> add(Guest guest) =>
      _change((repo) => repo.add(bookingId, guest));

  Future<String?> remove(Guest guest) async {
    final id = guest.id;
    if (id == null) return '';
    return _change((repo) => repo.remove(id));
  }

  /// Sends the guest's invitation again. Gives the error to say ('' for a
  /// general message), or null when it went.
  Future<String?> resend(Guest guest) async {
    final id = guest.id;
    if (id == null) return '';
    return _change((repo) => repo.resend(id));
  }

  Future<String?> setLocked({required bool locked}) =>
      _change((repo) => repo.setLocked(bookingId, locked: locked));

  /// Checks a guest in by their own code, then reads the list again. Gives
  /// the guest's name when it worked, else the error: what to say ('' for a
  /// general message).
  Future<({String? name, String? error})> checkIn(String ticketCode) async {
    String? name;
    final error = await _change(
      (repo) async => name = await repo.checkIn(ticketCode),
    );
    return (name: error == null ? name : null, error: error);
  }

  Future<String?> _change(
    Future<void> Function(GuestsRepository repo) change,
  ) async {
    final repo = ref.read(guestsRepositoryProvider);
    try {
      await change(repo);
    } on Object catch (e) {
      return _messageOf(e);
    }
    if (!ref.mounted) return null;
    // The change is made; wait for the list that has it, so nobody acts on
    // the old one. If that read fails the page says so.
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      return null;
    }
    return null;
  }
}

// The family type is long and adds nothing here, so it is left inferred.
// ignore: specify_nonobvious_property_types
final bookingGuestsProvider = AsyncNotifierProvider.autoDispose
    .family<BookingGuestsController, BookingGuests, String>(
  BookingGuestsController.new,
);

/// Guests picked while booking that the server doesn't have yet.
class UnsavedGuests {
  const UnsavedGuests(this.guests, {this.saving = true, this.message = ''});

  final List<Guest> guests;
  final bool saving;

  /// Why the last attempt failed; '' for a general message.
  final String message;
}

/// Saves the guests picked while booking, once the booking exists. They stay
/// here, by booking id, until the server has them, so a failed save can be
/// tried again from the booking later. Signing out forgets them.
class UnsavedGuestsController extends Notifier<Map<String, UnsavedGuests>> {
  @override
  Map<String, UnsavedGuests> build() {
    ref.watch(currentUserIdProvider);
    return const {};
  }

  Future<void> save(String bookingId, List<Guest> guests) async {
    if (guests.isEmpty || (state[bookingId]?.saving ?? false)) return;
    await _send(bookingId, guests, retry: false);
  }

  Future<void> retry(String bookingId) async {
    final unsaved = state[bookingId];
    if (unsaved == null || unsaved.saving) return;
    await _send(bookingId, unsaved.guests, retry: true);
  }

  Future<void> _send(
    String bookingId,
    List<Guest> guests, {
    required bool retry,
  }) async {
    state = {...state, bookingId: UnsavedGuests(guests)};
    try {
      await ref
          .read(guestsRepositoryProvider)
          .addAll(bookingId, guests, retry: retry);
      if (!ref.mounted || !state.containsKey(bookingId)) return;
      state = {...state}..remove(bookingId);
      ref.invalidate(bookingGuestsProvider(bookingId));
    } on Object catch (e) {
      // Not there any more after signing out.
      if (!ref.mounted || !state.containsKey(bookingId)) return;
      state = {
        ...state,
        bookingId: UnsavedGuests(guests, saving: false, message: _messageOf(e)),
      };
    }
  }
}

final unsavedGuestsProvider =
    NotifierProvider<UnsavedGuestsController, Map<String, UnsavedGuests>>(
  UnsavedGuestsController.new,
);
