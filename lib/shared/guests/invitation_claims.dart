import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Someone asking to use a guest's invitation from another account than the
/// one it was sent to (api#840). The person who booked decides.
class InvitationClaim extends Equatable {
  const InvitationClaim({
    required this.id,
    required this.guestName,
    required this.requesterName,
    this.requesterEmail,
  });

  static InvitationClaim? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final requester = json['requester'];
    if (id is! String || id.isEmpty || requester is! Map) return null;
    final email = requester['email'];
    return InvitationClaim(
      id: id,
      guestName: '${json['guestName'] ?? ''}',
      requesterName: '${requester['name'] ?? ''}',
      requesterEmail: email is String && email.isNotEmpty ? email : null,
    );
  }

  final String id;
  final String guestName;
  final String requesterName;

  /// Masked: it belongs to someone else.
  final String? requesterEmail;

  @override
  List<Object?> get props => [id, guestName, requesterName, requesterEmail];
}

/// The requests waiting on one booking, read again every minute: they come
/// from other people. Not retried: an API without them yet has none.
// The family type is not exported by flutter_riverpod, so it is inferred.
// ignore: specify_nonobvious_property_types
final invitationClaimsProvider =
    FutureProvider.autoDispose.family<List<InvitationClaim>, String>(
  (ref, bookingId) async {
    final again = Timer(const Duration(minutes: 1), ref.invalidateSelf);
    ref.onDispose(again.cancel);
    return ref.watch(guestsRepositoryProvider).claims(bookingId);
  },
  retry: (_, __) => null,
);

/// The requests, on the guest list of the person who booked. Nothing is shared
/// until they approve, so each card says what approving gives away.
class InvitationClaimsSection extends ConsumerStatefulWidget {
  const InvitationClaimsSection({required this.bookingId, super.key});

  final String bookingId;

  @override
  ConsumerState<InvitationClaimsSection> createState() =>
      _InvitationClaimsSectionState();
}

class _InvitationClaimsSectionState
    extends ConsumerState<InvitationClaimsSection> {
  String? _deciding;

  Future<void> _decide(InvitationClaim claim, {required bool approve}) async {
    if (_deciding != null) return;
    setState(() => _deciding = claim.id);
    final l10n = context.l10n;
    String message;
    try {
      await ref
          .read(guestsRepositoryProvider)
          .decideClaim(claim.id, approve: approve);
      message = approve
          ? l10n.claimApproved(claim.requesterName, claim.guestName)
          : l10n.claimDeclined;
    } on ServerException catch (e) {
      message = e.message.isEmpty ? l10n.claimFailed : e.message;
    } on Exception {
      message = l10n.claimFailed;
    }
    if (!mounted) return;
    setState(() => _deciding = null);
    // Also after a refusal: it was answered already, or is over.
    ref
      ..invalidate(invitationClaimsProvider(widget.bookingId))
      ..invalidate(bookingGuestsProvider(widget.bookingId));
    showTopToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final claims =
        ref.watch(invitationClaimsProvider(widget.bookingId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final claim in claims) _card(context, claim),
        if (claims.isNotEmpty) const SizedBox(height: 16),
      ],
    );
  }

  Widget _card(BuildContext context, InvitationClaim claim) {
    final l10n = context.l10n;
    final email = claim.requesterEmail;
    final who =
        email == null ? claim.requesterName : '${claim.requesterName} ($email)';
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.claimTitle(claim.guestName),
            style: AppTypography.display(),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.claimBody(who, claim.guestName),
            style: AppTypography.body(),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: l10n.claimApprove,
            isLoading: _deciding == claim.id,
            onPressed: _deciding != null
                ? null
                : () => unawaited(_decide(claim, approve: true)),
          ),
          const SizedBox(height: 8),
          SecondaryButton(
            label: l10n.claimDecline,
            onPressed: _deciding != null
                ? null
                : () => unawaited(_decide(claim, approve: false)),
          ),
        ],
      ),
    );
  }
}
