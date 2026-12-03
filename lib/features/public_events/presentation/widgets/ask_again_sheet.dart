import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/public_agreements/public_agreements_repository.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/who_can_come_step.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';

/// "Ask again" after the venue owner didn't answer in time (screen 26 of the
/// public-events design). The old terms went with the request, so the
/// citizen fills in who can come again; sending asks everyone afresh.
/// Resolves to true once the request is sent.
Future<bool> showAskAgainSheet(
  BuildContext context, {
  required String bookingId,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.canvas,
    builder: (_) => AskAgainSheet(bookingId: bookingId),
  );
  return sent ?? false;
}

class AskAgainSheet extends ConsumerStatefulWidget {
  const AskAgainSheet({required this.bookingId, super.key});

  final String bookingId;

  @override
  ConsumerState<AskAgainSheet> createState() => _AskAgainSheetState();
}

class _AskAgainSheetState extends ConsumerState<AskAgainSheet> {
  EventVisibility? _terms;
  bool _busy = false;

  Future<void> _send(EventVisibility terms) async {
    setState(() => _busy = true);
    final error = await ref
        .read(publicAgreementActionsProvider)
        .askAgain(widget.bookingId, terms);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showTopToast(
        context,
        error.isEmpty ? context.l10n.agreementSendFailed : error,
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = bookingGuestsProvider(widget.bookingId);
    final guests = ref.watch(provider);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.9,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: guests.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
          error: (_, __) => AppStateView(
            kind: AppStateKind.error,
            title: l10n.agreementLoadError,
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(provider),
          ),
          data: (list) {
            final listed = list.guests.length;
            final room = math.max(0, list.capacity - listed);
            // Public from the start, with every free place open.
            final terms =
                _terms ?? EventVisibility(isPublic: true, openSpots: room);
            final ready = terms.isPublic && terms.fits(room);
            return Column(
              children: [
                Expanded(
                  child: WhoCanComeStep(
                    visibility: terms,
                    room: room,
                    listed: listed,
                    onChanged: (v) => setState(() => _terms = v),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: PrimaryButton(
                    key: const Key('ask-again-send'),
                    label: l10n.agreementSendRequest,
                    isLoading: _busy,
                    onPressed: ready && !_busy ? () => _send(terms) : null,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
