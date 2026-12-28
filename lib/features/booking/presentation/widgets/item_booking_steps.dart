import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/widgets/listing_hero.dart';
import 'package:flutter_template/shared/widgets/photo_box.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The top of each step of booking gear or a service: Close or Back, the
/// title, "n of 3" and a bar with one part per step (the event booking's
/// look). [filled] is 0 on the Pay step, which has neither.
class ItemStepHeader extends StatelessWidget {
  const ItemStepHeader({
    required this.title,
    required this.first,
    required this.onLeading,
    required this.filled,
    required this.steps,
    super.key,
  });

  final String title;

  /// The first step closes the page; the others go one step back.
  final bool first;

  /// Null while a booking or payment is going through.
  final VoidCallback? onLeading;
  final int filled;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                IconButton(
                  tooltip: first ? l10n.bookClose : l10n.bookBack,
                  onPressed: onLeading,
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: Icon(
                    first ? Icons.close_rounded : Icons.arrow_back_rounded,
                    size: 22,
                  ),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.display(size: 15),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: filled == 0
                      ? null
                      : Text(
                          l10n.bookStepCounter(filled, steps).toUpperCase(),
                          key: const Key('item-book-counter'),
                          textAlign: TextAlign.end,
                          style: AppTypography.label(),
                        ),
                ),
              ],
            ),
          ),
          if (filled > 0)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Row(
                children: [
                  for (var i = 0; i < steps; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: i < filled
                              ? AppColors.accent
                              : AppColors.borderStrong,
                          borderRadius: AppRadius.brPill,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// What is being booked, small: the photo, the category, the name and the
/// "city · rate" line.
class ItemSummaryCard extends StatelessWidget {
  const ItemSummaryCard({
    required this.title,
    this.imageUrl,
    this.item,
    this.category,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? imageUrl;

  /// The listing, so its photo carries over from the card (mobile#785).
  final CatalogItem? item;
  final String? category;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          if (item case final item?)
            ListingHero(
              item: item,
              child: PhotoBox(url: imageUrl, width: 56, height: 56, radius: 10),
            )
          else
            PhotoBox(url: imageUrl, width: 56, height: 56, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category case final category? when category.isNotEmpty)
                  Text(
                    category.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(color: AppColors.accent),
                  ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(),
                ),
                if (sub != null && sub.isNotEmpty)
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
    );
  }
}

/// One line of the Review step; tapping it goes back to the step that
/// changes it.
class ItemEditRow extends StatelessWidget {
  const ItemEditRow({
    required this.label,
    required this.value,
    required this.onEdit,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onEdit,
      borderRadius: AppRadius.brSm,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Text(label, style: AppTypography.body()),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(size: 14),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.edit_outlined,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// The Pay step: the total, what and when, "See the breakdown", "Secured by
/// Stripe", the card rows and the terms. Card numbers are never typed into
/// our own fields: each card row opens Stripe's payment sheet.
class ItemPayStep extends StatelessWidget {
  const ItemPayStep({
    required this.total,
    required this.currency,
    required this.title,
    required this.when,
    required this.locale,
    required this.formatter,
    required this.onPay,
    required this.onBreakdown,
    required this.terms,
    super.key,
  });

  final num total;
  final String currency;
  final String title;

  /// The days booked, already formatted.
  final String when;
  final String locale;
  final MoneyFormatter formatter;

  /// Null until the terms are agreed to.
  final VoidCallback? onPay;

  /// Back to Review, where each line of the price is.
  final VoidCallback onBreakdown;

  /// The Terms of Service checkbox, ticked before paying.
  final Widget terms;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      children: [
        Center(
          child: Text(
            l10n.bookTotal.toUpperCase(),
            style: AppTypography.label(),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            formatMoney(total, currency, locale: locale),
            style: AppTypography.display(size: 36),
          ),
        ),
        if (formatter.converts(currency)) ...[
          const SizedBox(height: 2),
          Center(
            child: Text(
              l10n.currencyApprox(
                formatter.format(total, currency, locale: locale),
              ),
              style: AppTypography.body(size: 13),
            ),
          ),
        ],
        const SizedBox(height: 4),
        Center(
          child: Text(
            when.isEmpty ? title : '$title · $when',
            textAlign: TextAlign.center,
            style: AppTypography.body(),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: onBreakdown,
            child: Text(l10n.bookSeeBreakdown),
          ),
        ),
        const SizedBox(height: 12),
        const Center(child: _SecuredByStripe()),
        const SizedBox(height: 16),
        _CardRow(
          icon: Icons.credit_card_rounded,
          text: l10n.bookCardNumber,
          onTap: onPay,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _CardRow(text: l10n.bookExpiry, onTap: onPay),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CardRow(text: l10n.bookCvc, onTap: onPay),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${l10n.bookStripeNote} ${l10n.bookCardOnly}',
                style: AppTypography.body(size: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        terms,
      ],
    );
  }
}

class _SecuredByStripe extends StatelessWidget {
  const _SecuredByStripe();

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fox.line,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, size: 12, color: fox.muted),
          const SizedBox(width: 4),
          Text(
            context.l10n.bookSecuredByStripe,
            style: AppTypography.body(size: 11, color: fox.muted),
          ),
        ],
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.text, required this.onTap, this.icon});

  final String text;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brSm,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brSm,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 8),
            ],
            Text(text, style: AppTypography.body(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
