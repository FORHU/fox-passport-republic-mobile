import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/package_invite.dart';
import 'package:flutter_template/features/spaces/domain/package_standing.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_status.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/package_status_line.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';

/// Opens a chat with a user; passed in by the routes so this feature does not
/// import messages.
typedef MessageUser = Future<void> Function(
  BuildContext context,
  String userId,
);

/// Where one of the Event Foxer's packages stands (mobile#509, canvas
/// "Waiting to publish"): each Supplier's answer, then what comes next. A
/// package is sent for review only once every required Supplier accepted
/// (api#469), so the steps are Suppliers → send → admin → live.
class PackageStatusPage extends ConsumerWidget {
  const PackageStatusPage({required this.eventId, this.onMessage, super.key});

  final String eventId;
  final MessageUser? onMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final event = ref.watch(packageStandingProvider(eventId));

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: AppBar(
        backgroundColor: fox.ground,
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Material(
              color: fox.surface,
              shape: CircleBorder(side: BorderSide(color: fox.line)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.pop(),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 26,
                    color: fox.ink,
                    semanticLabel:
                        MaterialLocalizations.of(context).backButtonTooltip,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                event.asData?.value.name.isNotEmpty ?? false
                    ? event.asData!.value.name
                    : l10n.pkgStatusTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.sectionTitle(color: fox.ink, size: 20),
              ),
            ),
            if (event.asData?.value case final e?) ...[
              const SizedBox(width: 8),
              _stageChip(l10n, fox, e),
            ],
          ],
        ),
      ),
      body: event.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.pkgStatusNotFound,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(packageStandingProvider(eventId)),
        ),
        data: (e) => _Body(event: e, onMessage: onMessage),
      ),
    );
  }
}

/// The package's state next to its name: "Open" while Suppliers are still
/// answering, otherwise the listing's own status.
Widget _stageChip(AppLocalizations l10n, FoxColors fox, SpaceListing e) {
  final stage = e.package?.stage;
  if (stage == PackageStage.building || stage == PackageStage.ready) {
    return StatusChip(
      label: l10n.pkgOpenBadge,
      colors: FoxPair(fox.goldSoft, fox.socialText),
    );
  }
  final label = listingStatusLabel(l10n, e.status);
  return label == null
      ? const SizedBox.shrink()
      : StatusChip(label: label, colors: listingStatusPair(fox, e.status));
}

class _Body extends ConsumerWidget {
  const _Body({required this.event, required this.onMessage});

  final SpaceListing event;
  final MessageUser? onMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Only an event with a package reaches here (eventStanding checks it).
    final package = event.package!;
    final lines = [
      ...package.lines.where((l) => l.required),
      ...package.lines.where((l) => !l.required),
    ];

    final fox = context.fox;
    final commission = ref.watch(commissionPctProvider).asData?.value;
    final ready = package.stage == PackageStage.ready;
    final building = package.stage == PackageStage.building;
    // Why Submit is locked, while the package is still being built.
    final blocker = package.toSwap.firstOrNull ??
        package.waiting.firstOrNull ??
        package.lines.where((l) => l.required && !l.accepted).firstOrNull;
    final lockedWhy = !building || package.lines.isEmpty || blocker == null
        ? null
        : package.toSwap.isNotEmpty
            ? l10n.pkgLockedSwap(blocker.name)
            : l10n.pkgLockedWaiting(blocker.name);

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: fox.primaryStrong,
            backgroundColor: fox.surface,
            onRefresh: () async {
              ref.invalidate(packageStandingProvider(event.id));
              try {
                await ref.read(packageStandingProvider(event.id).future);
              } on Object {
                // The page shows its own error state with a retry.
              }
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                _StageBanner(package: package),
                const SizedBox(height: 14),
                if (lines.isEmpty)
                  Text(
                    l10n.pkgNoLines,
                    style: AppTypography.body(color: fox.muted),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: fox.surface,
                      borderRadius: AppRadius.brCard,
                      border: Border.all(color: fox.line),
                    ),
                    child: Column(
                      children: [
                        for (final (i, line) in lines.indexed) ...[
                          if (i > 0) Divider(height: 1, color: fox.line),
                          _LineRow(
                            line: line,
                            onMessage: onMessage == null ||
                                    line.supplierId == null ||
                                    !line.waiting
                                ? null
                                : () => _message(context, line),
                            onSwap: line.required && line.needsAction
                                ? () => unawaited(_openBuilder(context, ref))
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                if (commission != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: fox.surface,
                      borderRadius: AppRadius.brCard,
                      border: Border.all(color: fox.line),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.pkgYourCommission,
                            style: AppTypography.body(
                              size: 13,
                              color: fox.muted,
                            ),
                          ),
                        ),
                        Text(
                          l10n.pkgCommissionOfPrices('$commission'),
                          style: AppTypography.cardTitle(color: fox.ink),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                FoxButton(
                  label: l10n.pkgOpenBuilder,
                  variant: FoxButtonVariant.secondary,
                  expand: true,
                  onPressed: () => unawaited(_openBuilder(context, ref)),
                ),
              ],
            ),
          ),
        ),
        if (ready || lockedWhy != null)
          Container(
            decoration: BoxDecoration(
              color: fox.surface,
              border: Border(top: BorderSide(color: fox.line)),
            ),
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FoxButton(
                      label: l10n.esSubmit,
                      expand: true,
                      onPressed:
                          ready ? () => unawaited(_submit(context, ref)) : null,
                    ),
                    if (lockedWhy != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        lockedWhy,
                        textAlign: TextAlign.center,
                        style: AppTypography.body(size: 13, color: fox.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _refresh(WidgetRef ref) => ref
    ..invalidate(packageStandingProvider(event.id))
    ..invalidate(myEventsProvider);

  Future<void> _openBuilder(BuildContext context, WidgetRef ref) async {
    await context.push<void>(RouteNames.spaceEventStudioEdit(event.id));
    // The page may have been closed meanwhile; ref can't be used then.
    if (!context.mounted) return;
    _refresh(ref);
  }

  Future<void> _message(BuildContext context, PackageLine line) async {
    final open = onMessage;
    final userId = line.supplierId;
    if (open == null || userId == null) return;
    final failed = context.l10n.messageStartFailed;
    try {
      await open(context, userId);
    } on Object catch (e) {
      if (!context.mounted) return;
      showTopToast(
        context,
        e is AppException && e.message.isNotEmpty ? e.message : failed,
      );
    }
  }

  /// Sends the package for review; the API's reason is shown when it
  /// refuses.
  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    try {
      await ref.read(spacesRepositoryProvider).submitEvent(event.id);
      if (!context.mounted) return;
      _refresh(ref);
      showTopToast(context, l10n.esSubmitted);
    } on Object catch (e) {
      if (!context.mounted) return;
      showTopToast(
        context,
        e is AppException && e.message.isNotEmpty
            ? e.message
            : l10n.pkgSubmitFailed,
      );
    }
  }
}

/// What the package waits for, in one tinted line under its name.
class _StageBanner extends StatelessWidget {
  const _StageBanner({required this.package});

  final PackageStanding package;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final (text, colors) = switch (package.stage) {
      PackageStage.building => (
          l10n.pkgBodyBuilding,
          FoxPair(fox.goldSoft, fox.socialText),
        ),
      PackageStage.ready => (
          l10n.pkgHeadReady,
          FoxPair(fox.successSoft, fox.successText),
        ),
      PackageStage.inReview => (
          l10n.pkgHeadInReview,
          FoxPair(fox.sunken, fox.ink),
        ),
      PackageStage.live => (
          l10n.pkgHeadLive,
          FoxPair(fox.successSoft, fox.successText),
        ),
      PackageStage.rejected => (
          l10n.pkgHeadRejected,
          FoxPair(fox.primarySoft, fox.primaryText),
        ),
      PackageStage.archived => (
          l10n.pkgHeadArchived,
          FoxPair(fox.sunken, fox.muted),
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: AppTypography.cardTitle(color: colors.foreground, size: 13),
      ),
    );
  }
}

/// One Supplier and their answer, as a row of the package's list: a tile in
/// the kind's colour, the name and what it is, and the answer.
class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, this.onMessage, this.onSwap});

  final PackageLine line;
  final VoidCallback? onMessage;

  /// Replaces a Supplier who said no.
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final kind = switch (line.kind) {
      PackageLineKind.venue => l10n.pkgKindVenue,
      PackageLineKind.gear => l10n.pkgKindGear,
      PackageLineKind.service => l10n.pkgKindService,
    };
    // The kind's tint, as the Foxer mockups draw it: Venue blue, Gear orange,
    // Services teal.
    final (tint, icon) = switch (line.kind) {
      PackageLineKind.venue => (fox.roleVenue, Icons.storefront_rounded),
      PackageLineKind.gear => (fox.roleGear, Icons.inventory_2_rounded),
      PackageLineKind.service => (fox.roleService, Icons.work_rounded),
    };
    final detail = _detail(l10n, fox, line, DateTime.now());

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: tint.foreground),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle(color: fox.ink, size: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  line.required
                      ? l10n.pkgKindRequired(kind)
                      : l10n.pkgKindOptional(kind),
                  style: AppTypography.body(size: 12, color: fox.muted),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail.$1,
                    style: AppTypography.body(size: 12, color: detail.$2),
                  ),
                ],
                if (onMessage != null)
                  TextButton(
                    onPressed: onMessage,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                    child: Text(l10n.pkgMessage(line.name)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _AnswerChip(line.status),
              if (onSwap != null)
                TextButton.icon(
                  onPressed: onSwap,
                  icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                  label: Text(l10n.pkgSwap),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    foregroundColor: fox.primaryStrong,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Days left while waiting, the reason for a decline, or that it expired.
  static (String, Color)? _detail(
    AppLocalizations l10n,
    FoxColors fox,
    PackageLine line,
    DateTime now,
  ) {
    final invite = line.invite;
    if (invite == null) return null;
    switch (invite.status) {
      case InviteStatus.pending:
        final left = invite.daysLeft(now);
        if (left == null) return null;
        return (
          left == 0 ? l10n.esExpiresToday : l10n.esExpiresIn(left),
          fox.gold,
        );
      case InviteStatus.declined:
        final text = lineDeclineText(l10n, invite);
        return text == null ? null : (text, fox.ink);
      case InviteStatus.expired:
        return (l10n.pkgExpiredNote, fox.muted);
      case InviteStatus.accepted:
      case InviteStatus.other:
        return null;
    }
  }
}

class _AnswerChip extends StatelessWidget {
  const _AnswerChip(this.status);

  final InviteStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final (label, icon, colors) = switch (status) {
      InviteStatus.accepted || InviteStatus.other => (
          l10n.esInviteAccepted,
          Icons.check_rounded,
          FoxPair(fox.successSoft, fox.successText),
        ),
      InviteStatus.pending => (
          l10n.esInviteWaiting,
          Icons.schedule_rounded,
          FoxPair(fox.goldSoft, fox.socialText),
        ),
      InviteStatus.declined => (
          l10n.esInviteDeclined,
          Icons.close_rounded,
          FoxPair(fox.primarySoft, fox.primaryText),
        ),
      InviteStatus.expired => (
          l10n.esInviteExpired,
          Icons.timer_off_outlined,
          FoxPair(fox.sunken, fox.muted),
        ),
    };
    return StatusChip(label: label, colors: colors, icon: icon);
  }
}
