import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/widgets/animated_bottom_navigation.dart';
import 'package:flutter_template/theme/tokens/effects.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// The Night out bottom bar (`HANDOFF.md` Phase 1): a floating pill of
/// icon-only destinations. Each label stays as semantics and tooltip text.
///
/// Content scrolls under the bar, so the host `Scaffold` sets
/// `extendBody: true` and each tab's scroll view ends with [overlap] of
/// bottom padding. It takes any list of [NavBarItem]s, so the role shells can
/// switch to it later; their avatar fields are ignored.
class FoxBottomNav extends StatelessWidget {
  const FoxBottomNav({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.itemKeys,
    super.key,
  });

  /// Bottom padding for a scroll view under the bar, so its last item clears
  /// it: the 64 bar, its distance from the edge and some room.
  static const double overlap = 100;

  /// How far the bar sits from the bottom edge on every phone (mobile#711),
  /// so it lands in the same place on iPhone and Android alike. Low, the way
  /// Instagram's tab icons sit just above the home indicator: the indicator
  /// line is drawn within 13 of the edge, so 20 still clears it.
  static const double edgeGap = 20;

  /// The tallest inset that is only a gesture line (an iPhone home
  /// indicator, an Android gesture bar), which the bar may sit inside.
  static const double _gestureInset = 34;

  /// The space under the bar: [edgeGap] from the screen edge, or 4 above
  /// on-screen system buttons, which are taller than a gesture line.
  static double gapBelow(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    return inset > _gestureInset ? inset + 4 : edgeGap;
  }

  final List<NavBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// A key for each destination, for something that points at one (a tour).
  final List<GlobalKey>? itemKeys;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    // The safe area only keeps the sides clear; [gapBelow] places the bottom.
    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, gapBelow(context)),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: fox.surface,
            borderRadius: AppRadius.brPill,
            border: Border.all(color: fox.line),
            boxShadow: AppEffects.navShadow,
          ),
          // Ink needs a Material above it but below the pill's fill, or the
          // press highlight is painted over.
          child: Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: KeyedSubtree(
                      key: itemKeys != null && i < itemKeys!.length
                          ? itemKeys![i]
                          : null,
                      child: _Cell(
                        item: items[i],
                        selected: i == currentIndex,
                        onTap: () => onTap(i),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Counts the sheets, menus and dialogs open in the tab navigators, so the
/// floating bar can step aside for them: a sheet opened inside a tab is
/// drawn under the bar, which `extendBody` lays over the tabs.
///
/// Give each tab branch its own [ShellPopupObserver]; they share [open].
class ShellPopups {
  /// How many popups are open in the tabs right now.
  final ValueNotifier<int> open = ValueNotifier<int>(0);

  int _count = 0;

  /// Starts again from none: a new shell has new tab navigators, and a shell
  /// torn down under an open sheet never reported its pop.
  void reset() => open.value = _count = 0;

  void _add(Route<dynamic>? route, int delta) {
    if (route is! PopupRoute) return;
    _count += delta;
    // Routes change during a navigator's own build; update after the frame.
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => open.value = _count)
      ..ensureVisualUpdate();
  }
}

/// Reports one tab navigator's popups to [ShellPopups].
class ShellPopupObserver extends NavigatorObserver {
  ShellPopupObserver(this._popups);

  final ShellPopups _popups;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _popups._add(route, 1);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _popups._add(route, -1);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _popups._add(route, -1);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _popups
      .._add(oldRoute, -1)
      .._add(newRoute, 1);
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavBarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final badge = item.badgeLabel;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      value: badge,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        excludeFromSemantics: true,
        // Pressed: a soft pill behind the icon, no ripple.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            splashColor: Colors.transparent,
            highlightColor: fox.ground,
            child: Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      end: selected ? fox.primaryStrong : fox.muted,
                    ),
                    duration: const Duration(milliseconds: 150),
                    builder: (context, color, _) => item.faIcon != null
                        ? FaIcon(item.faIcon, size: 24, color: color)
                        : Icon(item.activeIcon, size: 24, color: color),
                  ),
                  if (badge != null || item.showBadge)
                    // A count's centre sits on the icon's top-right corner;
                    // a wider count grows away from the icon.
                    Positioned(
                      left: badge == null ? 18 : 15,
                      top: badge == null ? -2 : -9,
                      child: _Badge(label: badge),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A count in a `primaryStrong` pill with a 2 px ring in the bar's colour,
/// or a plain dot without a count.
class _Badge extends StatelessWidget {
  const _Badge({this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final dot = label == null;
    return Container(
      constraints: BoxConstraints(
        minWidth: dot ? 12 : 18,
        minHeight: dot ? 12 : 18,
      ),
      padding: dot ? null : const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fox.primaryStrong,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: fox.surface, width: 2),
      ),
      child: dot
          ? null
          : Text(
              label!,
              style: AppTypography.display(size: 10.5, color: fox.onPrimary)
                  .copyWith(height: 1),
            ),
    );
  }
}
