import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/core/utils/web_app_launcher.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/roles/domain/role_application.dart';
import 'package:flutter_template/features/roles/presentation/controllers/role_withdraw_controller.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/roles/role_catalog.dart';
import 'package:flutter_template/shared/roles/role_request.dart';
import 'package:flutter_template/shared/roles/withdraw_role_dialog.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Become a Foxer: the roles a citizen can apply for, where each application
/// stands, and a way into the application form: on the phone for the
/// provider roles, on the web for the rest.
class RolesPage extends ConsumerWidget {
  const RolesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final requests = ref.watch(myRoleRequestsProvider);
    final held = ref.watch(authControllerProvider).user?.roleType ?? const [];
    // Kept alive while the page is open, so a withdrawal in flight finishes.
    ref.watch(roleWithdrawProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.textPrimary,
        title: Text(l10n.rolesTitle, style: AppTypography.display(size: 18)),
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          ref.invalidate(myRoleRequestsProvider);
          try {
            await ref.read(myRoleRequestsProvider.future);
          } on Object {
            // The page shows its own error state with a retry.
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(l10n.rolesIntro, style: AppTypography.body()),
            const SizedBox(height: 16),
            for (final role in roleCatalog) ...[
              _RoleCard(
                role: role,
                status: _statusOf(role, held, requests.value ?? const []),
                onTap: () => _tap(
                  context,
                  ref,
                  role,
                  held,
                  requests.value ?? const [],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  static List<String> _coveredRoles(RoleCatalogEntry role) => [
        role.roleType,
        for (final sub in role.subsections)
          if (sub.roleType != role.roleType) sub.roleType,
      ];

  static _RoleStatus _statusOf(
    RoleCatalogEntry role,
    List<String> held,
    List<RoleRequestSummary> requests,
  ) {
    final covered = _coveredRoles(role);
    if (held.contains(role.roleType)) return _RoleStatus.active;
    final mine = requests.where((r) => covered.contains(r.roleType));
    if (mine.any((r) => r.roleType == role.roleType && r.isApproved)) {
      return _RoleStatus.active;
    }
    if (mine.any((r) => r.needsRevision)) return _RoleStatus.revision;
    if (mine.any((r) => r.isPending)) return _RoleStatus.review;
    // The newest application decides: one turned down and not followed by
    // another (api returns newest first) shows why (mobile#799).
    if (mine.firstOrNull?.isRejected ?? false) return _RoleStatus.rejected;
    return _RoleStatus.none;
  }

  /// An application an admin sent back opens its fix screen; any other role
  /// opens its details.
  void _tap(
    BuildContext context,
    WidgetRef ref,
    RoleCatalogEntry role,
    List<String> held,
    List<RoleRequestSummary> requests,
  ) {
    final covered = _coveredRoles(role);
    final sentBack = requests
        .where((r) => covered.contains(r.roleType) && r.needsRevision)
        .firstOrNull;
    if (sentBack != null && !held.contains(sentBack.roleType)) {
      unawaited(context.push(RouteNames.roleResubmit(sentBack.id)));
    } else {
      final status = _statusOf(role, held, requests);
      unawaited(
        _open(
          context,
          ref,
          role,
          status,
          status == _RoleStatus.review
              ? [
                  for (final r in requests)
                    if (covered.contains(r.roleType) && r.isPending) r,
                ]
              : const [],
          status == _RoleStatus.rejected
              ? requests.where((r) => covered.contains(r.roleType)).firstOrNull
              : null,
        ),
      );
    }
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    RoleCatalogEntry role,
    _RoleStatus status,
    List<RoleRequestSummary> underReview, [
    RoleRequestSummary? rejected,
  ]) async {
    final choice = await showModalBottomSheet<_SheetChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RoleSheet(
        role: role,
        status: status,
        underReview: underReview,
        rejected: rejected,
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice case _Withdraw(:final request)) {
      await _withdraw(context, ref, role, request);
      return;
    }
    // The roles with a form on the phone open it; the rest apply on the web.
    if (appliesInApp.contains(role.roleType)) {
      unawaited(context.push(RouteNames.roleApply(role.roleType)));
      return;
    }
    final opened = await openWebApp(role.href);
    if (!opened && context.mounted) {
      showTopToast(context, context.l10n.onboardingWebNotConfigured);
    }
  }

  /// Takes back an application still under review (api#367), once the
  /// applicant confirms.
  Future<void> _withdraw(
    BuildContext context,
    WidgetRef ref,
    RoleCatalogEntry role,
    RoleRequestSummary request,
  ) async {
    final l10n = context.l10n;
    final title = requestTitle(role, request);
    if (!await confirmWithdrawRole(context, title) || !context.mounted) return;
    final error =
        await ref.read(roleWithdrawProvider.notifier).withdraw(request.id);
    if (!context.mounted) return;
    showTopToast(
      context,
      error == null
          ? l10n.rolesWithdrawn
          : error.isEmpty
              ? l10n.rolesWithdrawFailed
              : error,
    );
  }
}

/// The name of the role an application on [role]'s card is for: the card's
/// own title, or a subsection's (Event Coordinator on the Provider card).
String requestTitle(RoleCatalogEntry role, RoleRequestSummary request) {
  if (request.roleType == role.roleType) return role.title;
  for (final sub in role.subsections) {
    if (sub.roleType == request.roleType) return sub.title;
  }
  return role.title;
}

enum _RoleStatus { none, review, revision, active, rejected }

/// How the role sheet was closed: apply, or withdraw one application.
sealed class _SheetChoice {
  const _SheetChoice();
}

class _Apply extends _SheetChoice {
  const _Apply();
}

class _Withdraw extends _SheetChoice {
  const _Withdraw(this.request);

  final RoleRequestSummary request;
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.status,
    required this.onTap,
  });

  final RoleCatalogEntry role;
  final _RoleStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final badge = switch (status) {
      _RoleStatus.active => (l10n.onboardingStatusActive, AppColors.success),
      _RoleStatus.review => (l10n.onboardingStatusReview, AppColors.warning),
      _RoleStatus.revision => (l10n.onboardingStatusRevision, AppColors.error),
      _RoleStatus.rejected => (l10n.rolesStatusNotApproved, context.fox.danger),
      _RoleStatus.none => null,
    };
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: role.color.withValues(alpha: 0.15),
                borderRadius: AppRadius.brSm,
              ),
              child: Icon(role.icon, color: role.color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          role.title,
                          style: AppTypography.display(size: 15),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          badge.$1,
                          style: AppTypography.label(color: badge.$2),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(role.desc, style: AppTypography.body(size: 13)),
                ],
              ),
            ),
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

class _RoleSheet extends StatelessWidget {
  const _RoleSheet({
    required this.role,
    required this.status,
    this.underReview = const [],
    this.rejected,
  });

  final RoleCatalogEntry role;
  final _RoleStatus status;

  /// The application an admin turned down, when that is the latest one.
  final RoleRequestSummary? rejected;

  /// The applications under review on this card, each one withdrawable.
  final List<RoleRequestSummary> underReview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          children: [
            Text(role.title, style: AppTypography.display(size: 20)),
            const SizedBox(height: 4),
            Text(role.desc, style: AppTypography.body()),
            if (status == _RoleStatus.rejected) ...[
              const SizedBox(height: 12),
              Container(
                key: const Key('roles-rejected-note'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.fox.danger.withValues(alpha: 0.08),
                  borderRadius: AppRadius.brSm,
                  border: Border.all(
                    color: context.fox.danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  rejected?.rejectionReason == null
                      ? l10n.rolesRejected
                      : l10n.rolesRejectedWhy(rejected!.rejectionReason!),
                  style: AppTypography.body(
                    size: 13,
                    color: context.fox.ink,
                  ),
                ),
              ),
            ],
            if (role.subsections.isNotEmpty) ...[
              const SizedBox(height: 14),
              const _Heading('Provider Subsections'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final sub in role.subsections)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: AppRadius.brSm,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        sub.title,
                        style: AppTypography.label(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            _Heading(l10n.onboardingWhatYoullDo),
            for (final item in role.responsibilities)
              _Bullet(item, Icons.check_circle_rounded, role.color),
            const SizedBox(height: 12),
            _Heading(l10n.onboardingWhatYoullNeed),
            for (final item in role.requirements)
              _Bullet(item, Icons.description_outlined, AppColors.textMuted),
            const SizedBox(height: 12),
            Text(
              switch (status) {
                _RoleStatus.active => l10n.rolesAlreadyActive,
                _RoleStatus.review => l10n.rolesApplicationInReview,
                _ => l10n.onboardingReviewNote,
              },
              style: AppTypography.body(
                size: 12,
                color: switch (status) {
                  _RoleStatus.active => AppColors.success,
                  _RoleStatus.review => AppColors.warning,
                  _ => AppColors.textMuted,
                },
              ),
            ),
            const SizedBox(height: 16),
            for (final request in underReview) ...[
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(_Withdraw(request)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: AppColors.error,
                    side: BorderSide(
                      color: AppColors.error.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.brSm,
                    ),
                  ),
                  child: Text(
                    underReview.length > 1
                        ? l10n.rolesWithdrawNamed(requestTitle(role, request))
                        : l10n.rolesWithdraw,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            // A role you already hold, or have applied for, has nothing to
            // apply for: the sheet only shows its details.
            if (status == _RoleStatus.active || status == _RoleStatus.review)
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    side: const BorderSide(color: AppColors.borderStrong),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.brSm,
                    ),
                  ),
                  child: Text(l10n.rolesClose),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          side: const BorderSide(color: AppColors.borderStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.brSm,
                          ),
                        ),
                        child: Text(l10n.onboardingNotNow),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.of(context).pop(const _Apply()),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.onAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.brSm,
                          ),
                        ),
                        // Only roles with no form on the phone go to the web.
                        child: Text(
                          appliesInApp.contains(role.roleType)
                              ? l10n.rolesApply
                              : l10n.rolesContinueOnWeb,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text.toUpperCase(), style: AppTypography.label()),
      );
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text, this.icon, this.color);

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: AppTypography.body(size: 13))),
          ],
        ),
      );
}
