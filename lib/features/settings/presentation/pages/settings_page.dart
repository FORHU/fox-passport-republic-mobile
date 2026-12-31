import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/widgets/sign_out.dart';
import 'package:flutter_template/features/settings/presentation/widgets/delete_account_sheet.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/currency/currency_sheet.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_template/shared/location/area_sheet.dart';
import 'package:flutter_template/shared/tour/citizen_tour.dart';
import 'package:flutter_template/shared/widgets/avatar_image.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Settings: the account (profile, roles, who you blocked), where "near you"
/// is measured from and the currency, security, and sign out.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final area = ref.watch(areaProvider);
    final filter = ref.watch(areaFilterProvider);
    final user = ref.watch(authControllerProvider).user;
    final currency = ref.watch(displayCurrencyProvider);
    final automatic = ref.watch(currencyChoiceProvider) == null;

    final locationValue = switch (area.source) {
      AreaSource.device when filter.hasPoint => filter.label == null
          ? l10n.settingsLocationDevice
          : '${l10n.settingsLocationDevice} · ${filter.label}',
      _ => filter.city ?? l10n.settingsLocationNone,
    };
    final name = user?.name ?? '';
    final spaces = ref.watch(availableSpacesProvider);
    final activeSpace = ref.watch(activeSpaceProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.textPrimary,
        title: Text(l10n.settingsTitle, style: AppTypography.display(size: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Section(label: l10n.settingsAccount),
          _Row(
            leading: AvatarImage(
              url: user?.imageUrl,
              radius: 18,
              fallback: Text(
                name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                style: AppTypography.display(size: 15, color: AppColors.accent),
              ),
            ),
            title: name.isNotEmpty ? name : l10n.profile,
            value: user?.email,
            onTap: () => context.push(RouteNames.profile),
          ),
          const SizedBox(height: 8),
          _Row(
            icon: Icons.edit_outlined,
            title: l10n.settingsEditProfile,
            onTap: () => context.push(RouteNames.profileEdit),
          ),
          const SizedBox(height: 8),
          _Row(
            icon: Icons.verified_user_outlined,
            title: l10n.profileVerify,
            onTap: () => context.push(RouteNames.identity),
          ),
          const SizedBox(height: 24),
          _Section(label: l10n.settingsSocial),
          _Row(
            icon: Icons.people_outline_rounded,
            title: l10n.profilePeople,
            onTap: () => context.push(RouteNames.people),
          ),
          const SizedBox(height: 8),
          // Everything saved, newest first, with the posts to like, comment
          // on and share.
          _Row(
            icon: Icons.bookmark_border_rounded,
            title: l10n.republicSavedTitle,
            onTap: () => context.push(RouteNames.republicSaved),
          ),
          const SizedBox(height: 8),
          _Row(
            icon: Icons.block_rounded,
            title: l10n.settingsBlockedUsers,
            value: l10n.settingsBlockedUsersHint,
            onTap: () => context.push(RouteNames.blockedUsers),
          ),
          const SizedBox(height: 24),
          _Section(label: l10n.settingsSpacesRoles),
          // Only for someone who holds a role to switch to.
          if (spaces.length > 1) ...[
            _Row(
              icon: Icons.swap_horiz_rounded,
              title: l10n.spaceSwitchTitle,
              value: l10n.spaceNowIn(spaceLabel(l10n, activeSpace)),
              onTap: () => showSpaceSheet(context),
            ),
            const SizedBox(height: 8),
          ],
          _Row(
            icon: Icons.workspace_premium_outlined,
            title: l10n.rolesTitle,
            value: l10n.rolesSettingsHint,
            onTap: () => context.push(RouteNames.roles),
          ),
          const SizedBox(height: 24),
          _Section(label: l10n.settingsHelp),
          _Row(
            icon: Icons.bolt_rounded,
            title: l10n.settingsHowItWorks,
            onTap: () => context.push(RouteNames.howItWorks),
          ),
          const SizedBox(height: 8),
          _Row(
            icon: Icons.explore_outlined,
            title: l10n.settingsTakeTour,
            onTap: () => restartCitizenTour(ref, context, RouteNames.home),
          ),
          // Read again any time, not only when signing up or paying.
          const SizedBox(height: 8),
          _Row(
            key: const Key('settings-terms'),
            icon: Icons.description_outlined,
            title: l10n.registerTermsLink,
            onTap: () => unawaited(_openLegal(context, '/terms')),
          ),
          const SizedBox(height: 8),
          _Row(
            key: const Key('settings-privacy'),
            icon: Icons.privacy_tip_outlined,
            title: l10n.registerPrivacyLink,
            onTap: () => unawaited(_openLegal(context, '/privacy')),
          ),
          const SizedBox(height: 24),
          _Section(label: l10n.settingsPreferences),
          _Row(
            icon: Icons.location_on_outlined,
            title: l10n.settingsLocationTitle,
            value: locationValue,
            onTap: () => showAreaSheet(context),
          ),
          const SizedBox(height: 8),
          _Row(
            icon: Icons.payments_outlined,
            title: l10n.settingsCurrency,
            value: automatic
                ? '$currency · ${l10n.currencyBasedOnLocation}'
                : currency,
            onTap: () => showCurrencySheet(context),
          ),
          const SizedBox(height: 24),
          _Section(label: l10n.settingsSecurity),
          _Row(
            icon: Icons.lock_outline_rounded,
            title: l10n.settingsChangePassword,
            value: l10n.settingsChangePasswordHint,
            onTap: () => context.push(RouteNames.changePassword),
          ),
          const SizedBox(height: 8),
          _Row(
            icon: Icons.delete_outline_rounded,
            title: l10n.settingsDeleteAccount,
            value: l10n.settingsDeleteAccountHint,
            danger: true,
            onTap: () => showDeleteAccountSheet(context),
          ),
          const SizedBox(height: 24),
          _Row(
            icon: Icons.logout_rounded,
            title: l10n.settingsSignOut,
            danger: true,
            onTap: () => confirmSignOut(context, ref),
          ),
        ],
      ),
    );
  }
}

/// Opens a legal page of the web app, as sign-up and checkout do.
Future<void> _openLegal(BuildContext context, String path) async {
  final opened = await openWebApp(path);
  if (!opened && context.mounted) {
    showTopToast(context, context.l10n.registerLegalUnavailable);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 8),
        child: Text(label.toUpperCase(), style: AppTypography.label()),
      );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.onTap,
    this.icon,
    this.leading,
    this.value,
    this.danger = false,
    super.key,
  });

  /// An icon, or [leading] to put something else (a photo) in its place.
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? value;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            leading ??
                Icon(
                  icon,
                  size: 22,
                  color: danger ? color : AppColors.textMuted,
                ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.display(size: 15, color: color),
                  ),
                  if (value != null)
                    Text(
                      value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 12),
                    ),
                ],
              ),
            ),
            if (!danger || value != null)
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}
