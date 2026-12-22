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
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Your Coins: what you can spend, what is waiting, and what changed them.
class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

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
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primary),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(walletProvider),
        ),
        data: (summary) => RefreshIndicator(
          color: fox.primary,
          onRefresh: () {
            ref.invalidate(savedCardsProvider);
            return ref.refresh(walletProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _BalanceCard(summary: summary),
              const SizedBox(height: 20),
              const SavedCardsSection(),
              if (summary.history.isEmpty)
                _Empty(
                  onFind: () => context.push(RouteNames.search),
                )
              else ...[
                EyebrowLabel(l10n.rewardsHistory),
                const SizedBox(height: 8),
                for (final entry in summary.history) _HistoryRow(entry: entry),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary});

  final WalletSummary summary;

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
                    format.format(summary.coins),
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
          FoxButton(
            expand: true,
            label: l10n.rewardsRedeemRewards,
            onPressed: () => context.push(RouteNames.rewards),
          ),
        ],
      ),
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
                Text(
                  DateFormat.yMMMd(locale).format(entry.createdAt),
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
