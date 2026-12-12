import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/request_key.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/voice_shop.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Voice packages for Tokens, and what was bought before (api#659).
Future<void> showVoiceShopSheet(BuildContext context) {
  return showFoxSheet<void>(
    context: context,
    title: context.l10n.voiceShopTitle,
    builder: (_) => const _VoiceShop(),
  );
}

class _VoiceShop extends ConsumerStatefulWidget {
  const _VoiceShop();

  @override
  ConsumerState<_VoiceShop> createState() => _VoiceShopState();
}

class _VoiceShopState extends ConsumerState<_VoiceShop> {
  /// A package's key until its purchase goes through, so a retry never buys
  /// twice.
  final _keys = <String, String>{};
  bool _buying = false;

  Future<void> _buy(VoicePackage package) async {
    setState(() => _buying = true);
    try {
      await ref
          .read(voiceShopRepositoryProvider)
          .buy(package.id, _keys[package.id] ??= newRequestKey());
      _keys.remove(package.id);
      if (!mounted) return;
      ref
        ..invalidate(voiceShopProvider)
        ..invalidate(conversationsProvider);
      showTopToast(context, context.l10n.voiceShopBought(package.messages));
    } on AppException catch (error) {
      if (mounted) showTopToast(context, error.message);
    } on Object {
      if (mounted) showTopToast(context, context.l10n.voiceActionFailed);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final muted = AppTypography.body(size: 13, color: fox.muted);

    return ref.watch(voiceShopProvider).when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.voiceShopLoadFailed, style: muted),
              const SizedBox(height: 12),
              FoxButton(
                label: l10n.retry,
                onPressed: () => ref.invalidate(voiceShopProvider),
              ),
            ],
          ),
          data: (shop) => ListView(
            shrinkWrap: true,
            children: [
              Text(
                l10n.voiceShopBalance(shop.remaining, shop.tokens),
                style: AppTypography.body(),
              ),
              const SizedBox(height: 12),
              if (shop.packages.isEmpty)
                Text(l10n.voiceShopNotOnSale, style: muted),
              for (final package in shop.packages)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.voiceShopPackage(package.messages),
                          style: AppTypography.cardTitle(color: fox.ink),
                        ),
                      ),
                      FoxButton(
                        label: l10n.voiceShopTokens(package.priceTokens),
                        height: 40,
                        onPressed: _buying || shop.tokens < package.priceTokens
                            ? null
                            : () => _buy(package),
                      ),
                    ],
                  ),
                ),
              if (shop.purchases.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.voiceShopHistory,
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
                for (final bought in shop.purchases)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            bought.messages > 0
                                ? l10n.voiceShopPackage(bought.messages)
                                : l10n.voiceShopTokens(bought.tokens),
                            style: muted,
                          ),
                        ),
                        if (bought.completedAt != null)
                          Text(
                            MaterialLocalizations.of(context)
                                .formatShortDate(bought.completedAt!.toLocal()),
                            style: muted,
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
  }
}
