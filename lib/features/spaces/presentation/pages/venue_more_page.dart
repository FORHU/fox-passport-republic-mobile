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
import 'package:flutter_template/features/spaces/presentation/widgets/more_layout.dart';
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

/// The Venue space's More tab: the things that are not a tab of their own.
class VenueMorePage extends ConsumerWidget {
  const VenueMorePage({super.key});

  Future<void> _openWeb(BuildContext context) async {
    final message = context.l10n.onboardingWebNotConfigured;
    final opened = await openWebApp('/creator-dashboard');
    if (!opened && context.mounted) showTopToast(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Requests to make an event public at this venue (mobile#577).
    final publicOn = ref.watch(publicEventsEnabledProvider);
    final goPublic = ref.watch(publicRequestsProvider).value?.length ?? 0;
    final waiting = ref
            .watch(venueRequestsProvider)
            .asData
            ?.value
            .where(
              (r) => r.needsReply,
            )
            .length ??
        0;
    final partnersWaiting =
        ref.watch(partnersWaitingProvider(PartnerSide.mayor));
    // Match requests at this Mayor's venues, waiting for an answer
    // (mobile#534).
    final toAnswer =
        ref.watch(matchRequestInboxProvider).asData?.value.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: SpaceAppBar(title: l10n.moreTitle, showSwitcher: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // What is used most is one tap away, three to a row.
          Row(
            children: [
              Expanded(
                child: MoreQuickTile(
                  icon: Icons.qr_code_scanner_rounded,
                  title: l10n.spaceTabCheckIn,
                  onTap: () => context.push(RouteNames.spaceVenueCheckIn),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MoreQuickTile(
                  icon: Icons.inbox_outlined,
                  title: l10n.requestsTitle,
                  badge: waiting == 0 ? null : '$waiting',
                  onTap: () => context.push(RouteNames.spaceVenueRequests),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MoreQuickTile(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: l10n.messages,
                  onTap: () => context.push(RouteNames.spaceVenueMessages),
                ),
              ),
              const SizedBox(width: 8),
              // Packages being put together, to apply to (api#460).
              Expanded(
                child: MoreQuickTile(
                  icon: Icons.inventory_2_outlined,
                  title: l10n.openPackagesTitle,
                  onTap: () => context.push(RouteNames.spaceVenueOpenPackages),
                ),
              ),
            ],
          ),
          // Shown only while a match request at one of the venues waits for
          // the Mayor, so the page keeps its one-screen layout otherwise.
          if (toAnswer > 0) ...[
            const SizedBox(height: 12),
            MoreRow(
              key: const Key('more-match-requests'),
              icon: Icons.mark_email_unread_outlined,
              title: l10n.mrTitle,
              badge: '$toAnswer',
              onTap: () => context.push(RouteNames.matchRequestsInbox),
            ),
          ],
          MoreSectionLabel(l10n.moreSectionGrow),
          MoreGrid(
            children: [
              if (publicOn)
                MoreRow(
                  key: const Key('more-public-requests'),
                  icon: Icons.public,
                  title: context.l10n.publicRequestsTitle,
                  badge: goPublic == 0 ? null : '$goPublic',
                  onTap: () => context.push(RouteNames.publicRequests),
                ),
              MoreRow(
                icon: Icons.handshake_outlined,
                title: l10n.partnersTitle,
                badge: partnersWaiting == 0 ? null : '$partnersWaiting',
                compact: true,
                onTap: () => context.push(RouteNames.spaceVenuePartners),
              ),
              MoreRow(
                icon: Icons.local_offer_outlined,
                title: l10n.promotionsTitle,
                compact: true,
                onTap: () => context.push(RouteNames.spaceVenuePromotions),
              ),
              MoreRow(
                icon: Icons.groups_outlined,
                title: l10n.teamTitle,
                compact: true,
                onTap: () => context.push(RouteNames.spaceTeamVenues),
              ),
              const LeaderboardMoreRow(space: AppSpace.venue, compact: true),
            ],
          ),
          MoreSectionLabel(l10n.moreSectionYou),
          const PassportMoreRow(space: AppSpace.venue),
          MoreSectionLabel(l10n.moreSectionAccount),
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
                NewFoxerSpace.venue,
                RouteNames.spaceVenue,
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
