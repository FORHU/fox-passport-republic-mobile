import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/request_key.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/voice_shop.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/wallet/refresh_wallet.dart';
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
      refreshWallet(ref);
      showTopToast(context, context.l10n.voiceShopBought(package.messages));
    } on AppException catch (error) {
      if (mounted) showTopToast(context, error.message);
    } on Object {
      if (mounted) showTopToast(context, context.l10n.voiceActionFailed);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  /// Pays by card with Stripe's payment sheet. The server credits the
  /// purchase when Stripe says it was paid, so the balance is read again
  /// after a moment, not at once.
  Future<void> _payByCard(String itemId, {required bool tokenPack}) async {
    final l10n = context.l10n;
    setState(() => _buying = true);
    try {
      final secret = await ref.read(voiceShopRepositoryProvider).payByCard(
            itemId: itemId,
            tokenPack: tokenPack,
            key: _keys['card:$itemId'] ??= newRequestKey(),
          );
      await ref.read(paymentGatewayProvider).pay(
            clientSecret: secret,
            amount: 0,
            currency: 'PHP',
          );
      _keys.remove('card:$itemId');
      if (!mounted) return;
      showTopToast(context, l10n.voiceShopPaid);
      await Future<void>.delayed(const Duration(seconds: 3));
      if (!mounted) return;
      ref
        ..invalidate(voiceShopProvider)
        ..invalidate(conversationsProvider);
      refreshWallet(ref);
    } on PaymentCancelled {
      // Closed without paying: nothing was charged, and the key is kept so
      // opening it again goes on with the same payment.
    } on PaymentsUnavailable {
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on AppException catch (error) {
      if (mounted) showTopToast(context, error.message);
    } on Object {
      if (mounted) showTopToast(context, l10n.voiceActionFailed);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final card = ref.watch(voiceCardInAppProvider);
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
              if (card && shop.money) ...[
                Text(l10n.voiceShopCardNote, style: muted),
                const SizedBox(height: 12),
              ],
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
                      if (card && shop.money && package.pricePhp > 0) ...[
                        const SizedBox(width: 8),
                        FoxButton(
                          label: formatMoney(package.pricePhp, 'PHP'),
                          height: 40,
                          onPressed: _buying
                              ? null
                              : () => _payByCard(package.id, tokenPack: false),
                        ),
                      ],
                    ],
                  ),
                ),
              if (card && shop.money && shop.tokenPacks.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.voiceShopTopUp,
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
                for (final pack in shop.tokenPacks)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.voiceShopTokens(pack.tokens),
                            style: AppTypography.cardTitle(color: fox.ink),
                          ),
                        ),
                        FoxButton(
                          label: formatMoney(pack.pricePhp, 'PHP'),
                          height: 40,
                          onPressed: _buying
                              ? null
                              : () => _payByCard(pack.id, tokenPack: true),
                        ),
                      ],
                    ),
                  ),
              ],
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
