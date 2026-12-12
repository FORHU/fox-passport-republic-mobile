import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/passport/data/passport_repository.dart';
import 'package:flutter_template/features/passport/domain/entities/passport_summary.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/match_request_card.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/matches/match_request_item.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/coins_chip.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/passport_link_rows.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Passport (HANDOFF Phase 8, `FlowPassport`): your profile, as others see
/// it, under a top bar with the space switcher pill, your @handle and the ☰
/// menu that holds what only you use (Wallet, Rewards, Match requests,
/// Become a Foxer, Settings). The profile itself is passed in by the route,
/// so this feature does not reach into Profile. It is given your
/// [PassportSummary] once that has loaded.
class PassportPage extends ConsumerWidget {
  const PassportPage({required this.bodyBuilder, super.key});

  final Widget Function(BuildContext context, PassportSummary? summary)
      bodyBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final summary = ref.watch(passportProvider).value;
    final username = ref.watch(authControllerProvider).user?.username ?? '';

    return Scaffold(
      backgroundColor: fox.ground,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Only for someone who holds a role to switch to.
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: SpaceSwitchButton(),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 96),
                      child: Text(
                        username.isEmpty ? l10n.passportTitle : '@$username',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(color: fox.ink),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FoxIconButton(
                        icon: Icons.menu_rounded,
                        tooltip: l10n.passportMenu,
                        onPressed: () => showPassportMenu(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: bodyBuilder(context, summary)),
          ],
        ),
      ),
    );
  }
}

/// The ☰ menu (`FlowPassportMenu`): who you are, then your private tools in
/// three groups: YOURS ONLY, GROW and ACCOUNT.
Future<void> showPassportMenu(BuildContext context) {
  final router = GoRouter.of(context);
  return showFoxSheet<void>(
    context: context,
    builder: (sheet) {
      final l10n = sheet.l10n;
      void go(VoidCallback open) {
        Navigator.of(sheet).pop();
        open();
      }

      // Its own Material, so the rows' ink shows over the sheet's colour.
      return Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MenuIdentity(onQr: () => go(() => router.push(RouteNames.myQr))),
              const SizedBox(height: 16),
              EyebrowLabel(l10n.passportMenuYours),
              _MenuRow(
                icon: Icons.account_balance_wallet_outlined,
                tone: _Tone.gold,
                title: l10n.passportMenuWallet,
                subtitle: l10n.passportMenuWalletSub,
                // The balance, once it is known. The row opens the Wallet and
                // closes the sheet, so the chip's own tap is passed through.
                trailing: const IgnorePointer(child: CoinsChip()),
                onTap: () => go(() => router.push(RouteNames.wallet)),
              ),
              _MenuRow(
                icon: Icons.emoji_events_outlined,
                tone: _Tone.primary,
                title: l10n.passportMenuRewards,
                subtitle: l10n.passportMenuRewardsSub,
                onTap: () => go(() => router.push(RouteNames.rewards)),
              ),
              _MenuRow(
                icon: Icons.place_outlined,
                tone: _Tone.plain,
                title: l10n.myPlacesTitle,
                subtitle: l10n.passportMenuPlacesSub,
                onTap: () => go(() => router.push(RouteNames.myPlaces)),
              ),
              // Match requests also show in Bookings.
              _MenuRow(
                icon: Icons.handshake_outlined,
                tone: _Tone.plain,
                title: l10n.passportMenuMatches,
                subtitle: l10n.passportMenuMatchesSub,
                onTap: () => go(
                  () => router.go('${RouteNames.tickets}?segment=requests'),
                ),
              ),
              const SizedBox(height: 12),
              EyebrowLabel(l10n.passportMenuGrow),
              _MenuRow(
                icon: Icons.workspace_premium_outlined,
                tone: _Tone.ink,
                title: l10n.passportMenuBecomeFoxer,
                subtitle: l10n.passportMenuBecomeFoxerSub,
                onTap: () => go(() => router.push(RouteNames.roles)),
              ),
              const SizedBox(height: 12),
              EyebrowLabel(l10n.passportMenuAccount),
              _MenuRow(
                icon: Icons.settings_outlined,
                tone: _Tone.plain,
                title: l10n.passportMenuSettings,
                onTap: () => go(() => router.push(RouteNames.settings)),
              ),
              _MenuRow(
                icon: Icons.help_outline_rounded,
                tone: _Tone.plain,
                title: l10n.settingsHelp,
                onTap: () => go(() => router.push(RouteNames.howItWorks)),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Avatar 44, your name, "@handle · Citizen" and a button for your QR code.
class _MenuIdentity extends ConsumerWidget {
  const _MenuIdentity({required this.onQr});

  final VoidCallback onQr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fox = context.fox;
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    final name = user?.name ?? '';
    final handle = user?.username ?? '';
    return Row(
      children: [
        FoxAvatar(name: name, imageUrl: user?.imageUrl),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 16,
                  color: fox.ink,
                  weight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.passportMenuHandle(handle),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(size: 13, color: fox.muted),
              ),
            ],
          ),
        ),
        FoxIconButton(
          icon: Icons.qr_code_2_rounded,
          tooltip: l10n.passportMenuQr,
          onPressed: onQr,
        ),
      ],
    );
  }
}

enum _Tone { plain, primary, gold, ink }

/// One tool: a 36 icon circle, a title, an optional line under it, and a
/// chevron (or [trailing]).
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.tone,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final _Tone tone;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final (bg, fg) = switch (tone) {
      _Tone.plain => (fox.sunken, fox.ink),
      _Tone.primary => (fox.primarySoft, fox.primaryText),
      _Tone.gold => (fox.goldSoft, fox.socialText),
      _Tone.ink => (fox.ink, fox.onMedia),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.body(
                      color: fox.ink,
                      weight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ?? Icon(Icons.chevron_right_rounded, color: fox.muted),
          ],
        ),
      ),
    );
  }
}

/// The people you have asked to match with, and where each stands. A tab on
/// your own profile.
class PassportMatchesTab extends ConsumerWidget {
  const PassportMatchesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final requests = ref.watch(myMatchRequestsProvider);

    return requests.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      ),
      error: (_, __) => AppStateView(
        kind: AppStateKind.error,
        title: l10n.apiLoadFailed,
        actionLabel: l10n.retry,
        onAction: () => ref.invalidate(myMatchRequestsProvider),
      ),
      data: (list) {
        final shown = list.where((r) => !r.needsPayment).toList();
        if (shown.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                l10n.ticketsEmptyRequests,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: AppColors.textMuted),
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final MatchRequestItem r in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: MatchRequestCard(item: r),
              ),
          ],
        );
      },
    );
  }
}

/// How to apply for a Foxer role. A tab on your own profile.
class PassportEarnTab extends StatelessWidget {
  const PassportEarnTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.passportEarnIntro, style: AppTypography.body()),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => context.push(RouteNames.roles),
            child: Text(l10n.passportEarnApply),
          ),
        ),
      ],
    );
  }
}

/// Saved, a locked tab on your own Passport: only you see it. Saved posts
/// and your places; M8b adds collections.
class PassportSavedTab extends StatelessWidget {
  const PassportSavedTab({super.key});

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lock_outline_rounded, size: 16, color: fox.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                context.l10n.passportSavedPrivate,
                style: AppTypography.body(size: 13, color: fox.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const SavedRow(),
        const MyPlacesRow(),
      ],
    );
  }
}
