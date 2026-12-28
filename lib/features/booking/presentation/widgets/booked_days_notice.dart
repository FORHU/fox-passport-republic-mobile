import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Under a booking calendar when its booked days could not be loaded: every
/// day then looks free, so this says so and asks again. Days can still be
/// picked; the server refuses one that is taken.
class BookedDaysNotice extends StatelessWidget {
  const BookedDaysNotice({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Container(
      key: const Key('booked-days-failed'),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: fox.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.bookDaysFailed,
              style: AppTypography.body(size: 12, color: fox.danger),
            ),
          ),
          TextButton(
            key: const Key('booked-days-retry'),
            onPressed: onRetry,
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
