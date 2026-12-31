import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/home/domain/home_categories.dart';
import 'package:flutter_template/features/home/presentation/controllers/home_filter.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_search_field.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_shortcuts.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/area_sheet.dart';
import 'package:flutter_template/shared/public_events/public_event_widgets.dart';
import 'package:flutter_template/shared/widgets/coins_chip.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Builds Home's video grid, a sliver: the feed [feedTab] (null is every
/// reel), with [categoryLabel] and [search] for its empty state. The routes
/// pass it in: the videos are the Republic's.
typedef HomeVideoGridBuilder = Widget Function(
  String? feedTab,
  String? categoryLabel,
  String search,
);

/// Home (HANDOFF Phase 2, `FlowHome`; mobile#748): the area, Tokens and
/// notifications, the search field, the category row, and a grid of the
/// Foxers' reels to scroll, with a floating Map button above the bottom bar.
/// Home is the search: the field and the row narrow the reels in place.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({required this.videoGrid, super.key});

  final HomeVideoGridBuilder videoGrid;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    final category = ref.watch(homeCategoryProvider);
    final search = ref.watch(homeSearchProvider);
    final feedTab = homeFeedTab(
      categories: category == null ? const [] : homeApiNames(category),
      search: search,
    );
    final l10n = context.l10n;
    final fox = context.fox;
    final area = ref.watch(areaFilterProvider);
    final areaSource = ref.watch(areaProvider.select((a) => a.source));
    final unread = ref.watch(notificationInboxProvider).value?.unreadCount ?? 0;

    return Scaffold(
      backgroundColor: fox.ground,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: fox.primaryStrong,
              backgroundColor: fox.surface,
              onRefresh: () async {
                ref.invalidate(feedControllerProvider(feedTab));
                final cards = homeCardsKey(feedTab);
                if (cards != null) ref.invalidate(providerCardsProvider(cards));
                try {
                  await ref.read(feedControllerProvider(feedTab).future);
                } on Object {
                  // Ignored: the grid shows its own error and retry.
                }
              },
              child: CustomScrollView(
                // Always scrollable, so a short grid can still be pulled down.
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    sliver: SliverToBoxAdapter(
                      child: HomeHeader(
                        // With the device position the label is the city it
                        // is in; "Near you" when that is unknown.
                        area: homeAreaLabel(l10n, area, areaSource),
                        unread: unread,
                      ),
                    ),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverToBoxAdapter(child: HomeSearchField()),
                  ),
                  // All, what an event needs most, and More: one narrows the
                  // reels below to its Foxers. It scrolls away with them.
                  const SliverToBoxAdapter(child: HomeShortcuts()),
                  // Events chosen: the free events to join come first, with
                  // the event reels below (mobile#794). No room when none.
                  if (category == 'events')
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: FreeEventsRow(
                          key: const Key('home-free-events'),
                          title: (onSeeAll) => Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.publicEventsTitle,
                                  style: AppTypography.sectionTitle(
                                    color: fox.ink,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: onSeeAll,
                                child: Text(l10n.seeAll),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  widget.videoGrid(
                    feedTab,
                    category == null ? null : homeCategoryLabel(l10n, category),
                    search,
                  ),
                  // The last row clears the bottom bar and the Map button.
                  const SliverToBoxAdapter(
                    child: SizedBox(height: FoxBottomNav.overlap),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            // 16 above the bottom bar, which the shell adds to the padding.
            bottom: MediaQuery.paddingOf(context).bottom + 16,
            child: Center(
              child: _MapButton(
                onTap: () => unawaited(context.push(RouteNames.homeMap)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// With the device position the label is the city it is in; "Near you" when
/// that is unknown.
String? homeAreaLabel(
  AppLocalizations l10n,
  AreaFilter area,
  AreaSource source,
) =>
    source == AreaSource.device && area.hasPoint
        ? (area.label ?? l10n.homeNearYou)
        : area.label;

/// Home's top row: area, Tokens and notifications. The map shows it too.
class HomeHeader extends StatelessWidget {
  const HomeHeader({required this.area, required this.unread, super.key});

  final String? area;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final area = this.area;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              borderRadius: AppRadius.brPill,
              onTap: () => showAreaSheet(context),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: fox.primaryStrong,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        area != null && area.isNotEmpty
                            ? area
                            : l10n.homeLocationChoose,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: fox.muted,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const CoinsChip(trailingGap: 6),
        Stack(
          clipBehavior: Clip.none,
          children: [
            FoxIconButton(
              icon: Icons.notifications_none_rounded,
              tooltip: unread > 0
                  ? l10n.homeNotificationsUnread(unread)
                  : l10n.notifications,
              onPressed: () => unawaited(
                context.push(RouteNames.notifications),
              ),
            ),
            if (unread > 0)
              Positioned(
                top: 9,
                right: 10,
                child: IgnorePointer(
                  child: Container(
                    key: const Key('home-unread-dot'),
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: fox.primaryStrong,
                      shape: BoxShape.circle,
                      border: Border.all(color: fox.surface, width: 1.5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.brPill,
        boxShadow: AppEffects.floatShadow,
      ),
      child: Material(
        color: fox.ink,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.map_outlined, size: 18, color: fox.onMedia),
                const SizedBox(width: 8),
                Text(
                  context.l10n.homeGridMap,
                  style: AppTypography.display(size: 14, color: fox.onMedia),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
