import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/gamification/data/achievements_repository.dart';
import 'package:flutter_template/features/gamification/data/milestones_repository.dart';
import 'package:flutter_template/features/gamification/domain/milestones.dart';
import 'package:flutter_template/features/gamification/presentation/milestone_labels.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// The progress half of Rewards (`FlowRewards`): the next reward, four tiles
/// that open Leaderboard, Milestones, Challenges and Achievements, and the
/// challenges still running. Passed into the Rewards page by the route.
class RewardsProgress extends ConsumerWidget {
  const RewardsProgress({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summary = ref.watch(milestonesProvider).value;
    final achievements = ref.watch(achievementsProvider).value;
    final next = summary?.closest;
    final active = [
      for (final c in summary?.challenges ?? const <Challenge>[])
        if (!c.isCompleted) c,
    ];
    final tiers = [
      for (final m in summary?.milestones ?? const <Milestone>[]) ...m.tiers,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (next != null) ...[
          _NextReward(milestone: next),
          const SizedBox(height: 16),
        ],
        _TileGrid(
          tiles: [
            _Tile(
              icon: Icons.leaderboard_outlined,
              title: l10n.leaderboardTitle,
              subtitle: l10n.rewardsLeaderboardSub,
              route: RouteNames.leaderboard,
            ),
            _Tile(
              icon: Icons.flag_outlined,
              title: l10n.milestonesTitle,
              subtitle: summary == null
                  ? null
                  : l10n.rewardsMilestonesSub(
                      tiers.where((t) => t.isReached).length,
                      tiers.length,
                    ),
              route: RouteNames.milestones,
            ),
            _Tile(
              icon: Icons.bolt_outlined,
              title: l10n.challengesTitle,
              subtitle: summary == null
                  ? null
                  : l10n.rewardsChallengesSub(active.length),
              route: RouteNames.challenges,
            ),
            _Tile(
              icon: Icons.military_tech_outlined,
              title: l10n.achievementsTitle,
              subtitle: achievements == null
                  ? null
                  : l10n.rewardsAchievementsSub(
                      achievements.earned(withFoxer: false),
                      achievements.totalTiers(withFoxer: false) -
                          achievements.earned(withFoxer: false),
                    ),
              route: RouteNames.achievements,
            ),
          ],
        ),
        if (active.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            l10n.rewardsActiveChallenges,
            style: AppTypography.sectionTitle(color: context.fox.ink),
          ),
          const SizedBox(height: 12),
          for (final c in active)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ChallengeCard(challenge: c),
            ),
        ],
      ],
    );
  }
}

/// "NEXT REWARD" on `primarySoft`: what is left on the closest milestone,
/// what it pays, and a 5-segment bar.
class _NextReward extends StatelessWidget {
  const _NextReward({required this.milestone});

  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final m = milestone;
    final tier = m.next!;
    final filled = (m.progressPercentage / 20).floor().clamp(0, 5);
    final reward = l10n.milestonesTokensReward(tier.tokens);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fox.primarySoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: fox.primarySoftBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(l10n.rewardsNextReward, color: fox.primaryText),
          const SizedBox(height: 6),
          Text(
            l10n.rewardsNextTo(
              milestoneMoreLabel(context, m, m.remaining),
              m.name,
            ),
            style: AppTypography.body(
              size: 17,
              color: fox.ink,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tier.badgeName == null
                ? reward
                : '$reward · ${l10n.milestonesBadgeReward(tier.badgeName!)}',
            style: AppTypography.body(size: 13, color: fox.primaryText),
          ),
          const SizedBox(height: 12),
          Semantics(
            label: l10n.achievementsPercent(m.progressPercentage.round()),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: i < filled ? fox.primaryStrong : fox.surface,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile {
  const _Tile({
    required this.icon,
    required this.title,
    required this.route,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String route;
}

/// Two by two, each tile as tall as the taller of its row.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _TileCard(tile: tiles[i])),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < tiles.length
                      ? _TileCard(tile: tiles[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TileCard extends StatelessWidget {
  const _TileCard({required this.tile});

  final _Tile tile;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(tile.route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(tile.icon, color: fox.ink),
              const SizedBox(height: 10),
              Text(
                tile.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  color: fox.ink,
                  weight: FontWeight.w700,
                ),
              ),
              if (tile.subtitle != null)
                Text(
                  tile.subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 12, color: fox.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A running challenge: name, what it asks, the Tokens it pays and how far
/// along you are.
class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final c = challenge;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(16),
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
                  c.name,
                  style: AppTypography.body(
                    color: fox.ink,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: fox.goldSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.rewardsChallengeTokens(c.tokens),
                  style: AppTypography.body(
                    size: 12,
                    color: fox.socialText,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (c.description != null) ...[
            const SizedBox(height: 4),
            Text(
              c.description!,
              style: AppTypography.body(size: 13, color: fox.muted),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: c.progress,
                    minHeight: 6,
                    backgroundColor: fox.sunken,
                    color: fox.primaryStrong,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                l10n.achievementsCount(c.currentCount, c.target),
                style: AppTypography.body(
                  size: 12,
                  color: fox.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
