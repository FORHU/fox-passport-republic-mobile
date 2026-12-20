import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/invitation/domain/invitation.dart';

/// Reads and answers a guest's invitation (api#569).
///
/// Always asks the server: what the guest answered by email, on the web or
/// here is the one record, and nothing kept on the phone is authoritative.
class InvitationRepository {
  InvitationRepository(this._api);

  final ApiService _api;

  /// The invitation as it stands now.
  Future<Invitation> load(InvitationSource source) async {
    final body = await _api.get(_readPath(source));
    return _parse(body);
  }

  /// Sends the answer and returns the invitation as it stands after it.
  /// Answering again with the same answer changes nothing.
  Future<Invitation> answer(
    InvitationSource source, {
    required bool accept,
  }) async {
    final status = accept ? 'accepted' : 'declined';
    final token = source.token;
    if (token != null) {
      // The link's answer comes back as the whole invitation.
      final body = await _api.patch(
        ApiEndpoints.invitationByTokenRespond(token),
        {'status': status},
      );
      return _parse(body);
    }
    // By guest id the answer comes back short, so read what it now says.
    await _api.patch(
      ApiEndpoints.invitationByGuestRespond(source.attendeeId!),
      {'status': status},
    );
    return load(source);
  }

  /// Links an invitation already accepted to the signed-in account (api#840).
  /// The API takes it as the same yes again, also once the event is on, so the
  /// guest isn't asked twice. With another email than the invited one it asks
  /// the host instead. Null when the account can do neither.
  Future<AccountLink?> link(InvitationSource source) async {
    const body = {'status': 'accepted'};
    final token = source.token;
    if (token == null) {
      await _api.patch(
        ApiEndpoints.invitationByGuestRespond(source.attendeeId!),
        body,
      );
      return AccountLink.linked;
    }
    final answer =
        await _api.patch(ApiEndpoints.invitationByTokenRespond(token), body);
    final now = _parse(answer);
    return now.hasAccount ? AccountLink.linked : now.address.accountLink;
  }

  String _readPath(InvitationSource source) => source.token != null
      ? ApiEndpoints.invitationByToken(source.token!)
      : ApiEndpoints.invitationByGuest(source.attendeeId!);

  Invitation _parse(Object? body) {
    final invitation = Invitation.tryParse(body is Map ? body['data'] : null);
    if (invitation == null) {
      throw const FormatException('Invitation response is not an invitation');
    }
    return invitation;
  }
}

final invitationRepositoryProvider = Provider<InvitationRepository>(
  (ref) => InvitationRepository(ref.watch(apiServiceProvider)),
);

/// The invitation, loaded fresh each time the screen opens (and again when
/// the app comes back to the foreground; see `InvitationPage`).
///
/// What it says depends on who is signed in, so another account starts over
/// rather than see what this one was sent. While an address is shown, or the
/// host was asked to approve the account, it is asked for again every minute:
/// the right to see it ends, and the answer comes (api#840). That goes
/// for a started event too, whose address comes with the 409.
///
/// Never retried on its own: a 404 or 409 is the answer, and retrying one kept
/// a guest at a spinner, or an address they had lost on screen. The page has
/// its own button for the rest.
// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final invitationProvider =
    FutureProvider.autoDispose.family<Invitation, InvitationSource>(
  (ref, source) async {
    ref.watch(authControllerProvider.select((s) => s.user?.id));
    void askAgainFor(InvitationAddress? address) {
      if (address?.line == null &&
          address?.accountLink != AccountLink.pending) {
        return;
      }
      final again = Timer(const Duration(minutes: 1), ref.invalidateSelf);
      ref.onDispose(again.cancel);
    }

    try {
      final invitation =
          await ref.watch(invitationRepositoryProvider).load(source);
      askAgainFor(invitation.address);
      return invitation;
    } on ServerException catch (e) {
      if (e.statusCode == 409) {
        askAgainFor(InvitationAddress.fromClosed(e.body));
      }
      rethrow;
    }
  },
  retry: (_, __) => null,
);
