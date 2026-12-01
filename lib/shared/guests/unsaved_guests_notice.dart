import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Says that the guests picked while booking are being saved, or couldn't be,
/// with a way to try again. Nothing once the server has them.
class UnsavedGuestsNotice extends ConsumerWidget {
  const UnsavedGuestsNotice({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unsaved = ref.watch(
      unsavedGuestsProvider.select((all) => all[bookingId]),
    );
    if (unsaved == null) return const SizedBox.shrink();
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: unsaved.saving
                  ? Text(l10n.guestsSaving, style: AppTypography.body(size: 13))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.guestsNotSaved(unsaved.guests.length),
                          style: AppTypography.body(
                            size: 13,
                            color: AppColors.warning,
                          ),
                        ),
                        if (unsaved.message.isNotEmpty)
                          Text(
                            unsaved.message,
                            style: AppTypography.body(size: 12),
                          ),
                      ],
                    ),
            ),
            if (unsaved.saving)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
              )
            else
              TextButton(
                onPressed: () => unawaited(
                  ref.read(unsavedGuestsProvider.notifier).retry(bookingId),
                ),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(l10n.retry),
              ),
          ],
        ),
      ),
    );
  }
}
