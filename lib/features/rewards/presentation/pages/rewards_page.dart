import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/rewards/data/rewards_repository.dart';
import 'package:flutter_template/features/rewards/domain/reward_item.dart';
import 'package:flutter_template/features/rewards/presentation/widgets/redeem_sheet.dart';
import 'package:flutter_template/features/rewards/presentation/widgets/reward_label.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/coins_chip.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/segmented_pills.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

enum _Filter { all, discounts, perks }

/// Rewards (`FlowRewards`): your Token balance, then your progress (passed
/// in by the route), then what Tokens can buy: discount vouchers and perks,
/// with what you can afford now and what is almost within reach.
class RewardsPage extends ConsumerStatefulWidget {
  const RewardsPage({this.progress, this.perksSection, super.key});

  /// The next reward, the Leaderboard / Milestones / Challenges /
  /// Achievements tiles and the running challenges, drawn by Gamification.
  final Widget? progress;

  /// The Token perks on offer, drawn by the Perks feature (passed in by the
  /// route, so Rewards does not import it). Shown under All and Perks.
  final Widget? perksSection;

  @override
  ConsumerState<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends ConsumerState<RewardsPage> {
  _Filter _filter = _Filter.all;

  List<RewardItem> _shown(List<RewardItem> all) {
    final items = switch (_filter) {
      _Filter.all => all,
      _Filter.discounts => [
          for (final r in all)
            if (r.isDiscount) r,
        ],
      _Filter.perks => [
          for (final r in all)
            if (!r.isDiscount) r,
        ],
    };
    return [...items]..sort((a, b) => a.coinCost.compareTo(b.coinCost));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final catalog = ref.watch(rewardCatalogProvider);
    final wallet = ref.watch(walletProvider).value;
    final balance = wallet?.coins ?? 0;

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: AppBar(
        backgroundColor: fox.ground,
        surfaceTintColor: fox.ground,
        foregroundColor: fox.ink,
        title: Text(
          l10n.rewardsTitle,
          style: AppTypography.screenTitle(color: fox.ink),
        ),
      ),
      body: catalog.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(rewardCatalogProvider),
        ),
        data: (all) {
          final items = _shown(all);
          return RefreshIndicator(
            color: fox.primaryStrong,
            onRefresh: () async {
              ref
                ..invalidate(walletProvider)
                ..invalidate(rewardCatalogProvider);
              await ref.read(rewardCatalogProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                if (wallet != null) ...[
                  _WalletCard(balance: balance),
                  const SizedBox(height: 16),
                ],
                if (widget.progress != null) ...[
                  widget.progress!,
                  const SizedBox(height: 24),
                ],
                Text(
                  l10n.rewardsSpendTitle,
                  style: AppTypography.sectionTitle(color: fox.ink),
                ),
                const SizedBox(height: 12),
                SegmentedPills<_Filter>(
                  value: _filter,
                  onChanged: (f) => setState(() => _filter = f),
                  options: [
                    SegmentOption(_Filter.all, l10n.rewardsFilterAll),
                    SegmentOption(
                      _Filter.discounts,
                      l10n.rewardsFilterDiscounts,
                    ),
                    SegmentOption(_Filter.perks, l10n.rewardsFilterPerks),
                  ],
                ),
                const SizedBox(height: 16),
                if (widget.perksSection != null &&
                    _filter != _Filter.discounts) ...[
                  widget.perksSection!,
                  const SizedBox(height: 4),
                ],
                if (items.isEmpty &&
                    (widget.perksSection == null ||
                        _filter == _Filter.discounts))
                  Padding(
                    padding: const EdgeInsets.only(top: 48),
                    child: Text(
                      l10n.rewardsNoneHere,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(color: fox.muted),
                    ),
                  )
                else
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RewardCard(item: item, balance: balance),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The coin, your balance and a white "Open wallet" pill, on ink.
class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    return InkCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: fox.gold, shape: BoxShape.circle),
            child: Icon(coinsIcon, color: fox.socialText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rewards are paid with earned Tokens only, so this is not
                // the total the Tokens chip shows.
                Text(
                  l10n.rewardsEarnedLabel,
                  style: AppTypography.body(size: 12, color: fox.inkCardMuted),
                ),
                Text(
                  l10n.rewardsBalanceTokens(format.format(balance)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bigNumber(color: fox.onMedia, size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Shrinks before the balance does when the text is large.
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Material(
                color: fox.surface,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => context.push(RouteNames.wallet),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          l10n.rewardsOpenWalletShort,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppTypography.button(color: fox.ink, size: 13.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardCard extends ConsumerWidget {
  const _RewardCard({required this.item, required this.balance});

  final RewardItem item;
  final int balance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    final fox = context.fox;
    final canRedeem = item.canAfford;
    final toGo = (item.coinCost - balance).clamp(0, item.coinCost);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  rewardTitle(l10n, item),
                  style: AppTypography.cardTitle(color: fox.ink),
                ),
              ),
              const SizedBox(width: 8),
              Icon(coinsIcon, size: 16, color: fox.socialText),
              const SizedBox(width: 4),
              Text(
                format.format(item.coinCost),
                style: AppTypography.cardTitle(color: fox.ink),
              ),
            ],
          ),
          if (item.description?.isNotEmpty ?? false) ...[
            const SizedBox(height: 4),
            Text(
              item.description!,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
          ],
          const SizedBox(height: 12),
          if (canRedeem)
            SecondaryButton(
              label: l10n.rewardsRedeem,
              onPressed: () => showRedeemSheet(
                context,
                item: item,
                balance: balance,
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: AppRadius.brPill,
              child: LinearProgressIndicator(
                value: item.coinCost == 0
                    ? 0
                    : (balance / item.coinCost).clamp(0, 1).toDouble(),
                minHeight: 6,
                backgroundColor: fox.sunken,
                color: fox.primaryStrong,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.rewardsToGo(format.format(toGo)),
              style: AppTypography.body(size: 12, color: fox.muted),
            ),
          ],
        ],
      ),
    );
  }
}
