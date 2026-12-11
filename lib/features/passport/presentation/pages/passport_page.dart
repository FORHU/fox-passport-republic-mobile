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

/// The ☰ menu: your private tools. M8b restyles it as `FlowPassportMenu`.
Future<void> showPassportMenu(BuildContext context) {
  final l10n = context.l10n;
  final router = GoRouter.of(context);
  final items = <(IconData, String, VoidCallback)>[
    (
      Icons.account_balance_wallet_outlined,
      l10n.passportMenuWallet,
      () => router.push(RouteNames.wallet),
    ),
    (
      Icons.emoji_events_outlined,
      l10n.passportMenuRewards,
      () => router.push(RouteNames.rewards),
    ),
    (
      Icons.qr_code_2_rounded,
      l10n.passportMenuQr,
      () => router.push(RouteNames.myQr),
    ),
    // Match requests also show in Bookings.
    (
      Icons.handshake_outlined,
      l10n.passportMenuMatches,
      () => router.go('${RouteNames.tickets}?segment=requests'),
    ),
    (
      Icons.workspace_premium_outlined,
      l10n.passportMenuBecomeFoxer,
      () => router.push(RouteNames.roles),
    ),
    (
      Icons.settings_outlined,
      l10n.passportMenuSettings,
      () => router.push(RouteNames.settings),
    ),
  ];
  return showFoxSheet<void>(
    context: context,
    builder: (sheet) {
      final fox = sheet.fox;
      // Its own Material, so the rows' ink shows over the sheet's colour.
      return Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (icon, label, open) in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon, color: fox.ink),
                  title: Text(
                    label,
                    style: AppTypography.body(
                      color: fox.ink,
                      weight: FontWeight.w600,
                    ),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: fox.muted),
                  onTap: () {
                    Navigator.of(sheet).pop();
                    open();
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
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
