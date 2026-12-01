import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/widgets/save_notice.dart';

/// Says that the public choice made while booking is being saved, or couldn't
/// be. Nothing once the server has it, or while public events are off.
class UnsavedVisibilityNotice extends ConsumerWidget {
  const UnsavedVisibilityNotice({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(publicEventsEnabledProvider)) return const SizedBox.shrink();
    final unsaved = ref.watch(
      unsavedVisibilityProvider.select((all) => all[bookingId]),
    );
    if (unsaved == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return SaveNotice(
      saving: unsaved.saving,
      savingText: l10n.whoSaving,
      failedText: l10n.whoNotSaved,
      message: unsaved.message,
      onRetry: () => unawaited(
        ref.read(unsavedVisibilityProvider.notifier).retry(bookingId),
      ),
    );
  }
}
