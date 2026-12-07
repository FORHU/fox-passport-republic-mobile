import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/spaces/data/new_foxer.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/spaces/domain/partner_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/leaderboard_more_row.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/more_row.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/passport_more_row.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_tour_content.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/public_agreements/public_agreements_repository.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:go_router/go_router.dart';

/// The Event space's More tab: the things that are not a tab of their own,
/// laid out like the Venue space's.
class EventMorePage extends ConsumerWidget {
  const EventMorePage({super.key});

  Future<void> _openWeb(BuildContext context) async {
    final message = context.l10n.onboardingWebNotConfigured;
    final opened = await openWebApp('/creator-dashboard');
    if (!opened && context.mounted) showTopToast(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final invites = ref.watch(partnersWaitingProvider(PartnerSide.eventFoxer));
    // Match requests waiting for this Event Foxer's answer (mobile#534).
    final toAnswer =
        ref.watch(matchRequestInboxProvider).asData?.value.length ?? 0;
    // Requests to make a package's event public (mobile#577).
    final publicOn = ref.watch(publicEventsEnabledProvider);
    final goPublic = ref.watch(publicRequestsProvider).value?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: SpaceAppBar(title: l10n.moreTitle, showSwitcher: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const PassportMoreRow(space: AppSpace.event),
          const SizedBox(height: 8),
          const LeaderboardMoreRow(space: AppSpace.event),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.qr_code_scanner_rounded,
            title: l10n.spaceTabCheckIn,
            onTap: () => context.push(RouteNames.spaceEventCheckIn),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.qr_code_2_rounded,
            title: l10n.perkScanTitle,
            onTap: () => context.push(RouteNames.perkScan),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.redeem_outlined,
            title: l10n.perksYours,
            onTap: () => context.push(RouteNames.perksOffered),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.chat_bubble_outline_rounded,
            title: l10n.messages,
            onTap: () => context.push(RouteNames.spaceEventMessages),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.handshake_outlined,
            title: l10n.partnersOpenRow,
            badge: invites == 0 ? null : '$invites',
            onTap: () => context.push(RouteNames.spaceEventPartners),
          ),
          const SizedBox(height: 8),
          MoreRow(
            key: const Key('more-match-requests'),
            icon: Icons.mark_email_unread_outlined,
            title: l10n.mrTitle,
            badge: toAnswer == 0 ? null : '$toAnswer',
            onTap: () => context.push(RouteNames.matchRequestsInbox),
          ),
          const SizedBox(height: 8),
          if (publicOn) ...[
            MoreRow(
              key: const Key('more-public-requests'),
              icon: Icons.public,
              title: l10n.publicRequestsTitle,
              badge: goPublic == 0 ? null : '$goPublic',
              onTap: () => context.push(RouteNames.publicRequests),
            ),
            const SizedBox(height: 8),
          ],
          MoreRow(
            icon: Icons.groups_outlined,
            title: l10n.teamTitle,
            onTap: () => context.push(RouteNames.spaceTeamEvents),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.how_to_reg_outlined,
            title: l10n.bidsTitle,
            onTap: () => context.push(RouteNames.spaceBidEvents),
          ),
          const SizedBox(height: 8),
          // Other Event Foxers' packages being put together (api#460).
          MoreRow(
            icon: Icons.inventory_2_outlined,
            title: l10n.openPackagesTitle,
            onTap: () => context.push(RouteNames.spaceEventOpenPackages),
          ),
          const SizedBox(height: 24),
          MoreRow(
            icon: Icons.swap_horiz_rounded,
            title: l10n.spaceSwitchTitle,
            onTap: () => showSpaceSheet(context),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.tour_outlined,
            title: l10n.tourTake,
            onTap: () => unawaited(
              restartSpaceTour(
                ref,
                context,
                NewFoxerSpace.event,
                RouteNames.spaceEvent,
              ),
            ),
          ),
          const SizedBox(height: 8),
          MoreRow(
            icon: Icons.open_in_new_rounded,
            title: l10n.spaceManageOnWeb,
            onTap: () => _openWeb(context),
          ),
        ],
      ),
    );
  }
}
