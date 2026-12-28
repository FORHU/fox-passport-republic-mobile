import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/tickets/event_edit_proposals_repository.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Shows the Citizen the revised price after a Supplier withdraws.
class SupplierWithdrawalPriceReviewCard extends ConsumerStatefulWidget {
  const SupplierWithdrawalPriceReviewCard({
    required this.bookingId,
    super.key,
  });

  final String bookingId;

  @override
  ConsumerState<SupplierWithdrawalPriceReviewCard> createState() =>
      _SupplierWithdrawalPriceReviewCardState();
}

class _SupplierWithdrawalPriceReviewCardState
    extends ConsumerState<SupplierWithdrawalPriceReviewCard> {
  bool _busy = false;

  Future<void> _accept() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref
          .read(ticketsRepositoryProvider)
          .acceptSupplierWithdrawalPriceReview(widget.bookingId);
      ref
        ..invalidate(supplierWithdrawalPriceReviewProvider(widget.bookingId))
        ..invalidate(replacementStatusProvider(widget.bookingId))
        ..invalidate(upcomingTicketsProvider);
      if (mounted) showTopToast(context, l10n.supplierWithdrawalReviewAccepted);
    } on Object catch (e) {
      ref.invalidate(supplierWithdrawalPriceReviewProvider(widget.bookingId));
      if (mounted) {
        showTopToast(
          context,
          e is AppException && e.message.isNotEmpty
              ? e.message
              : l10n.requestActionFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final review = ref
        .watch(
          supplierWithdrawalPriceReviewProvider(widget.bookingId),
        )
        .value;
    if (review == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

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
                const Icon(
                  Icons.price_change_outlined,
                  size: 20,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.supplierWithdrawalReviewTitle,
                    style: AppTypography.display(size: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.supplierWithdrawalReviewBody(review.itemName),
              style: AppTypography.body(),
            ),
            const SizedBox(height: 8),
            if (review.revisedTotal case final total?) ...[
              Text(
                l10n.supplierWithdrawalReviewBefore(
                  formatMoney(
                    review.previousTotal,
                    review.currency,
                    locale: locale,
                  ),
                ),
                style: AppTypography.body(size: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.supplierWithdrawalReviewAfter(
                  formatMoney(total, review.currency, locale: locale),
                ),
                style: AppTypography.body(),
              ),
            ] else
              Text(
                l10n.supplierWithdrawalReviewManual,
                style: AppTypography.body(size: 13, color: AppColors.textMuted),
              ),
            if (review.revisedTotal != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : () => unawaited(_accept()),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.canvas,
                ),
                child: Text(l10n.supplierWithdrawalReviewAccept),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
