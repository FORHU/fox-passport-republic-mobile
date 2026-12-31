import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/request_key.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/voice_shop.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/wallet/refresh_wallet.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Top up Tokens (`3 · Not enough Tokens top up`): the balance, the Token
/// packs and Pay with card, through the same Stripe flow as the voice shop.
/// Pops with true once a payment went through.
class TopUpPage extends ConsumerStatefulWidget {
  const TopUpPage({required this.need, super.key});

  /// Tokens missing for what the person is buying.
  final int need;

  @override
  ConsumerState<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends ConsumerState<TopUpPage> {
  String? _picked;
  bool _paying = false;

  /// A pack's key until its payment goes through, so a retry never charges
  /// twice.
  final _keys = <String, String>{};

  /// The smallest pack that covers what is missing, else the biggest.
  String? _default(List<VoiceTokenPack> packs) {
    if (packs.isEmpty) return null;
    final sorted = [...packs]..sort((a, b) => a.tokens.compareTo(b.tokens));
    return sorted
        .firstWhere(
          (p) => p.tokens >= widget.need * 2,
          orElse: () => sorted.last,
        )
        .id;
  }

  Future<void> _pay(VoiceTokenPack pack) async {
    final l10n = context.l10n;
    setState(() => _paying = true);
    try {
      final secret = await ref.read(voiceShopRepositoryProvider).payByCard(
            itemId: pack.id,
            tokenPack: true,
            key: _keys[pack.id] ??= newRequestKey(),
          );
      await ref.read(paymentGatewayProvider).pay(
            clientSecret: secret,
            amount: pack.pricePhp,
            currency: 'PHP',
          );
      _keys.remove(pack.id);
      if (!mounted) return;
      showTopToast(context, l10n.voiceShopPaid);
      ref.invalidate(voiceShopProvider);
      // The Tokens chip counts bought Tokens too.
      refreshWallet(ref);
      context.pop(true);
    } on PaymentCancelled {
      // Closed without paying: nothing was charged; the key is kept.
    } on PaymentsUnavailable {
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on AppException catch (error) {
      if (mounted) showTopToast(context, error.message);
    } on Object {
      if (mounted) showTopToast(context, l10n.voiceActionFailed);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final shop = ref.watch(voiceShopProvider);
    // Card payments in the app are for test builds and the mock backend.
    final card =
        ref.watch(voiceCardInAppProvider) || AppConfig.instance.useMock;
    return Scaffold(
      backgroundColor: fox.surface,
      body: SafeArea(
        child: shop.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: fox.primaryStrong),
          ),
          error: (_, __) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(voiceShopProvider),
              child: Text(l10n.retry),
            ),
          ),
          data: (shop) {
            final packs = shop.tokenPacks;
            final picked = _picked ?? _default(packs);
            final chosen = packs.where((p) => p.id == picked).firstOrNull;
            final cheapest = packs.isEmpty
                ? null
                : packs
                    .map((p) => p.pricePhp / p.tokens)
                    .reduce((a, b) => a > b ? a : b);
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      Row(
                        children: [
                          FoxIconButton(
                            icon: Icons.chevron_left_rounded,
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            onPressed: () => context.pop(false),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.voiceShopTopUp,
                              style: AppTypography.screenTitle(color: fox.ink),
                            ),
                          ),
                          if (!shop.money)
                            StatusChip(
                              label: l10n.voiceSamplePrices,
                              colors: fox.statusDraft,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: fox.ink,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.toll_rounded, color: fox.gold, size: 26),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.voiceBalance,
                                    style: AppTypography.bodyText(
                                      color: fox.inkCardMuted,
                                    ),
                                  ),
                                  Text(
                                    l10n.voiceTokens(shop.tokens),
                                    style: AppTypography.bigNumber(
                                      color: fox.surface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.need > 0)
                              Text(
                                l10n.voiceNeed(widget.need),
                                style: AppTypography.bodyText(
                                  color: fox.inkCardMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (packs.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Text(
                            l10n.voiceNoPacks,
                            style: AppTypography.bodyText(color: fox.muted),
                          ),
                        ),
                      for (final pack in packs)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: _PackTile(
                            pack: pack,
                            selected: pack.id == picked,
                            saving: cheapest == null
                                ? 0
                                : ((1 -
                                            pack.pricePhp /
                                                pack.tokens /
                                                cheapest) *
                                        100)
                                    .floor(),
                            onTap: () => setState(() => _picked = pack.id),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FoxButton(
                        label: chosen == null
                            ? l10n.voicePayWithCard('')
                            : l10n.voicePayWithCard(
                                formatMoney(chosen.pricePhp, 'PHP'),
                              ),
                        expand: true,
                        height: 56,
                        onPressed: chosen == null || _paying || !card
                            ? null
                            : () => _pay(chosen),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        card ? l10n.voiceTopUpNote : l10n.voiceTopUpOnWeb,
                        style:
                            AppTypography.bodyText(color: fox.muted, size: 13),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PackTile extends StatelessWidget {
  const _PackTile({
    required this.pack,
    required this.selected,
    required this.saving,
    required this.onTap,
  });

  final VoiceTokenPack pack;
  final bool selected;
  final int saving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? fox.primarySoft : fox.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: selected ? fox.primaryStrong : fox.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.toll_rounded, color: fox.gold),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.voiceTokens(pack.tokens),
                        style:
                            AppTypography.cardTitle(color: fox.ink, size: 17),
                      ),
                      if (saving >= 5)
                        Text(
                          l10n.voiceSave(saving),
                          style: AppTypography.bodyText(color: fox.muted),
                        ),
                    ],
                  ),
                ),
                Text(
                  formatMoney(pack.pricePhp, 'PHP'),
                  style: AppTypography.cardTitle(color: fox.ink, size: 17),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
