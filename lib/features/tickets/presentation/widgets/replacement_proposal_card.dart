import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/pay_by_line.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/messages/direct_chat_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/tickets/event_edit_proposal.dart';
import 'package:flutter_template/shared/tickets/event_edit_proposals_repository.dart';
import 'package:flutter_template/shared/tickets/replacement_status.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// A booked event that lost a Supplier: the host's proposed replacement for
/// the citizen to accept or decline, or, with none waiting, by when the host
/// must replace it before a full-refund cancel opens. Shows nothing when
/// nothing needs replacing, and stays out of the way while it loads or if it
/// can't be read. "Ask the host" opens a chat with [hostId] when it is known.
class ReplacementProposalCard extends ConsumerStatefulWidget {
  const ReplacementProposalCard({
    required this.bookingId,
    this.hostId,
    this.payBy,
    super.key,
  });

  final String bookingId;

  /// When the booking is cancelled if still unpaid (api#815); shown under
  /// Pay. Null shows nothing.
  final DateTime? payBy;

  /// The event's host; null hides "Ask the host".
  final String? hostId;

  @override
  ConsumerState<ReplacementProposalCard> createState() =>
      _ReplacementProposalCardState();
}

class _ReplacementProposalCardState
    extends ConsumerState<ReplacementProposalCard> {
  bool _busy = false;
  bool _opening = false;

  /// The host to ask, unless unknown or the person looking is the host.
  String? get _host {
    final host = widget.hostId;
    if (host == null || host.isEmpty) return null;
    return host == ref.watch(currentUserIdProvider) ? null : host;
  }

  /// Opens (or finds) the one-to-one chat with the host.
  Future<void> _askHost(String hostId) async {
    final l10n = context.l10n;
    setState(() => _opening = true);
    try {
      final id =
          await ref.read(directChatRepositoryProvider).startWithUser(hostId);
      if (mounted) unawaited(context.push(RouteNames.chat(id)));
    } on Object catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException && e.message.isNotEmpty
              ? e.message
              : l10n.messageStartFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Widget? _askHostButton() {
    final host = _host;
    if (host == null) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        key: const ValueKey('replacementAskHost'),
        onPressed: _opening ? null : () => unawaited(_askHost(host)),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
        label: Text(context.l10n.replacementAskHost),
      ),
    );
  }

  void _refresh() => ref
    ..invalidate(openProposalProvider(widget.bookingId))
    ..invalidate(replacementStatusProvider(widget.bookingId));

  Future<void> _answer(EventEditProposal p, {required bool accept}) async {
    final l10n = context.l10n;
    final repo = ref.read(eventEditProposalsRepositoryProvider);
    setState(() => _busy = true);
    try {
      if (accept) {
        final result = await repo.accept(p.id);
        // A paid booking whose total goes up pays the difference first; the
        // change applies once the API has checked that payment.
        if (result.paymentRequired) {
          if (!result.alreadyPaid) {
            await ref.read(paymentGatewayProvider).pay(
                  clientSecret: result.clientSecret,
                  amount: result.amount,
                  currency: kBaseCurrency,
                );
          }
          await repo.confirmPayment(p.id);
        }
      } else {
        await repo.decline(p.id);
      }
      ref
        ..invalidate(openProposalProvider(widget.bookingId))
        ..invalidate(replacementStatusProvider(widget.bookingId))
        ..invalidate(upcomingTicketsProvider);
      if (!mounted) return;
      showTopToast(
        context,
        accept
            ? (p.isReschedule
                ? l10n.proposalNewDateAccepted
                : l10n.proposalAccepted)
            : l10n.proposalDeclined,
      );
    } on PaymentsUnavailable {
      _refresh();
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on PaymentCancelled {
      // Nothing was charged; the proposal waits, ready to pay again.
      _refresh();
      if (mounted) showTopToast(context, l10n.bookPaymentCancelled);
    } on Object catch (e) {
      // It may have expired or been withdrawn meanwhile; show it as it is now.
      ref
        ..invalidate(openProposalProvider(widget.bookingId))
        ..invalidate(replacementStatusProvider(widget.bookingId));
      if (!mounted) return;
      showTopToast(
        context,
        e is AppException && e.message.isNotEmpty
            ? e.message
            : l10n.requestActionFailed,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Pays an unpaid booking once no Supplier is left to answer.
  Future<void> _pay(ReplacementStatus status) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(paymentsRepositoryProvider).payBooking(
            bookingId: widget.bookingId,
            amount: status.totalAmount,
            currency: kBaseCurrency,
          );
      ref
        ..invalidate(replacementStatusProvider(widget.bookingId))
        ..invalidate(upcomingTicketsProvider);
      if (mounted) showTopToast(context, l10n.ticketPaid);
    } on PaymentsUnavailable {
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on PaymentCancelled {
      if (mounted) showTopToast(context, l10n.bookPaymentCancelled);
    } on Object catch (e) {
      // A Supplier may have been asked since; show the booking as it is now.
      ref.invalidate(replacementStatusProvider(widget.bookingId));
      if (mounted) {
        showTopToast(
          context,
          e is AppException && e.message.isNotEmpty
              ? e.message
              : l10n.bookFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(replacementStatusProvider(widget.bookingId)).value;
    if (status == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status.needsReplacement)
          _replacement(status)
        // A new date can be proposed when nothing needs replacing.
        else if (ref.watch(openProposalProvider(widget.bookingId)).value
            case final p? when p.isReschedule)
          _proposalView(status, p, null),
        // ADR 0010: Suppliers asked first answer before the citizen can pay.
        if (status.unpaid && status.awaitingConfirmation > 0)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.hourglass_bottom_rounded,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.ticketAwaitingSuppliers(status.awaitingConfirmation),
                    style: AppTypography.body(
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (status.payable)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton(
              onPressed: _busy ? null : () => unawaited(_pay(status)),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.canvas,
              ),
              child: Text(
                l10n.ticketPayNow(
                  formatMoney(
                    status.totalAmount,
                    kBaseCurrency,
                    locale: locale,
                  ),
                ),
              ),
            ),
          ),
        if (status.payable && widget.payBy != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: PayByLine(payBy: widget.payBy!, note: true),
          ),
      ],
    );
  }

  Widget _replacement(ReplacementStatus status) {
    // Proposals are only asked for when the status says one is waiting.
    final proposal = status.hasProposal
        ? ref.watch(openProposalProvider(widget.bookingId)).value
        : null;
    final ask = _askHostButton();
    if (proposal == null) {
      return _ReplacementNotice(
        status: status,
        suppliers:
            ref.watch(bookingSuppliersProvider(widget.bookingId)).value ??
                const [],
        askHost: ask,
      );
    }
    return _proposalView(status, proposal, ask);
  }

  /// A proposal waiting for the citizen: a replacement Supplier or a new date.
  Widget _proposalView(
    ReplacementStatus status,
    EventEditProposal proposal,
    Widget? ask,
  ) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final delta = proposal.priceDelta;
    final amount = formatMoney(delta.abs(), kBaseCurrency, locale: locale);
    // A paid booking settles the difference: paid on accepting, or refunded.
    final paid = !status.unpaid;
    final price = delta > 0
        ? l10n.proposalPriceUp(amount)
        : delta < 0
            ? (paid
                ? l10n.proposalRefundBack(amount)
                : l10n.proposalPriceDown(amount))
            : l10n.proposalPriceSame;
    final acceptLabel = paid && delta > 0
        ? (proposal.awaitingPayment
            ? l10n.proposalPayDifference(amount)
            : l10n.proposalAcceptAndPay(amount))
        : l10n.proposalAccept;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.warning),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  proposal.isReschedule
                      ? Icons.edit_calendar_outlined
                      : Icons.swap_horiz_rounded,
                  size: 20,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    proposal.isReschedule
                        ? l10n.proposalNewDateTitle
                        : l10n.proposalTitle,
                    style: AppTypography.display(size: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              proposal.isReschedule
                  ? l10n.proposalNewDateBody(
                      _when(proposal.proposedStartAt, locale),
                      _when(proposal.previousStartAt, locale),
                    )
                  : l10n.proposalBody(proposal.replacesName, proposal.itemName),
              key: const Key('proposal-body'),
              style: AppTypography.body(),
            ),
            if (proposal.note != null) ...[
              const SizedBox(height: 6),
              Text(
                '"${proposal.note}"',
                style: AppTypography.body(
                  size: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              price,
              style: AppTypography.body(size: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 10),
            _Explainer(
              title: l10n.replacementIfAcceptTitle,
              body: l10n.replacementIfAcceptBody,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => unawaited(_answer(proposal, accept: false)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: Text(l10n.proposalDecline),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _busy
                        ? null
                        : () => unawaited(_answer(proposal, accept: true)),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.canvas,
                    ),
                    child: Text(
                      acceptLabel,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            if (ask != null) ask,
          ],
        ),
      ),
    );
  }
}

/// A Supplier dropped out and no proposal is waiting: says by when the host
/// must replace it, or that the citizen may now cancel for a full refund.
class _ReplacementNotice extends StatelessWidget {
  const _ReplacementNotice({
    required this.status,
    this.suppliers = const [],
    this.askHost,
  });

  final ReplacementStatus status;

  /// Every Supplier and where each stands; empty while it loads or if it
  /// can't be read, and then the list is left out.
  final List<SupplierLine> suppliers;

  /// "Ask the host", when there is a host to ask.
  final Widget? askHost;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final items = status.items.map((i) => i.itemName).join(', ');
    final when = status.replaceBy == null
        ? null
        : DateFormat('EEE d MMM, h:mm a', locale).format(status.replaceBy!);
    final color = status.fullRefund ? AppColors.error : AppColors.warning;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: color),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.schedule_rounded, size: 20, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.replacementNoticeTitle,
                        style: AppTypography.display(size: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status.fullRefund || when == null
                            ? l10n.replacementNoticeFullRefund
                            : l10n.replacementNoticeBody(items, when),
                        style: AppTypography.body(
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (suppliers.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.replacementSuppliers,
                style: AppTypography.display(size: 14),
              ),
              for (final line in suppliers) _SupplierRow(line: line),
            ],
            if (!status.fullRefund) ...[
              const SizedBox(height: 12),
              _Explainer(
                title: l10n.replacementNextTitle,
                body: l10n.replacementNextSteps,
              ),
            ],
            if (askHost != null) askHost!,
          ],
        ),
      ),
    );
  }
}

/// One Supplier and where it stands: Agreed, Waiting or Can't make it.
class _SupplierRow extends StatelessWidget {
  const _SupplierRow({required this.line});

  final SupplierLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (line.standing) {
      SupplierStanding.agreed => (
          l10n.replacementSupplierAgreed,
          AppColors.success,
        ),
      SupplierStanding.waiting => (
          l10n.replacementSupplierWaiting,
          AppColors.warning,
        ),
      SupplierStanding.cantMakeIt => (
          l10n.replacementSupplierOut,
          AppColors.error,
        ),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(line.name, style: AppTypography.body(size: 13)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: AppTypography.button(size: 11, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// A short "what this means" note in a tinted box.
class _Explainer extends StatelessWidget {
  const _Explainer({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.display(size: 13)),
          const SizedBox(height: 4),
          Text(
            body,
            style: AppTypography.body(size: 12.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// "Sat, Mar 9, 2030, 6:00 PM", or a dash when the API sent no date.
String _when(DateTime? at, String locale) =>
    at == null ? '–' : DateFormat.yMMMEd(locale).add_jm().format(at);
