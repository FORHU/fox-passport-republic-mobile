import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/foxers/foxer_roles.dart';
import 'package:flutter_template/shared/roles/role_request.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// The name of a space, as the person reads it. [roles] are the roles they
/// hold.
String spaceLabel(
  AppLocalizations l10n,
  AppSpace space, {
  List<String> roles = const [],
}) =>
    switch (space) {
      AppSpace.citizen => l10n.spaceCitizen,
      AppSpace.venue => l10n.spaceVenue,
      AppSpace.event => l10n.spaceEvent,
      AppSpace.gear => l10n.spaceGear,
      AppSpace.services => l10n.spaceServices,
      AppSpace.organizer => l10n.spaceOrganizer,
    };

String spaceHint(
  AppLocalizations l10n,
  AppSpace space, {
  List<String> roles = const [],
}) =>
    switch (space) {
      AppSpace.citizen => l10n.spaceCitizenHint,
      AppSpace.venue => l10n.spaceVenueHint,
      AppSpace.event => l10n.spaceEventHint,
      AppSpace.gear => l10n.spaceGearHint,
      AppSpace.services => l10n.spaceServicesHint,
      AppSpace.organizer => l10n.spaceOrganizerHint,
    };

/// What a provider's Listings tab is called: Gear, Services or Performances.
String listingsLabel(
  AppLocalizations l10n,
  ProviderKind kind, {
  List<String> roles = const [],
}) =>
    kind.isGear ? l10n.providerGear : l10n.providerServices;

/// The colour a space is known by: the role's own for the spaces that have
/// one, and a neutral white for Citizen.
Color spaceColor(AppSpace space) => switch (space) {
      AppSpace.citizen => AppColors.textPrimary,
      AppSpace.venue => AppColors.roleVenue,
      AppSpace.event => AppColors.roleEvent,
      AppSpace.gear => AppColors.roleGear,
      AppSpace.services => AppColors.roleTalent,
      AppSpace.organizer => AppColors.roleOrganizer,
    };

/// The colours a space is shown in: its role's pair from `FoxColors`, and
/// the Citizen pair for Citizen. Both Provider spaces share the Provider pair.
FoxPair spacePair(FoxColors fox, AppSpace space) => switch (space) {
      AppSpace.citizen => fox.roleCitizen,
      AppSpace.venue => fox.roleVenue,
      AppSpace.event => fox.roleEvent,
      AppSpace.gear || AppSpace.services => fox.roleProvider,
      AppSpace.organizer => fox.roleCoordinator,
    };

/// Lets someone who holds a role choose where to work: Citizen, or the space
/// each role opens (`HANDOFF.md` Phase 9, Switch space). Choosing one swaps
/// the whole shell, with its own bottom bar.
Future<void> showSpaceSheet(BuildContext context) {
  return showFoxSheet<void>(
    context: context,
    title: context.l10n.spaceSwitchTitle,
    builder: (_) => const _SpaceSheet(),
  );
}

class _SpaceSheet extends ConsumerWidget {
  const _SpaceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final spaces = ref.watch(availableSpacesProvider);
    final roles = ref.watch(heldRolesProvider);
    final active = ref.watch(activeSpaceProvider);
    final waiting = [
      for (final request in ref.watch(myRoleRequestsProvider).asData?.value ??
          const <RoleRequestSummary>[])
        if (request.isOpen && !roles.contains(request.roleType))
          ...FoxerRole.of([request.roleType]).where((r) => r.isFoxer),
    ];

    Future<void> choose(AppSpace space) async {
      final router = GoRouter.of(context);
      final navigator = Navigator.of(context);
      final overlay = Overlay.of(context, rootOverlay: true);
      final calm = MediaQuery.disableAnimationsOf(context);
      final switched =
          l10n.spaceSwitched(spaceLabel(l10n, space, roles: roles));
      navigator.pop();
      if (space == active) return;

      Future<void> change() async {
        await ref.read(activeSpaceProvider.notifier).select(space);
        router.go(space.root);
      }

      // The spaces are different apps, so the old one fades out and the new
      // one fades in rather than one jumping to the other.
      if (calm) {
        await change();
      } else {
        await _fadeThrough(overlay, change);
      }
      if (overlay.mounted) {
        showTopToastIn(
          overlay,
          switched,
          duration: const Duration(seconds: 2),
        );
      }
    }

    final organizer = spaces.contains(AppSpace.organizer);
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.spaceSwitchLine,
            style: AppTypography.caption(color: fox.muted, size: 13),
          ),
          const SizedBox(height: 14),
          for (final space in spaces)
            if (space != AppSpace.organizer)
              _SpaceRow(
                icon: space.icon,
                colors: spacePair(fox, space),
                title: spaceLabel(l10n, space, roles: roles),
                subtitle: spaceHint(l10n, space, roles: roles),
                selected: space == active,
                onTap: () => unawaited(choose(space)),
              ),
          for (final role in waiting)
            _SpaceRow(
              icon: _roleIcon(role),
              colors: role.colors(fox),
              title: role.label(l10n),
              subtitle: l10n.spacePendingHint,
              pending: true,
            ),
          if (organizer) ...[
            const SizedBox(height: 6),
            Text(
              l10n.spaceNotASpace.toUpperCase(),
              style: AppTypography.eyebrow(color: fox.muted),
            ),
            const SizedBox(height: 8),
            _SpaceRow(
              icon: AppSpace.organizer.icon,
              colors: fox.roleCoordinator,
              title: spaceLabel(l10n, AppSpace.organizer, roles: roles),
              subtitle: spaceHint(l10n, AppSpace.organizer, roles: roles),
              selected: active == AppSpace.organizer,
              onTap: () => unawaited(choose(AppSpace.organizer)),
            ),
          ],
          const SizedBox(height: 8),
          FoxButton(
            label: l10n.spaceApplyForRole,
            expand: true,
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              unawaited(router.push(RouteNames.roles));
            },
          ),
        ],
      ),
    );
  }

  static IconData _roleIcon(FoxerRole role) => switch (role) {
        FoxerRole.venue => AppSpace.venue.icon,
        FoxerRole.event => AppSpace.event.icon,
        FoxerRole.provider => AppSpace.services.icon,
        FoxerRole.coordinator => AppSpace.organizer.icon,
      };
}

/// One row of the sheet: a 36 icon circle in the role's colours, a title and
/// subtitle, and the state at the end: a check for the current space, a
/// chevron to switch, or a "Pending" chip when the role awaits approval.
class _SpaceRow extends StatelessWidget {
  const _SpaceRow({
    required this.icon,
    required this.colors,
    required this.title,
    required this.subtitle,
    this.selected = false,
    this.pending = false,
    this.onTap,
  });

  final IconData icon;
  final FoxPair colors;
  final String title;
  final String subtitle;
  final bool selected;
  final bool pending;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Semantics(
      button: !pending,
      selected: selected,
      enabled: !pending,
      child: Opacity(
        opacity: pending ? 0.6 : 1,
        child: InkWell(
          onTap: pending ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.background,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 20, color: colors.foreground),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.cardTitle(color: fox.ink),
                        ),
                        Text(
                          subtitle,
                          style: AppTypography.caption(color: fox.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (pending)
                    StatusChip(
                      label: context.l10n.spacePending,
                      colors: FoxPair(fox.goldSoft, fox.ink),
                    )
                  else if (selected)
                    Icon(Icons.check_rounded, color: fox.primaryStrong)
                  else
                    Icon(Icons.chevron_right_rounded, color: fox.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Covers the screen with the canvas colour, runs [change] behind it, and
/// fades back out.
Future<void> _fadeThrough(
  OverlayState overlay,
  Future<void> Function() change,
) async {
  final done = Completer<void>();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _FadeVeil(
      change: change,
      onDone: () {
        entry.remove();
        if (!done.isCompleted) done.complete();
      },
    ),
  );
  overlay.insert(entry);
  await done.future;
}

class _FadeVeil extends StatefulWidget {
  const _FadeVeil({required this.change, required this.onDone});

  final Future<void> Function() change;
  final VoidCallback onDone;

  @override
  State<_FadeVeil> createState() => _FadeVeilState();
}

class _FadeVeilState extends State<_FadeVeil>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    try {
      await _fade.animateTo(
        1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );
      await widget.change();
      // A moment for the new space to draw before it is uncovered.
      await Future<void>.delayed(const Duration(milliseconds: 60));
      if (!mounted) return;
      await _fade.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeIn,
      );
    } on Object {
      // Whatever went wrong, never leave the screen covered.
    } finally {
      widget.onDone();
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Absorbs taps while it is up, so nothing is pressed mid-switch.
    return FadeTransition(
      opacity: _fade,
      child: const ModalBarrier(color: AppColors.canvas, dismissible: false),
    );
  }
}

/// The space the person is in, as a small pill for a screen's top bar: a dot
/// in the space's colour and its name. It opens the switcher. Draws nothing
/// for someone with no role to switch to.
class SpaceSwitchButton extends ConsumerWidget {
  const SpaceSwitchButton({
    this.padding = const EdgeInsets.only(right: 8),
    this.compact = false,
    super.key,
  });

  /// Space around the pill.
  final EdgeInsets padding;

  /// Just the dot and a chevron, for a row that has no room for the name.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spaces = ref.watch(availableSpacesProvider);
    if (spaces.length < 2) return const SizedBox.shrink();
    final l10n = context.l10n;
    final fox = context.fox;
    final active = ref.watch(activeSpaceProvider);
    final roles = ref.watch(heldRolesProvider);
    final label = spaceLabel(l10n, active, roles: roles);
    // Citizen's own pair is neutral; a dot needs a colour that shows.
    final dot = active == AppSpace.citizen
        ? fox.primaryStrong
        : spacePair(fox, active).foreground;

    return Padding(
      padding: padding,
      child: Semantics(
        button: true,
        label: l10n.spaceSwitchTitle,
        value: label,
        excludeSemantics: true,
        child: Material(
          color: fox.surface,
          shape: StadiumBorder(side: BorderSide(color: fox.line)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => unawaited(showSpaceSheet(context)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40, maxWidth: 150),
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dot,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppTypography.display(size: 13, color: fox.ink),
                        ),
                      ),
                    ],
                    Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: fox.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
