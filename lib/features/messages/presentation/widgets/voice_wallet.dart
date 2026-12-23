import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/data/request_key.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/voice_shop.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/wallet/refresh_wallet.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:url_launcher/url_launcher.dart';

/// The most of the screen's height the open card takes.
const _maxHeightShare = 0.4;

/// Voice messages left at or below this count read as running low.
const voiceLowThreshold = 5;

/// In a paid private chat (api#658): the citizen's own voice messages left and
/// the packages that add more, so they see when to buy (mobile#663).
///
/// Shown whoever pays for the chat: a citizen who is not paying still needs
/// their own messages to take over or to start a chat of their own. Packages
/// are bought with Tokens; money is spent on the web only (mobile#611).
/// The app's outlined buttons fill the width; side by side these must not.
final ButtonStyle _fitContent =
    OutlinedButton.styleFrom(minimumSize: const Size(64, 40));

class VoiceWallet extends ConsumerStatefulWidget {
  const VoiceWallet({this.balanceShownBelow = false, super.key});

  /// Whether the pay bar under this card already shows the citizen's balance
  /// and opens the shop. The card then only appears when the balance is low.
  final bool balanceShownBelow;

  @override
  ConsumerState<VoiceWallet> createState() => _VoiceWalletState();
}

class _VoiceWalletState extends ConsumerState<VoiceWallet>
    with WidgetsBindingObserver {
  /// A package's key until its purchase goes through, so a retry never buys
  /// twice.
  final _keys = <String, String>{};
  bool _buying = false;

  /// The citizen's own choice to show the packages; until they make one, the
  /// packages show only when the balance is low.
  bool? _open;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the payment page: read the balance again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref
        ..invalidate(voiceShopProvider)
        ..invalidate(conversationsProvider);
      refreshWallet(ref);
    }
  }

  /// Pays with money. In a test build with the card on
  /// ([voiceCardInAppProvider]) it is Stripe's payment sheet inside the app,
  /// as in the voice shop; otherwise the payment page, which opens outside the
  /// app.
  Future<void> _pay(String id, {bool tokenPack = false}) async {
    if (ref.read(voiceCardInAppProvider)) {
      return _payByCard(id, tokenPack: tokenPack);
    }
    final l10n = context.l10n;
    setState(() => _buying = true);
    try {
      final url = await ref.read(voiceShopRepositoryProvider).payWithMoney(
            id,
            _keys['money:$id'] ??= newRequestKey(),
            tokenPack: tokenPack,
          );
      final opened =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!mounted) return;
      if (opened) {
        _keys.remove('money:$id');
        showTopToast(context, l10n.voiceWalletPayOpened);
      } else {
        showTopToast(context, l10n.voiceWalletPayFailed);
      }
    } on AppException catch (error) {
      if (mounted) showTopToast(context, error.message);
    } on Object {
      if (mounted) showTopToast(context, l10n.voiceWalletPayFailed);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  /// The server credits the purchase when Stripe says it was paid, so the
  /// balance is read again after a moment, not at once.
  Future<void> _payByCard(String id, {required bool tokenPack}) async {
    final l10n = context.l10n;
    setState(() => _buying = true);
    try {
      final secret = await ref.read(voiceShopRepositoryProvider).payByCard(
            itemId: id,
            tokenPack: tokenPack,
            key: _keys['card:$id'] ??= newRequestKey(),
          );
      await ref.read(paymentGatewayProvider).pay(
            clientSecret: secret,
            amount: 0,
            currency: 'PHP',
          );
      _keys.remove('card:$id');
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
      if (mounted) showTopToast(context, l10n.voiceWalletPayFailed);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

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

  @override
  Widget build(BuildContext context) {
    // Nothing while loading or when it fails: the chat works without it.
    final shop = ref.watch(voiceShopProvider).asData?.value;
    if (shop == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final fox = context.fox;
    final empty = shop.remaining == 0;
    final low = shop.remaining <= voiceLowThreshold;
    final accent = empty
        ? fox.danger
        : low
            ? AppColors.warning
            : fox.ink;
    final hint = empty
        ? l10n.voiceWalletEmpty
        : low
            ? l10n.voiceWalletLow
            : null;
    if (widget.balanceShownBelow && !low) return const SizedBox.shrink();
    final open = _open ?? low;

    // Open, the packages can be taller than a small phone leaves it: the
    // title and Hide stay in view and the packages scroll inside, so the pay
    // bar and the record button below are never pushed off the screen.
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _maxHeightShare,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        decoration: BoxDecoration(
          color: fox.ground,
          borderRadius: AppRadius.brLg,
          border: low ? Border.all(color: accent) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.voiceWalletLeft(shop.remaining),
                    style: AppTypography.cardTitle(color: accent),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _open = !open),
                  child:
                      Text(open ? l10n.voiceWalletHide : l10n.voiceWalletShow),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (open && hint != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(hint, style: AppTypography.body(size: 12)),
                      ),
                    if (open && shop.packages.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      for (final package in shop.packages)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.voiceShopPackage(package.messages),
                                  style:
                                      AppTypography.cardTitle(color: fox.ink),
                                ),
                              ),
                              OutlinedButton(
                                style: _fitContent,
                                onPressed:
                                    _buying || shop.tokens < package.priceTokens
                                        ? null
                                        : () => _buy(package),
                                child: Text(
                                  l10n.voiceShopTokens(package.priceTokens),
                                ),
                              ),
                              if (shop.money) ...[
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed:
                                      _buying ? null : () => _pay(package.id),
                                  child: Text(
                                    l10n.voiceWalletPesos(package.pricePhp),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        shop.packages.every((p) => shop.tokens < p.priceTokens)
                            ? l10n.voiceWalletNeedTokens
                            : l10n.voiceWalletTokens(shop.tokens),
                        style: AppTypography.body(size: 11, color: fox.muted),
                      ),
                    ],
                    if (open && shop.money && shop.tokenPacks.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        l10n.voiceWalletTopUp,
                        style: AppTypography.body(size: 12, color: fox.muted),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final pack in shop.tokenPacks)
                            OutlinedButton(
                              style: _fitContent,
                              onPressed: _buying
                                  ? null
                                  : () => _pay(pack.id, tokenPack: true),
                              child: Text(
                                [
                                  l10n.voiceShopTokens(pack.tokens),
                                  l10n.voiceWalletPesos(pack.pricePhp),
                                ].join(' · '),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
