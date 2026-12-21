import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/messages/data/messages_realtime.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/notifications/data/notifications_realtime.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/matches/match_request_item.dart';
import 'package:flutter_template/shared/reward_moment/reward_moments.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/tour/citizen_tour.dart';
import 'package:flutter_template/shared/widgets/animated_bottom_navigation.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

/// App shell: hosts the tabs (one navigator each) and the bottom navigation.
///
/// ADD or REMOVE tabs by editing `_destinations` — no other changes needed.
class MainLayout extends ConsumerStatefulWidget {
  const MainLayout({required this.navigationShell, this.popups, super.key});

  /// The tabs, each with its own navigator, and which one is showing.
  final StatefulNavigationShell navigationShell;

  /// The popups open in the tabs; the bar fades out while any is open.
  final ShellPopups? popups;

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.popups?.reset();
    // Tokens earned since the last look.
    unawaited(_offerRewards());
    // The first-run tour, once per account on this device, and again when
    // Settings asks for it.
    ref.listenManual(
      citizenTourRestartProvider,
      (_, __) => unawaited(_offerTour(force: true)),
    );
    unawaited(_offerTour());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_offerRewards());
  }

  /// Shows what was earned since the last look, unless another screen is on
  /// top of the shell right now.
  Future<void> _offerRewards() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    await showPendingRewardMoments(context, ref);
  }

  /// Waits for the bar, which is what the tour points at, to be drawn, then
  /// plays it, unless the person has moved off the Home tab.
  Future<void> _offerTour({bool force = false}) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || widget.navigationShell.currentIndex != 0) return;
    await offerCitizenTour(context, ref, force: force);
  }

  @override
  Widget build(BuildContext context) {
    // Live updates for chats and the bell for as long as the shell is up.
    ref
      ..watch(messagesRealtimeProvider)
      ..watch(notificationsRealtimeProvider)
      ..watch(ticketsRealtimeProvider);

    // ── Tab definitions ────────────────────────────────────────────────────
    // Each entry pairs a [NavBarItem] with its root route. The active tab is
    // resolved by matching the current location against `route`.
    //
    // TO CUSTOMIZE: replace the placeholder entries below with your own
    // feature pages. Keep `RouteNames.*` in sync with `route_names.dart`.
    final destinations = <_Destination>[
      _Destination(
        item: NavBarItem(
          label: context.l10n.home,
          icon: FontAwesomeIcons.solidHouse.data,
          activeIcon: FontAwesomeIcons.solidHouse.data,
          faIcon: FontAwesomeIcons.solidHouse,
        ),
        route: RouteNames.home,
      ),
      _Destination(
        item: NavBarItem(
          label: context.l10n.republicTitle,
          icon: FontAwesomeIcons.solidComments.data,
          activeIcon: FontAwesomeIcons.solidComments.data,
          faIcon: FontAwesomeIcons.solidComments,
        ),
        route: RouteNames.republic,
      ),
      _Destination(
        item: NavBarItem(
          label: context.l10n.bookings,
          icon: FontAwesomeIcons.solidCalendar.data,
          activeIcon: FontAwesomeIcons.solidCalendar.data,
          faIcon: FontAwesomeIcons.solidCalendar,
          badgeLabel: _countLabel(ref.watch(needsYouCountProvider)),
        ),
        route: RouteNames.tickets,
      ),
      _Destination(
        item: NavBarItem(
          label: context.l10n.messages,
          icon: FontAwesomeIcons.solidComment.data,
          activeIcon: FontAwesomeIcons.solidComment.data,
          faIcon: FontAwesomeIcons.solidComment,
          badgeLabel: _unreadLabel(ref),
        ),
        route: RouteNames.messages,
      ),
      _Destination(
        item: NavBarItem(
          label: context.l10n.passport,
          icon: FontAwesomeIcons.solidUser.data,
          activeIcon: FontAwesomeIcons.solidUser.data,
          faIcon: FontAwesomeIcons.solidUser,
        ),
        route: RouteNames.passport,
      ),
    ];

    assert(
      listEquals(
        [for (final d in destinations) d.route],
        RouteNames.shellTabs,
      ),
      'Tab bar order must match RouteNames.shellTabs (the shell branch order).',
    );

    final currentIndex = widget.navigationShell.currentIndex;

    // The tabs scroll under the floating bar; each ends with
    // FoxBottomNav.overlap of bottom padding.
    return Scaffold(
      backgroundColor: context.fox.ground,
      extendBody: true,
      body: widget.navigationShell,
      bottomNavigationBar: _StepAside(
        popups: widget.popups,
        child: FoxBottomNav(
          items: [for (final d in destinations) d.item],
          currentIndex: currentIndex,
          itemKeys: [
            for (var i = 0; i < destinations.length; i++) citizenTabKey(i),
          ],
          // Tapping the tab you are on goes back to its first screen.
          onTap: (index) => widget.navigationShell.goBranch(
            index,
            initialLocation: index == currentIndex,
          ),
        ),
      ),
    );
  }

  static String? _countLabel(int count) {
    if (count == 0) return null;
    return count > 99 ? '99+' : '$count';
  }

  static String? _unreadLabel(WidgetRef ref) {
    final items = ref.watch(conversationsProvider).asData?.value;
    final count = items?.fold<int>(
          0,
          (total, conversation) => total + conversation.unreadCount,
        ) ??
        0;
    if (count == 0) return null;
    return count > 99 ? '99+' : '$count';
  }
}

/// Fades the bar out, and lets taps through, while a popup is open in a tab,
/// so the popup is not drawn under it. The bar keeps its place, so the tabs'
/// bottom padding does not jump.
class _StepAside extends StatelessWidget {
  const _StepAside({required this.popups, required this.child});

  final ShellPopups? popups;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final open = popups?.open;
    if (open == null) return child;
    return ValueListenableBuilder<int>(
      valueListenable: open,
      builder: (context, count, child) => IgnorePointer(
        ignoring: count > 0,
        child: AnimatedOpacity(
          opacity: count > 0 ? 0 : 1,
          duration: const Duration(milliseconds: 150),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _Destination {
  const _Destination({required this.item, required this.route});

  final NavBarItem item;
  final String route;
}
