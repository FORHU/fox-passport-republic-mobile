import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The cancellation terms a booking follows, under its price on Review
/// (mobile#829): the listing's own, no policy (a full refund before the
/// start), or that they could not be loaded, with Try again.
class CancellationLine extends StatelessWidget {
  const CancellationLine({
    required this.terms,
    required this.onRetry,
    super.key,
  });

  final AsyncValue<CancellationTerms?> terms;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final failed = terms is AsyncError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.shield_outlined, size: 14, color: fox.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                switch (terms) {
                  AsyncData(:final value) => value == null
                      ? l10n.bookCancelPolicy
                      : cancellationTermsText(l10n, value),
                  AsyncError() => l10n.bookCancelPolicyFailed,
                  _ => l10n.bookCancelPolicyLoading,
                },
                key: const Key('item-cancellation'),
                style: AppTypography.body(
                  size: 12,
                  color: failed ? fox.danger : fox.muted,
                ),
              ),
            ),
          ],
        ),
        if (failed)
          TextButton(
            key: const Key('item-cancellation-retry'),
            onPressed: onRetry,
            child: Text(l10n.retry),
          ),
      ],
    );
  }
}
