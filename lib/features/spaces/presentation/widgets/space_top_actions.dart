import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/avatar_image.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// What every space screen has at the right of its top bar: the person's
/// photo, which opens Settings (the way to Profile and Sign out, which a space
/// has no tab for). With
/// [showSwitcher] the space the person is in comes first and opens the
/// switcher (Citizen or another role's space); only More turns it on, where
/// switching lives.
class SpaceTopActions extends ConsumerWidget {
  const SpaceTopActions({this.showSwitcher = false, super.key});

  final bool showSwitcher;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final name = user?.name ?? '';
    final spaces = ref.watch(availableSpacesProvider);
    final active = ref.watch(activeSpaceProvider);
    final roles = ref.watch(heldRolesProvider);
    final fox = context.fox;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSwitcher && spaces.length > 1)
          Tooltip(
            message: context.l10n.spaceSwitchTitle,
            child: TextButton(
              onPressed: () => unawaited(showSpaceSheet(context)),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                foregroundColor: fox.ink,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    active.icon,
                    size: 18,
                    color: spacePair(context.fox, active).foreground,
                  ),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 96),
                    child: Text(
                      spaceLabel(context.l10n, active, roles: roles),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        size: 13,
                        color: fox.ink,
                      ),
                    ),
                  ),
                  const Icon(Icons.expand_more_rounded, size: 18),
                ],
              ),
            ),
          ),
        // No Tokens here: a Foxer earns Tokens only as a citizen, so the
        // balance lives in the Citizen space.
        IconButton(
          tooltip: context.l10n.settingsTitle,
          onPressed: () => context.push(RouteNames.settings),
          icon: AvatarImage(
            url: user?.imageUrl,
            radius: 14,
            fallback: Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: AppTypography.display(size: 12, color: fox.primaryStrong),
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// How many notifications are unread, for the dot on the bell. Spaces cannot
/// import the notifications feature, so the app fills this in
/// (`bootstrap.dart`).
final spaceUnreadProvider = Provider<int>((ref) => 0);

/// The top row of a space's tab screens, as the Foxer mockups draw it: the
/// space the person is in, which opens the switcher, and the bell. The photo
/// and Settings stay on More.
class SpaceHeaderBar extends ConsumerWidget implements PreferredSizeWidget {
  const SpaceHeaderBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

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

    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      automaticallyImplyLeading: false,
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

/// The top bar of a space's screens: the title and the photo, and the space
/// switcher on More ([showSwitcher]).
class SpaceAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SpaceAppBar({
    required this.title,
    this.showSwitcher = false,
    super.key,
  });

  final String title;
  final bool showSwitcher;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    // The title sits at the left, in line with the content below it, so the
    // bar has no empty stretch there.
    return AppBar(
      centerTitle: false,
      titleSpacing: 16,
      title: Text(
        title,
        style: AppTypography.sheetTitle(color: context.fox.ink),
      ),
      actions: [SpaceTopActions(showSwitcher: showSwitcher)],
    );
  }
}
