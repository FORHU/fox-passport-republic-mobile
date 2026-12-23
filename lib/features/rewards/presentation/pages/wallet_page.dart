import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/rewards/data/rewards_repository.dart';
import 'package:flutter_template/features/rewards/domain/wallet.dart';
import 'package:flutter_template/features/rewards/presentation/widgets/wallet_entry_title.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/payments/saved_cards_section.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/coins_chip.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/loading_outlines.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Your Tokens: what you can spend, what you bought, what is waiting, and what
/// changed them. Topping up and redeeming start here.
class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  /// Stripe tells the server about a top-up a moment after the payment sheet
  /// closes, so the wallet is read again this many times, this far apart.
  static const _topUpChecks = 5;
  static const _topUpCheckGap = Duration(seconds: 2);

  /// Opens Top up Tokens. After a payment, reads the wallet again until the
  /// bought Tokens are no longer [bought], or the checks run out.
  Future<void> _topUp(BuildContext context, WidgetRef ref, int bought) async {
    final paid = await context.push<bool>(RouteNames.voiceTopUp(0));
    if (paid != true) return;
    for (var check = 0; check < _topUpChecks; check++) {
      if (check > 0) await Future<void>.delayed(_topUpCheckGap);
      if (!context.mounted) return;
      try {
        final now = await ref.refresh(walletProvider.future);
        if (now.purchasedCoins != bought) return;
      } on Object {
        // The page shows the failure, with its own Try again.
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final wallet = ref.watch(walletProvider);

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: AppBar(
        backgroundColor: fox.ground,
        surfaceTintColor: fox.ground,
        leading: Navigator.canPop(context)
            ? Center(
                child: FoxIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                ),
              )
            : null,
        leadingWidth: 64,
        title: Text(
          l10n.rewardsWalletTitle,
          style: AppTypography.display(size: 22, color: fox.ink),
        ),
      ),
      body: wallet.when(
        loading: () => const ListLoading(rows: 5, header: 140),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(walletProvider),
        ),
        data: (summary) {
          final entries = summary.allHistory;
          return RefreshIndicator(
            color: fox.primary,
            onRefresh: () {
              ref.invalidate(savedCardsProvider);
              return ref.refresh(walletProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _BalanceCard(
                  summary: summary,
                  onTopUp: () => _topUp(context, ref, summary.purchasedCoins),
                  onRedeem: () => context.push(RouteNames.rewards),
                ),
                const SizedBox(height: 20),
                const SavedCardsSection(),
                // "No Tokens yet" only for someone who has none: Tokens
                // whose rows the API didn't send aren't "none".
                if (entries.isEmpty &&
                    summary.totalCoins == 0 &&
                    summary.pendingCoins == 0)
                  _Empty(
                    onFind: () => context.push(RouteNames.search),
                  )
                else if (entries.isNotEmpty) ...[
                  EyebrowLabel(l10n.rewardsHistory),
                  const SizedBox(height: 8),
                  for (final entry in entries) _HistoryRow(entry: entry),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.summary,
    required this.onTopUp,
    required this.onRedeem,
  });

  final WalletSummary summary;
  final VoidCallback onTopUp;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final format = NumberFormat.decimalPattern(locale);
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fox.goldSoft,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: fox.goldLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(l10n.rewardsBalanceLabel, color: fox.socialText),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(coinsIcon, size: 28, color: fox.gold),
              const SizedBox(width: 8),
              // A big balance on a narrow screen shrinks rather than overflows.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    format.format(summary.totalCoins),
                    style: AppTypography.display(size: 40, color: fox.ink),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  l10n.rewardsCoins,
                  style: AppTypography.body(color: fox.ink),
                ),
              ),
            ],
          ),
          // Bought Tokens buy voice messages only; earned ones pay for
          // rewards too. With bought ones held, the balance says which is
          // which.
          if (summary.purchasedCoins > 0) ...[
            const SizedBox(height: 8),
            Text(
              l10n.rewardsBalanceSplit(
                format.format(summary.purchasedCoins),
                format.format(summary.coins),
              ),
              style: AppTypography.display(
                size: 13,
                color: fox.socialText,
              ),
            ),
          ],
          if (summary.pendingCoins > 0) ...[
            const SizedBox(height: 8),
            Text(
              l10n.rewardsPending(format.format(summary.pendingCoins)),
              style: AppTypography.display(
                size: 13,
                color: fox.socialText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.rewardsPendingHint,
              style: AppTypography.body(
                size: 12,
                color: fox.muted,
              ),
            ),
          ],
          const SizedBox(height: 16),
          _TopUpAndRedeem(onTopUp: onTopUp, onRedeem: onRedeem),
        ],
      ),
    );
  }
}

/// Top up Tokens and Redeem rewards, side by side. When the full labels do
/// not fit in half the card at the reader's text size (most phones), the
/// buttons say "Top up" and "Redeem"; only when even those do not fit (very
/// large text) is one put above the other.
class _TopUpAndRedeem extends StatelessWidget {
  const _TopUpAndRedeem({required this.onTopUp, required this.onRedeem});

  final VoidCallback onTopUp;
  final VoidCallback onRedeem;

  static const double _gap = 12;

  /// A button's width for [label]: its text in the button's style and size,
  /// and the button's padding (20 a side).
  static double _buttonWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: AppTypography.button(size: 15)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width + 40;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget topUp(String label) => FoxButton(
          key: const Key('wallet-top-up'),
          expand: true,
          label: label,
          onPressed: onTopUp,
        );
    Widget redeem(String label) => FoxButton(
          key: const Key('wallet-redeem'),
          expand: true,
          variant: FoxButtonVariant.secondary,
          label: label,
          onPressed: onRedeem,
        );
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - _gap) / 2;
        bool fit(List<String> labels) =>
            labels.every((label) => _buttonWidth(context, label) <= half);
        final labels = [
          [l10n.rewardsTopUp, l10n.rewardsRedeemRewards],
          [l10n.rewardsTopUpShort, l10n.rewardsRedeem],
        ].where(fit).firstOrNull;
        if (labels != null) {
          return Row(
            children: [
              Expanded(child: topUp(labels[0])),
              const SizedBox(width: _gap),
              Expanded(child: redeem(labels[1])),
            ],
          );
        }
        return Column(
          children: [
            topUp(l10n.rewardsTopUp),
            const SizedBox(height: _gap),
            redeem(l10n.rewardsRedeemRewards),
          ],
        );
      },
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onFind});

  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Column(
      children: [
        const SizedBox(height: 24),
        Icon(coinsIcon, size: 44, color: fox.muted),
        const SizedBox(height: 12),
        Text(
          l10n.rewardsEmptyTitle,
          style: AppTypography.display(size: 18, color: fox.ink),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.rewardsEmptyBody,
          textAlign: TextAlign.center,
          style: AppTypography.body(color: fox.muted),
        ),
        const SizedBox(height: 16),
        FoxButton(
          label: l10n.rewardsFindEvent,
          variant: FoxButtonVariant.secondary,
          onPressed: onFind,
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry});

  final WalletEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final earned = entry.coinsDelta > 0;
    final number = NumberFormat.decimalPattern(locale);
    final fox = context.fox;
    final amount = entry.coinsDelta == 0
        ? ''
        : '${earned ? '+' : '−'}${number.format(entry.coinsDelta.abs())}';
    final date = DateFormat.yMMMd(locale).format(entry.createdAt);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: fox.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: earned ? fox.successSoft : fox.chip,
              shape: BoxShape.circle,
            ),
            child: Icon(
              earned ? Icons.north_east_rounded : Icons.south_west_rounded,
              size: 18,
              color: earned ? fox.successText : fox.ink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  walletEntryTitle(l10n, entry),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(size: 14, color: fox.ink),
                ),
                const SizedBox(height: 2),
                // Bought Tokens are kept apart from earned ones, so their
                // lines say which they moved.
                Text(
                  entry.isBought ? l10n.rewardsBoughtOn(date) : date,
                  style: AppTypography.body(
                    size: 12,
                    color: fox.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: AppTypography.display(
              size: 15,
              color: earned ? fox.successText : fox.ink,
            ),
          ),
        ],
      ),
    );
  }
}
