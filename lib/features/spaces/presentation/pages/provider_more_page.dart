import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/spaces/data/new_foxer.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/leaderboard_more_row.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/more_row.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/passport_more_row.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_tour_content.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:go_router/go_router.dart';

/// The Provider space's More tab: what is not a tab of its own.
class ProviderMorePage extends ConsumerWidget {
  const ProviderMorePage({required this.kind, super.key});

  final ProviderKind kind;

  Future<void> _openWeb(BuildContext context) async {
    final message = context.l10n.onboardingWebNotConfigured;
    final opened = await openWebApp('/creator-dashboard');
    if (!opened && context.mounted) showTopToast(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final waiting = ref
            .watch(supplyRequestsProvider(kind.request))
            .asData
            ?.value
            .where((r) => r.needsReply)
            .length ??
        0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: SpaceAppBar(title: l10n.moreTitle, showSwitcher: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PassportMoreRow(space: kind.space),
          const SizedBox(height: 8),
          LeaderboardMoreRow(space: kind.space),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.inbox_outlined,
            title: l10n.requestsTitle,
            badge: waiting == 0 ? null : '$waiting',
            onTap: () => context.push(kind.requests),
          ),
          const SizedBox(height: 8),
          MoreRow(
            key: const Key('provider-more-bookings'),
            icon: Icons.event_available_outlined,
            title: l10n.itemBookingsReceivedTitle,
            onTap: () => context.push(kind.bookings),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.inventory_2_outlined,
            title: l10n.openPackagesTitle,
            onTap: () => context.push(kind.openPackages),
          ),
          const SizedBox(height: 8),
          if (!kind.isGear) ...[
            MoreRow(
              icon: Icons.event_available_outlined,
              title: l10n.openSlotsTitle,
              onTap: () => context.push(kind.slots),
            ),
            const SizedBox(height: 8),
          ],
          MoreRow(
            icon: Icons.chat_bubble_outline_rounded,
            title: l10n.messages,
            onTap: () => context.push(kind.messages),
          ),
          const SizedBox(height: 24),
          MoreRow(
            icon: Icons.swap_horiz_rounded,
            title: l10n.spaceSwitchTitle,
            onTap: () => unawaited(showSpaceSheet(context)),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.tour_outlined,
            title: l10n.tourTake,
            onTap: () => unawaited(
              restartSpaceTour(
                ref,
                context,
                kind.isGear ? NewFoxerSpace.gear : NewFoxerSpace.services,
                kind.root,
              ),
            ),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.open_in_new_rounded,
            title: l10n.spaceManageOnWeb,
            onTap: () => unawaited(_openWeb(context)),
          ),
        ],
      ),
    );
  }
}
