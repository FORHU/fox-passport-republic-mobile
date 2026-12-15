import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/new_foxer.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/earnings_trend.dart';
import 'package:flutter_template/features/spaces/domain/package_standing.dart';
import 'package:flutter_template/features/spaces/domain/partner_models.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/controllers/payout_setup_controller.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/earnings_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/featured_photo_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/first_steps_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/listing_status.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/overview_header.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_home_widgets.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_tour.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:go_router/go_router.dart';

/// The Event space's first screen, laid out like every other Foxer space: a
/// greeting with the role, the first steps for someone new, what the person
/// does most, and what needs them (venue invitations, and events in review,
/// declined or unfinished). The events themselves are on the Events tab.
class EventOverviewPage extends ConsumerWidget {
  const EventOverviewPage({super.key});

  /// Setting up payouts takes bank and identity details, entered in Stripe's
  /// own form inside the app, as from Earnings. Back from a finished form,
  /// Earnings shows the new status (mobile#476).
  Future<void> _setUpPayouts(BuildContext context, WidgetRef ref) async {
    final message = context.l10n.payoutSetupFailed;
    final result = await ref.read(payoutSetupControllerProvider).open();
    if (!context.mounted) return;
    switch (result) {
      case PayoutSetupResult.failed:
        showTopToast(context, message);
      case PayoutSetupResult.returned:
        context.go(RouteNames.spaceEventEarnings);
      case PayoutSetupResult.left:
        break;
    }
  }

  /// One package that waits on someone, opening its status (mobile#509).
  Widget _packageRow(
    BuildContext context,
    AppLocalizations l10n,
    SpaceListing event,
    PackageStanding package,
  ) {
    final swap = package.toSwap.firstOrNull;
    // Whoever hasn't accepted yet, waiting or with an answer the app doesn't
    // know.
    final waiting = package.waiting.firstOrNull ??
        package.lines.where((l) => l.required && !l.accepted).firstOrNull;
    final (icon, color, text) = swap != null
        ? (
            Icons.swap_horiz_rounded,
            AppColors.error,
            l10n.pkgHomeSwap(event.name, swap.name),
          )
        : package.stage == PackageStage.ready
            ? (
                Icons.send_rounded,
                AppColors.success,
                l10n.pkgHomeReady(event.name),
              )
            : (
                Icons.schedule_rounded,
                AppColors.warning,
                waiting == null
                    ? l10n.pkgLineNoSuppliers
                    : l10n.pkgHomeWaiting(event.name, waiting.name),
              );
    return AttentionRow(
      icon: icon,
      color: color,
      text: text,
      onTap: () => context.push(RouteNames.packageStatus(event.id)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final events = ref.watch(myEventsProvider);
    final invites = ref.watch(partnersWaitingProvider(PartnerSide.eventFoxer));
    final partners = ref.watch(partnersProvider);
    final stripe = ref.watch(stripeStatusProvider);
    final payouts = ref.watch(payoutsProvider);
    final money = ref.watch(moneyFormatterProvider);
    final locale = Localizations.localeOf(context).toString();
    final isNew =
        ref.watch(newFoxerProvider(NewFoxerSpace.event)).asData?.value ?? false;

    // Booked events that lost a Supplier. A failure here must not hide the
    // rest of the Overview, so it reads as "none".
    final needsAsync = ref.watch(eventsNeedingAttentionProvider);
    final needs = [
      for (final e
          in needsAsync.asData?.value ?? const <EventNeedingAttention>[])
        for (final i in e.issues) (event: e, issue: i),
    ];
    const maxNeedRows = 5;

    final all = events.asData?.value ?? const [];
    int inGroup(String group) => all.where((e) => e.group == group).length;
    final inReview = inGroup('pending');
    final declined = inGroup('rejected');
    // Packages waiting on a Supplier, needing a swap, or ready to send
    // (mobile#509): the ones to swap first, then ready, then waiting.
    int urgency(PackageStanding p) => p.toSwap.isNotEmpty
        ? 0
        : p.stage == PackageStage.ready
            ? 1
            : 2;
    final waitingPackages = [
      for (final e in all)
        if (e.package case final p? when p.needsAttention)
          (event: e, package: p),
    ]..sort((a, b) => urgency(a.package).compareTo(urgency(b.package)));
    const maxPackageRows = 3;
    // Drafts not already listed as waiting.
    final drafts = inGroup('draft') - waitingPackages.length;
    final somethingToDo = needs.isNotEmpty ||
        waitingPackages.isNotEmpty ||
        invites > 0 ||
        inReview > 0 ||
        declined > 0 ||
        drafts > 0;

    // Opens the Events tab on one status group.
    void showGroup(String group) =>
        context.go('${RouteNames.spaceEventList}?group=$group');

    // What a new Event Foxer does first; each step ticks itself off from real
    // data, and the card shows once everything it reads has loaded.
    final firstSteps = [
      FirstStep(
        label: l10n.firstStepHost,
        done: partners.asData?.value.asEventFoxer.any(
              (p) => p.status == PartnerStatus.approved,
            ) ??
            false,
        onTap: () => context.push(RouteNames.spaceEventPartners),
      ),
      FirstStep(
        label: l10n.firstStepEvent,
        done: all.isNotEmpty,
        onTap: () => context.push(RouteNames.spaceEventStudio),
      ),
      FirstStep(
        label: l10n.firstStepPayout,
        done: stripe.asData?.value.onboardingComplete ?? false,
        onTap: () => unawaited(_setUpPayouts(context, ref)),
      ),
    ];
    final stepsLoaded =
        isNew && events.hasValue && partners.hasValue && stripe.hasValue;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: SpaceAppBar(title: l10n.spaceTabOverview),
      // A floating "New event", as the Venue dashboard's "Add venue". The
      // calendar is a tab in the bar below, so it has no button here.
      floatingActionButton: tourTarget(
        spaceTourId(NewFoxerSpace.event, 'dash-actions'),
        FloatingActionButton.extended(
          // Spaces keep their tabs alive side by side (mobile#581).
          heroTag: 'fab-event-overview',
          onPressed: () => context.push(RouteNames.spaceEventStudio),
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.eventsNewOnWeb),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          ref
            ..invalidate(partnersProvider)
            ..invalidate(stripeStatusProvider)
            ..invalidate(eventsNeedingAttentionProvider)
            ..invalidate(myEventsProvider);
          try {
            await ref.read(myEventsProvider.future);
          } on Object {
            // The Events tab shows its own error state with a retry.
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          // Room at the end so the floating button never covers a card.
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            const OverviewGreeting(),
            tourTarget(
              spaceTourId(NewFoxerSpace.event, 'dash-needs'),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeSectionHeader(title: l10n.overviewAttention),
                  if (partners.hasValue &&
                      events.hasValue &&
                      !needsAsync.isLoading &&
                      !somethingToDo)
                    AllClearCard(text: l10n.overviewAllClear),
                  // The most urgent first: a booked, paying event that has
                  // lost a Supplier.
                  for (final n in needs.take(maxNeedRows))
                    AttentionRow(
                      icon: Icons.swap_horiz_rounded,
                      color: AppColors.error,
                      text: switch (n.issue.reason) {
                        AttentionReason.declined when n.issue.busy =>
                          l10n.eventNeedsBusy(
                            n.issue.supplierName,
                            n.event.eventName,
                          ),
                        AttentionReason.declined => l10n.eventNeedsDeclined(
                            n.issue.supplierName,
                            n.event.eventName,
                          ),
                        AttentionReason.dateBlocked =>
                          l10n.eventNeedsDateBlocked(
                            n.issue.supplierName,
                            n.event.eventName,
                          ),
                        AttentionReason.unavailable =>
                          l10n.eventNeedsUnavailable(
                            n.issue.itemName,
                            n.event.eventName,
                          ),
                      },
                      onTap: () =>
                          context.push(RouteNames.bookedEvent(n.event.eventId)),
                    ),
                  if (needs.length > maxNeedRows)
                    AttentionRow(
                      icon: Icons.more_horiz_rounded,
                      color: AppColors.error,
                      text: l10n.eventNeedsMore(needs.length - maxNeedRows),
                      onTap: () => context.push(
                        RouteNames.bookedEvent(
                          needs[maxNeedRows].event.eventId,
                        ),
                      ),
                    ),
                  for (final w in waitingPackages.take(maxPackageRows))
                    _packageRow(context, l10n, w.event, w.package),
                  if (waitingPackages.length > maxPackageRows)
                    AttentionRow(
                      icon: Icons.more_horiz_rounded,
                      color: AppColors.warning,
                      text: l10n.pkgHomeMore(
                        waitingPackages.length - maxPackageRows,
                      ),
                      onTap: () => showGroup('draft'),
                    ),
                  if (invites > 0)
                    AttentionRow(
                      icon: Icons.mail_outline_rounded,
                      color: AppColors.warning,
                      text: l10n.eventsInvitesWaiting(invites),
                      onTap: () => context.push(RouteNames.spaceEventPartners),
                    ),
                  if (declined > 0)
                    AttentionRow(
                      icon: Icons.error_outline_rounded,
                      color: AppColors.error,
                      text: l10n.eventsDeclined(declined),
                      onTap: () => showGroup('rejected'),
                    ),
                  if (inReview > 0)
                    AttentionRow(
                      icon: Icons.hourglass_top_rounded,
                      color: AppColors.textSecondary,
                      text: l10n.eventsInReview(inReview),
                      onTap: () => showGroup('pending'),
                    ),
                  if (drafts > 0)
                    AttentionRow(
                      icon: Icons.edit_note_rounded,
                      color: AppColors.textSecondary,
                      text: l10n.eventsDrafts(drafts),
                      onTap: () => showGroup('draft'),
                    ),
                ],
              ),
            ),
            if (stepsLoaded) ...[
              const SizedBox(height: 10),
              tourTarget(
                spaceTourId(NewFoxerSpace.event, 'dash-steps'),
                FirstStepsCard(steps: firstSteps, collapseWhenStarted: true),
              ),
              const SizedBox(height: 10),
            ],
            HomeSectionHeader(title: l10n.overviewNumbers),
            payouts.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (p) => tourTarget(
                spaceTourId(NewFoxerSpace.event, 'dash-earnings'),
                EarningsCard(
                  paid: money.format(
                    p.totals.paid,
                    kBaseCurrency,
                    locale: locale,
                  ),
                  pending: money.format(
                    p.totals.pending,
                    kBaseCurrency,
                    locale: locale,
                  ),
                  change: monthChange(p.rows, DateTime.now()),
                  weeks: p.rows.length < 3
                      ? null
                      : weeklyPaid(p.rows, DateTime.now()),
                  onTap: () => context.go(RouteNames.spaceEventEarnings),
                ),
              ),
            ),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: KpiTile(
                      label: l10n.eventKpiLive,
                      onTap: () => context.go(RouteNames.spaceEventList),
                      value: events.hasValue
                          ? l10n.venueKpiLiveValue(inGroup('live'), all.length)
                          : '—',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: KpiTile(
                      label: l10n.listingStatusPending,
                      onTap: () => showGroup('pending'),
                      value: events.hasValue ? '$inReview' : '—',
                    ),
                  ),
                ],
              ),
            ),
            if (all.isNotEmpty) ...[
              HomeSectionHeader(
                title: l10n.overviewMyEvents,
                action: l10n.venueViewAll,
                onAction: () => context.go(RouteNames.spaceEventList),
              ),
              for (final event in all.take(2)) ...[
                GestureDetector(
                  onTap: () => context.push(
                    RouteNames.spaceEventStudioEdit(event.id),
                  ),
                  child: FeaturedPhotoCard(
                    dayLabel: (listingStatusLabel(l10n, event.status) ?? '')
                        .toUpperCase(),
                    title: event.name,
                    subtitle: event.city,
                    imageUrl: event.imageUrl,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
