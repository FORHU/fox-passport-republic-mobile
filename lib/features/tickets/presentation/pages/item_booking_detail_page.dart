import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/change_price_rows.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// One gear or service booking, for the citizen who booked it or the
/// Supplier whose listing it is (the web's fulfilment pass).
///
/// The citizen can say it arrived, report a problem, and pay the difference
/// on an approved change. The Supplier can answer a change request and
/// cancel when they can't deliver, which refunds the citizen in full.
class ItemBookingDetailPage extends ConsumerWidget {
  const ItemBookingDetailPage({
    required this.kind,
    required this.bookingId,
    super.key,
  });

  /// `asset` or `service`.
  final String kind;
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (kind, bookingId);
    final booking = ref.watch(itemBookingProvider(key));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.itemPassTitle)),
      body: booking.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.itemPassNotFound,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(itemBookingProvider(key)),
        ),
        data: (b) => RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(itemBookingProvider(key))
              ..invalidate(itemEditRequestProvider(key));
            await ref.read(itemBookingProvider(key).future);
          },
          child: _Body(booking: b),
        ),
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.booking});

  final ItemBookingRecord booking;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _cancelling = false;

  /// The API has said it is cancelled, though the page may still hold the
  /// booking as it was until the reload arrives.
  bool _cancelled = false;

  ItemBookingRecord get booking => widget.booking;

  (String, String) get _key => (booking.kind, booking.id);

  void _refreshCancellationData(ProviderContainer container) {
    container
      ..invalidate(itemBookingProvider(_key))
      ..invalidate(itemEditRequestProvider(_key))
      ..invalidate(myItemBookingsProvider)
      ..invalidate(upcomingTicketsProvider)
      ..invalidate(pastTicketsProvider)
      ..invalidate(receivedItemBookingsProvider);
  }

  Future<void> _cancel(BuildContext context) async {
    if (_cancelling) return;
    setState(() => _cancelling = true);
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = context.l10n;
    // Held now, so the outcome is told even if the page closes meanwhile.
    final overlay = Overlay.of(context, rootOverlay: true);
    final repository = container.read(itemBookingsRepositoryProvider);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.itemCitizenCancelTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.itemCitizenCancelIntro),
                const SizedBox(height: 12),
                Text(
                  l10n.itemCitizenCancelPolicyHeading,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (booking.cancellationTerms.hasNoPolicy)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      booking.cancellationTerms.hasSnapshot
                          ? l10n.itemCitizenCancelNoPolicySnapshot
                          : l10n.itemCitizenCancelLegacyNoPolicy,
                    ),
                  )
                else ...[
                  if (!booking.cancellationTerms.hasSnapshot)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(l10n.itemCitizenCancelLegacyPolicy),
                    ),
                  if (booking.cancellationTerms.name case final name?)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(name),
                    ),
                  for (final rule in booking.cancellationTerms.rules)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l10n.itemCitizenCancelPolicyRule(
                          rule.hoursBeforeEvent,
                          rule.refundPercent,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(l10n.itemCitizenCancelNoMatchingRule),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.itemCitizenCancelKeep),
            ),
            FilledButton(
              key: const Key('item-pass-citizen-cancel-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.itemCitizenCancelConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      final message = await _sendCancel(repository, l10n);
      _refreshCancellationData(container);
      if (overlay.mounted) showTopToastIn(overlay, message);
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  /// Cancels once and returns what to tell the citizen. After an error the
  /// booking itself is read again: the API may have cancelled it before the
  /// answer was lost.
  Future<String> _sendCancel(
    ItemBookingsRepository repository,
    AppLocalizations l10n,
  ) async {
    try {
      final result = await repository.cancel(booking.kind, booking.id);
      if (result.bookingStatus != 'cancelled') {
        return l10n.itemCitizenCancelNotCompleted;
      }
      _cancelled = true;
      return _cancelledMessage(
        l10n,
        result.refundStatus,
        result.refundAmount,
      );
    } on Object catch (error) {
      try {
        // Reads are retried; don't leave the citizen waiting for all of them.
        final now = await repository
            .byId(booking.kind, booking.id)
            .timeout(const Duration(seconds: 10));
        if (now.status == 'cancelled') {
          _cancelled = true;
          return _cancelledMessage(
            l10n,
            now.refund?.status,
            now.refund?.amount,
          );
        }
      } on Object {
        // Still unknown: the first error decides what is said.
      }
      return switch (error) {
        NetworkException() => l10n.itemCitizenCancelNotCompleted,
        AppException(:final message) => message,
        _ => l10n.itemCitizenCancelNotCompleted,
      };
    }
  }

  String _cancelledMessage(
    AppLocalizations l10n,
    String? refundStatus,
    num? refundAmount,
  ) =>
      switch (refundStatus) {
        'failed' => l10n.itemCitizenCancelRefundFailed,
        'pending' => l10n.itemCitizenCancelRefundPending,
        'succeeded' when (refundAmount ?? 0) > 0 =>
          l10n.itemCitizenCancelRefundSucceeded(
            formatMoney(refundAmount!, booking.currency),
          ),
        'succeeded' => l10n.itemCitizenCancelRefundNone,
        _ => l10n.itemCitizenCancelRefundUnknown,
      };

  /// Runs [action], says [done] and reloads; a refusal shows the API's words.
  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
    String done,
  ) async {
    final failed = context.l10n.apiActionFailed;
    try {
      await action();
      if (!context.mounted) return;
      showTopToast(context, done);
    } on PaymentCancelled {
      return;
    } on AppException catch (e) {
      if (context.mounted) showTopToast(context, e.message);
    } on Object {
      if (context.mounted) showTopToast(context, failed);
    }
    ref
      ..invalidate(itemBookingProvider(_key))
      ..invalidate(itemEditRequestProvider(_key))
      ..invalidate(myItemBookingsProvider)
      ..invalidate(receivedItemBookingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final me = ref.watch(currentUserIdProvider);
    final isCitizen = me != null && me == booking.userId;
    final isSupplier = me != null && me == booking.ownerId;
    final status = _cancelled ? 'cancelled' : booking.status;
    final repo = ref.read(itemBookingsRepositoryProvider);
    final change = ref.watch(itemEditRequestProvider(_key)).asData?.value;
    final dates = DateFormat.yMMMd();
    final sameDay = DateUtils.isSameDay(booking.start, booking.end);

    return ListView(
      key: const Key('item-pass'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          booking.title.isEmpty
              ? (booking.isGear ? l10n.conflictGear : l10n.conflictService)
              : booking.title,
          style: AppTypography.display(size: 22, color: fox.ink),
        ),
        const SizedBox(height: 4),
        Text(
          sameDay
              ? dates.format(booking.start)
              : '${dates.format(booking.start)} – ${dates.format(booking.end)}',
          style: AppTypography.body(color: fox.muted),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Chip(
              key: const Key('item-pass-status'),
              label: Text(_statusWord(l10n, status)),
            ),
            const Spacer(),
            Text(
              formatMoney(booking.total, booking.currency),
              style: AppTypography.display(size: 18, color: fox.ink),
            ),
          ],
        ),
        if (isSupplier && booking.citizenName != null)
          Text(
            l10n.itemPassBookedBy(booking.citizenName!),
            style: AppTypography.body(color: fox.muted),
          ),
        if (booking.disputeReason case final why?)
          _Note(l10n.itemPassReported(why)),
        if (booking.providerCancelReason case final why?)
          _Note(l10n.itemPassSupplierCancelled(why)),
        if (isCitizen && booking.status == 'cancelled')
          if (booking.refund case final refund?)
            _Note(
              _refundNote(l10n, refund, booking.currency),
              key: const Key('item-pass-refund'),
            ),
        if (change != null) ...[
          const SizedBox(height: 16),
          _ChangeCard(
            change: change,
            currency: booking.currency,
            onApprove: change.isPending && change.canApprove
                ? () => _run(
                      context,
                      ref,
                      () => ref
                          .read(editRequestsRepositoryProvider)
                          .approve(change.id),
                      l10n.itemPassChangeApproved,
                    )
                : null,
            onDecline: change.isPending && change.canApprove
                ? () async {
                    final why = await _askReason(
                      context,
                      l10n.itemPassDeclineTitle,
                      required: false,
                    );
                    if (why == null || !context.mounted) return;
                    await _run(
                      context,
                      ref,
                      () => ref
                          .read(editRequestsRepositoryProvider)
                          .decline(change.id, why),
                      l10n.itemPassChangeDeclined,
                    );
                  }
                : null,
            onPay: isCitizen && change.awaitsPayment
                ? () => _run(
                      context,
                      ref,
                      () async {
                        await ref.read(paymentGatewayProvider).pay(
                              clientSecret: change.deltaClientSecret,
                              amount:
                                  change.proposedTotal - change.currentTotal,
                              currency: booking.currency,
                            );
                        await ref
                            .read(editRequestsRepositoryProvider)
                            .confirmDeltaPayment(change.id);
                      },
                      l10n.itemPassDifferencePaid,
                    )
                : null,
            onWithdraw: isCitizen && change.canWithdraw
                ? () => _run(
                      context,
                      ref,
                      () => ref
                          .read(editRequestsRepositoryProvider)
                          .withdraw(change.id),
                      l10n.editRequestWithdrawn,
                    )
                : null,
          ),
        ],
        const SizedBox(height: 24),
        if (isCitizen && !_cancelled && booking.canConfirmArrival)
          FilledButton(
            key: const Key('item-pass-arrived'),
            onPressed: () => _run(
              context,
              ref,
              () => repo.confirmArrival(booking.kind, booking.id),
              l10n.itemPassArrivedDone,
            ),
            child: Text(
              booking.isGear
                  ? l10n.itemPassGearArrived
                  : l10n.itemPassServiceDone,
            ),
          ),
        if (isCitizen && !_cancelled && booking.isOpen) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('item-pass-citizen-cancel'),
            style: OutlinedButton.styleFrom(foregroundColor: fox.danger),
            onPressed: _cancelling ? null : () => _cancel(context),
            child: Text(l10n.itemCitizenCancelButton),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('item-pass-report'),
            onPressed: () async {
              final why = await _askReason(context, l10n.itemPassReportTitle);
              if (why == null || !context.mounted) return;
              await _run(
                context,
                ref,
                () => repo.reportProblem(booking.kind, booking.id, why),
                l10n.itemPassReportDone,
              );
            },
            child: Text(l10n.itemPassReport),
          ),
        ],
        if (isSupplier && !_cancelled && booking.isOpen) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('item-pass-supplier-cancel'),
            style: OutlinedButton.styleFrom(foregroundColor: fox.danger),
            onPressed: () async {
              final why = await _askReason(
                context,
                l10n.itemPassCancelTitle,
                body: l10n.itemPassCancelBody,
              );
              if (why == null || !context.mounted) return;
              await _run(
                context,
                ref,
                () => repo.cancelBySupplier(booking.kind, booking.id, why),
                l10n.itemPassCancelDone,
              );
            },
            child: Text(l10n.itemPassCancel),
          ),
        ],
      ],
    );
  }
}

String _refundNote(
  AppLocalizations l10n,
  ItemBookingRefund refund,
  String currency,
) {
  final amount = formatMoney(refund.amount, currency);
  return switch (refund.status) {
    'failed' => l10n.itemPassRefundFailed(amount),
    'succeeded' when refund.amount > 0 => l10n.itemPassRefundDone(amount),
    'succeeded' => l10n.itemPassRefundNone,
    _ => l10n.itemPassRefundPending(amount),
  };
}

String _statusWord(AppLocalizations l10n, String status) => switch (status) {
      'pending' => l10n.itemStatusPending,
      'confirmed' => l10n.itemStatusConfirmed,
      'active' => l10n.itemStatusActive,
      'completed' => l10n.itemStatusCompleted,
      'cancelled' => l10n.itemStatusCancelled,
      'disputed' => l10n.itemStatusDisputed,
      _ => status,
    };

class _Note extends StatelessWidget {
  const _Note(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          text,
          style: AppTypography.body(color: context.fox.ink),
        ),
      );
}

/// A change request on the booking, and the answer it waits for.
class _ChangeCard extends StatelessWidget {
  const _ChangeCard({
    required this.change,
    required this.currency,
    this.onApprove,
    this.onDecline,
    this.onPay,
    this.onWithdraw,
  });

  final EditRequest change;
  final String currency;
  final VoidCallback? onApprove;
  final VoidCallback? onDecline;
  final VoidCallback? onPay;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final dates = DateFormat.yMMMd();
    final status = switch (change.status) {
      'pending' => l10n.itemChangePending,
      'approved' when change.awaitsPayment => l10n.itemChangeAwaitsPayment,
      'approved' => l10n.itemChangeApproved,
      'declined' => l10n.itemChangeDeclined,
      _ => l10n.itemChangeClosed,
    };
    return Card(
      key: const Key('item-pass-change'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.itemChangeTitle,
              style: AppTypography.display(color: fox.ink),
            ),
            const SizedBox(height: 4),
            Text(status, style: AppTypography.body(color: fox.muted)),
            if (change.proposedStart case final start?)
              Text(
                l10n.itemChangeDates(
                  dates.format(start),
                  dates.format(change.proposedEnd ?? start),
                ),
              ),
            if (change.price case final price?
                when change.isPending || change.awaitsPayment)
              ChangePriceRows(price: price, approved: change.awaitsPayment)
            else if (change.proposedTotal != change.currentTotal)
              Text(
                l10n.itemChangeTotal(
                  formatMoney(change.currentTotal, currency),
                  formatMoney(change.proposedTotal, currency),
                ),
              ),
            if (change.reason case final why?) Text('“$why”'),
            if (change.declineReason case final why?)
              Text(l10n.itemChangeDeclineReason(why)),
            if (onApprove != null || onDecline != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('item-change-decline'),
                      onPressed: onDecline,
                      child: Text(l10n.itemChangeDecline),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const Key('item-change-approve'),
                      onPressed: onApprove,
                      child: Text(l10n.itemChangeApprove),
                    ),
                  ),
                ],
              ),
            ],
            if (onPay != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('item-change-pay'),
                onPressed: onPay,
                child: Text(
                  l10n.itemChangePay(
                    formatMoney(
                      change.proposedTotal - change.currentTotal,
                      currency,
                    ),
                  ),
                ),
              ),
            ],
            if (onWithdraw != null)
              TextButton(
                key: const Key('item-change-withdraw'),
                onPressed: onWithdraw,
                child: Text(l10n.editRequestWithdraw),
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks why, in a dialog. Null when closed; an empty answer only when
/// [required] is false.
Future<String?> _askReason(
  BuildContext context,
  String title, {
  String? body,
  bool required = true,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) =>
          _ReasonDialog(title: title, body: body, required: required),
    );

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.required,
    this.body,
  });

  final String title;
  final String? body;
  final bool required;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final empty = _text.text.trim().isEmpty;
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.body case final body?) ...[
            Text(body),
            const SizedBox(height: 12),
          ],
          TextField(
            key: const Key('reason-field'),
            controller: _text,
            maxLines: 3,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l10n.itemPassReasonHint),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.itemPassReasonBack),
        ),
        FilledButton(
          key: const Key('reason-send'),
          onPressed: widget.required && empty
              ? null
              : () => Navigator.of(context).pop(_text.text.trim()),
          child: Text(l10n.itemPassReasonSend),
        ),
      ],
    );
  }
}
