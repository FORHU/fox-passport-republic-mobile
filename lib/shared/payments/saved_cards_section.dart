import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// The wallet's "Saved cards" (mobile#772): each card Stripe keeps for the
/// person, with Remove. Nothing shows until there is a card, so someone who
/// never saved one sees the wallet as before.
class SavedCardsSection extends ConsumerWidget {
  const SavedCardsSection({this.now, super.key});

  /// Today, for telling expired cards; the clock when not given.
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(savedCardsProvider).value ?? const <SavedCard>[];
    if (cards.isEmpty) return const SizedBox.shrink();
    final fox = context.fox;
    final l10n = context.l10n;
    final today = now ?? DateTime.now();

    return Column(
      key: const Key('saved-cards'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EyebrowLabel(l10n.savedCardsTitle),
        const SizedBox(height: 4),
        Text(
          l10n.savedCardsNote,
          style: AppTypography.body(size: 13, color: fox.muted),
        ),
        const SizedBox(height: 8),
        for (final card in cards)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              children: [
                Icon(Icons.credit_card_rounded, size: 22, color: fox.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.cardSavedLabel(card.brandName, card.last4),
                        style: AppTypography.body(size: 15, color: fox.ink),
                      ),
                      Text(
                        card.expiredAt(today)
                            ? l10n.cardExpired
                            : l10n.cardExpires(card.expiry),
                        style: AppTypography.body(
                          size: 12,
                          color: card.expiredAt(today) ? fox.danger : fox.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: Key('remove-card-${card.id}'),
                  onPressed: () => confirmRemoveCard(context, ref, card),
                  child: Text(l10n.savedCardsRemove),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// Asks whether to remove [card] and, if the person agrees, removes it at
/// Stripe and reads the list again. Resolves to true when it is gone.
Future<bool> confirmRemoveCard(
  BuildContext context,
  WidgetRef ref,
  SavedCard card,
) async {
  final l10n = context.l10n;
  final label = l10n.cardSavedLabel(card.brandName, card.last4);
  final sure = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.savedCardsRemoveTitle(label)),
      content: Text(l10n.savedCardsRemoveBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.savedCardsKeep),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            l10n.savedCardsRemove,
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return false;

  try {
    await ref.read(savedCardsRepositoryProvider).remove(card);
    ref.invalidate(savedCardsProvider);
    if (context.mounted) showTopToast(context, l10n.savedCardsRemoved);
    return true;
  } on Object catch (e) {
    if (context.mounted) {
      showTopToast(
        context,
        e is AppException ? e.message : l10n.savedCardsRemoveFailed,
      );
    }
    return false;
  }
}
