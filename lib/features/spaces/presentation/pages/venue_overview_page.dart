import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/calendar/presentation/widgets/venue_hold_chip.dart';
import 'package:flutter_template/features/spaces/data/new_foxer.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/partner_models.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/first_steps_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/overview_header.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_home_widgets.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_tour.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/calendar/calendar_entry.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The Venue space's first screen, in the order a Mayor needs it: what needs
/// them (booking requests, answered on the request screen, then partner
/// applications and venues that are in review, declined or unfinished), then
/// the numbers, then what is on today and coming up, and last the payout setup
/// when it is not done. Each part opens the place where its detail lives.
class VenueOverviewPage extends ConsumerWidget {
  const VenueOverviewPage({super.key});

  /// The next 30 days, from the start of today. A stable key, so the calendar
  /// is fetched once however often this rebuilds.
  static CalendarRange _next30Days() {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day);
    return (from: from, to: from.add(const Duration(days: 30)));
  }

  Future<void> _refresh(WidgetRef ref, CalendarRange range) async {
    ref
      ..invalidate(venueRequestsProvider)
      ..invalidate(myVenuesProvider)
      ..invalidate(payoutsProvider)
      ..invalidate(stripeStatusProvider)
      ..invalidate(partnersProvider)
      ..invalidate(venueCalendarProvider(range));
    try {
      await ref.read(venueRequestsProvider.future);
    } on Object {
      // Each part shows its own failure.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    final range = _next30Days();

    final requests = ref.watch(venueRequestsProvider);
    final venues = ref.watch(myVenuesProvider);
    final payouts = ref.watch(payoutsProvider);
    final calendar = ref.watch(venueCalendarProvider(range));
    final partners = ref.watch(partnersProvider);
    final partnersWaiting =
        ref.watch(partnersWaitingProvider(PartnerSide.mayor));
    final stripe = ref.watch(stripeStatusProvider);
    final isNew =
        ref.watch(newFoxerProvider(NewFoxerSpace.venue)).asData?.value ?? false;

    final waiting = [
      ...?requests.asData?.value.where((r) => r.needsReply),
    ];
    final myVenues = venues.asData?.value ?? const <SpaceListing>[];
    int inGroup(String group) => myVenues.where((v) => v.group == group).length;
    final inReview = inGroup('pending');
    final declined = inGroup('rejected');
    final drafts = inGroup('draft');

    final bookings = [
      ...?calendar.asData?.value.where(
        (e) => e.role == CalendarRole.venue && !e.isBlock && e.hold != null,
      ),
    ];
    // What is ahead and settled or held. Bookings still waiting for a reply are
    // already in the card above.
    final ahead = [
      for (final e in bookings)
        if (e.hold != VenueHold.awaitingReply) e,
    ];

    // "All caught up" is only true once everything has actually loaded.
    final loaded = requests.hasValue && venues.hasValue && partners.hasValue;
    final somethingToDo = waiting.isNotEmpty ||
        partnersWaiting > 0 ||
        inReview > 0 ||
        declined > 0 ||
        drafts > 0;

    String dash(AsyncValue<Object?> value, String Function() shown) =>
        value.hasValue ? shown() : '—';

    // The first steps tick themselves off from real data, and show only once
    // everything they read has loaded.
    final firstSteps = [
      FirstStep(
        label: l10n.firstStepVenue,
        done: myVenues.isNotEmpty,
        onTap: () => context.push(RouteNames.spaceVenueStudio),
      ),
      FirstStep(
        label: l10n.firstStepPayout,
        done: stripe.asData?.value.onboardingComplete ?? false,
        onTap: () => context.go(RouteNames.spaceVenueEarnings),
      ),
      FirstStep(
        label: l10n.firstStepPartner,
        done: partners.asData?.value.asMayor.any(
              (p) => p.status == PartnerStatus.approved,
            ) ??
            false,
        onTap: () => context.push(RouteNames.spaceVenuePartners),
      ),
    ];
    final stepsLoaded =
        isNew && venues.hasValue && partners.hasValue && stripe.hasValue;
    // The first steps already carry the payout step, so the shortcut only shows
    // once they are gone.
    final payoutOpen = !stepsLoaded &&
        stripe.hasValue &&
        !(stripe.asData?.value.onboardingComplete ?? true);

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: SpaceAppBar(title: l10n.spaceTabOverview),
      // The same floating "Add venue" as the Venues tab. The calendar is a
      // tab in the bar below, so it has no button here.
      floatingActionButton: tourTarget(
        spaceTourId(NewFoxerSpace.venue, 'dash-actions'),
        FloatingActionButton.extended(
          // Spaces keep their tabs alive side by side (mobile#581).
          heroTag: 'fab-venue-overview',
          onPressed: () => context.push(RouteNames.spaceVenueStudio),
          backgroundColor: fox.primaryStrong,
          foregroundColor: fox.onPrimary,
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.venueAddVenue),
        ),
      ),
      body: RefreshIndicator(
        color: fox.primaryStrong,
        backgroundColor: fox.surface,
        onRefresh: () => _refresh(ref, range),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          // Room at the end so the floating button never covers a card.
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            const OverviewGreeting(),
            const SizedBox(height: 8),
            tourTarget(
              spaceTourId(NewFoxerSpace.venue, 'dash-needs'),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (waiting.isNotEmpty) ...[
                    NeedsYouCard(
                      title: l10n.venueNeedsTitle(waiting.length),
                      text: l10n.venueNeedsText,
                      action: l10n.venueReviewRequests,
                      count: waiting.length,
                      onAction: () => context.go(RouteNames.spaceVenueRequests),
                    ),
                    const SizedBox(height: 10),
                  ] else
                    HomeSectionHeader(title: l10n.overviewAttention),
                  if (loaded && !somethingToDo)
                    AllClearCard(text: l10n.overviewAllClear),
                  if (partnersWaiting > 0)
                    AttentionRow(
                      icon: Icons.handshake_outlined,
                      color: fox.gold,
                      text: l10n.overviewPartnersWaiting(partnersWaiting),
                      onTap: () => context.push(RouteNames.spaceVenuePartners),
                    ),
                  if (declined > 0)
                    AttentionRow(
                      icon: Icons.error_outline_rounded,
                      color: fox.danger,
                      text: l10n.overviewVenuesDeclined(declined),
                      onTap: () => context.go(RouteNames.spaceVenueVenues),
                    ),
                  if (inReview > 0)
                    AttentionRow(
                      icon: Icons.hourglass_top_rounded,
                      color: fox.muted,
                      text: l10n.overviewVenuesInReview(inReview),
                      onTap: () => context.go(RouteNames.spaceVenueVenues),
                    ),
                  if (drafts > 0)
                    AttentionRow(
                      icon: Icons.edit_note_rounded,
                      color: fox.muted,
                      text: l10n.overviewVenuesDrafts(drafts),
                      onTap: () => context.go(RouteNames.spaceVenueVenues),
                    ),
                ],
              ),
            ),
            if (stepsLoaded) ...[
              const SizedBox(height: 10),
              tourTarget(
                spaceTourId(NewFoxerSpace.venue, 'dash-steps'),
                FirstStepsCard(steps: firstSteps, collapseWhenStarted: true),
              ),
            ],
            const SizedBox(height: 10),
            tourTarget(
              spaceTourId(NewFoxerSpace.venue, 'dash-earnings'),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: KpiTile(
                        label: l10n.venueKpiLive,
                        onTap: () => context.go(RouteNames.spaceVenueVenues),
                        value: dash(
                          venues,
                          () => l10n.venueKpiLiveValue(
                            inGroup('live'),
                            myVenues.length,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: KpiTile(
                        label: l10n.venueKpiUpcomingShort,
                        onTap: () => context.go(RouteNames.spaceVenueCalendar),
                        value: dash(calendar, () => '${bookings.length}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: KpiTile(
                        label: l10n.venueKpiPaid,
                        onTap: () => context.go(RouteNames.spaceVenueEarnings),
                        value: dash(
                          payouts,
                          () => money.format(
                            payouts.requireValue.totals.paid,
                            kBaseCurrency,
                            locale: locale,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            HomeSectionHeader(
              title: l10n.overviewTodayAhead,
              action: ahead.isEmpty ? null : l10n.venueSeeAll,
              onAction: () => context.go(RouteNames.spaceVenueCalendar),
            ),
            if (ahead.isEmpty)
              Text(
                l10n.venueNothingUpcoming,
                style: AppTypography.body(color: fox.muted),
              )
            else
              for (final entry in ahead.take(4)) ...[
                _UpcomingTile(entry: entry, locale: locale),
                const SizedBox(height: 8),
              ],
            if (payoutOpen) ...[
              const SizedBox(height: 8),
              _PayoutSetupRow(
                onTap: () => context.go(RouteNames.spaceVenueEarnings),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A booking: its day (or "Today"), what it is, where and when it starts.
class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({required this.entry, required this.locale});

  final CalendarEntry entry;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final hold = entry.hold;
    final now = DateTime.now();
    final isToday = entry.start.year == now.year &&
        entry.start.month == now.month &&
        entry.start.day == now.day;
    final when = DateFormat.jm(locale).format(entry.start);
    final where = entry.venueName;
    return DateTileRow(
      weekday: isToday
          ? context.l10n.overviewToday.toUpperCase()
          : DateFormat.MMM(locale).format(entry.start).toUpperCase(),
      day: '${entry.start.day}',
      title: entry.title,
      subtitle: where == null || where.isEmpty ? when : '$where · $when',
      status: hold == null ? null : VenueHoldChip(hold: hold),
      today: isToday,
    );
  }
}

/// A quiet reminder that earnings cannot be paid out until the bank is linked.
class _PayoutSetupRow extends StatelessWidget {
  const _PayoutSetupRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: spaceCardDecoration(context, border: fox.lineStrong),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.earningsSetupFinish,
                      style: AppTypography.button(color: fox.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.venuePayoutSetupText,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.accountSetupContinue,
                style: AppTypography.button(color: fox.primaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
