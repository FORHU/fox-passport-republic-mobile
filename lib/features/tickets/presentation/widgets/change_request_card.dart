import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/change_price_rows.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// A change request on the booking, and the answer it waits for.
class ChangeRequestCard extends StatelessWidget {
  const ChangeRequestCard({
    required this.change,
    required this.currency,
    this.forProvider = false,
    this.busy = false,
    super.key,
    this.onApprove,
    this.onDecline,
    this.onPay,
    this.onWithdraw,
  });

  final EditRequest change;
  final String currency;

  /// Worded for the one who answers it, not the citizen who asked.
  final bool forProvider;

  /// An answer is on its way: its buttons wait.
  final bool busy;
  final VoidCallback? onApprove;
  final VoidCallback? onDecline;
  final VoidCallback? onPay;
  final VoidCallback? onWithdraw;

  /// The dates asked for. A request can move the first or the last day only.
  String? _dates(BuildContext context) {
    final l10n = context.l10n;
    final day = DateFormat.yMMMd();
    final first = switch (change.proposedStart) {
      final start? => day.format(start),
      null => null,
    };
    final last = switch (change.proposedEnd) {
      final end? => day.format(lastDayBefore(end)),
      null => null,
    };
    if (first == null) {
      return last == null ? null : l10n.itemChangeLastDay(last);
    }
    return last == null || last == first
        ? l10n.itemChangeDate(first)
        : l10n.itemChangeDates(first, last);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final status = switch (change.status) {
      'pending' =>
        forProvider ? l10n.itemChangeWaitsForYou : l10n.itemChangePending,
      'approved' when change.awaitsPayment => forProvider
          ? l10n.itemChangeAwaitsCitizen
          : l10n.itemChangeAwaitsPayment,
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
            if (_dates(context) case final asked?) Text(asked),
            if (change.proposedQuantity case final quantity?)
              Text(l10n.itemChangeQuantity(quantity)),
            if (change.proposedGuests case final guests?)
              Text(l10n.itemChangeGuests(guests)),
            if (change.price case final price?
                when change.isPending || change.awaitsPayment)
              ChangePriceRows(price: price, approved: change.awaitsPayment)
            else if (change.isOpenOrApproved &&
                change.proposedTotal != change.currentTotal)
              Text(
                l10n.itemChangeTotal(
                  formatMoney(change.currentTotal, currency),
                  formatMoney(change.proposedTotal, currency),
                ),
              ),
            if (change.awaitsPayment)
              if (change.expiresAt case final by?)
                Text(
                  l10n.itemChangePayBy(DateFormat.yMMMd().add_jm().format(by)),
                  style: AppTypography.body(color: fox.ink),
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
                      onPressed: busy ? null : onDecline,
                      child: Text(l10n.itemChangeDecline),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const Key('item-change-approve'),
                      onPressed: busy ? null : onApprove,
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
Future<String?> askReason(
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
