import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/widgets/save_notice.dart';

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
    return SaveNotice(
      saving: unsaved.saving,
      savingText: l10n.guestsSaving,
      failedText: l10n.guestsNotSaved(unsaved.guests.length),
      message: unsaved.message,
      onRetry: () => unawaited(
        ref.read(unsavedGuestsProvider.notifier).retry(bookingId),
      ),
    );
  }
}
