import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// How many notifications are unread, for the dot on the bell. Spaces cannot
/// import the notifications feature, so the app fills this in
/// (`bootstrap.dart`).
final spaceUnreadProvider = Provider<int>((ref) => 0);

/// The top row of a space's tab screens, as the Foxer mockups draw it: the
/// space the person is in, which opens the switcher, and the bell. Settings
/// (the way to Profile) is a row on More. With [title] the screen's name sits
/// under the row; a page opened over a tab also gets a back button.
class SpaceHeaderBar extends ConsumerWidget implements PreferredSizeWidget {
  const SpaceHeaderBar({this.title, super.key});

  final String? title;

  static const double _rowHeight = 64;
  static const double _titleHeight = 44;

  @override
  Size get preferredSize =>
      Size.fromHeight(_rowHeight + (title == null ? 0 : _titleHeight));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fox = context.fox;
    final l10n = context.l10n;
    final active = ref.watch(activeSpaceProvider);
    final roles = ref.watch(heldRolesProvider);
    final canSwitch = ref.watch(availableSpacesProvider).length > 1;
    final unread = ref.watch(spaceUnreadProvider);
    final pair = spacePair(fox, active);
    final label = spaceLabel(l10n, active, roles: roles);

    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;

    return AppBar(
      toolbarHeight: _rowHeight,
      titleSpacing: canPop ? 0 : 16,
      automaticallyImplyLeading: canPop,
      bottom: title == null
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(_titleHeight),
              child: Container(
                height: _titleHeight,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.screenTitle(color: fox.ink),
                ),
              ),
            ),
      title: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          button: canSwitch,
          label: l10n.spaceSwitchTitle,
          value: label,
          excludeSemantics: true,
          child: Material(
            color: fox.surface,
            shape: StadiumBorder(side: BorderSide(color: fox.line)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap:
                  canSwitch ? () => unawaited(showSpaceSheet(context)) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 12, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: pair.background,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          active.icon,
                          size: 18,
                          color: pair.foreground,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: AppTypography.button(color: fox.ink),
                      ),
                      if (canSwitch) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.expand_more_rounded,
                          size: 18,
                          color: fox.muted,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        Semantics(
          button: true,
          label: l10n.notifications,
          value: unread > 0 ? '$unread' : null,
          excludeSemantics: true,
          child: Material(
            color: fox.surface,
            shape: CircleBorder(side: BorderSide(color: fox.line)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => unawaited(context.push(RouteNames.notifications)),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.notifications_rounded, size: 22, color: fox.ink),
                    if (unread > 0)
                      Positioned(
                        top: 9,
                        right: 10,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: fox.danger,
                            shape: BoxShape.circle,
                            border: Border.all(color: fox.surface, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}
