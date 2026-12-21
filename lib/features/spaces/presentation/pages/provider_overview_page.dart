import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/new_foxer.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/first_steps_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/overview_header.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_home_widgets.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_tour.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The Provider space's home: the requests that need a reply, what is
/// confirmed and coming up, and the numbers. For someone who lists gear,
/// services or performances.
class ProviderOverviewPage extends ConsumerWidget {
  const ProviderOverviewPage({required this.kind, super.key});

  /// Gear or services: what this space is for.
  final ProviderKind kind;

  /// The space this is, for its tour targets (mobile#581).
  NewFoxerSpace get _space =>
      kind.isGear ? NewFoxerSpace.gear : NewFoxerSpace.services;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);

    final requestsSource = supplyRequestsProvider(kind.request);
    final listingsSource = kind.isGear ? myAssetsProvider : myServicesProvider;
    final requests = ref.watch(requestsSource);
    final items = ref.watch(listingsSource);
    final payouts = ref.watch(payoutsProvider);
    final stripe = ref.watch(stripeStatusProvider);
    final isNew = ref
            .watch(
              newFoxerProvider(
                kind.isGear ? NewFoxerSpace.gear : NewFoxerSpace.services,
              ),
            )
            .asData
            ?.value ??
        false;

    final all = requests.asData?.value ?? const <VenueRequest>[];
    final waiting = [
      for (final r in all)
        if (r.needsReply) r,
    ];
    final now = DateTime.now();
    final horizon = now.add(const Duration(days: 30));
    // Confirmed and still ahead, soonest first.
    final ahead = [
      for (final r in all)
        if (r.status == RequestStatus.approved &&
            r.startAt != null &&
            r.startAt!.isAfter(now.subtract(const Duration(days: 1))))
          r,
    ]..sort((a, b) => a.startAt!.compareTo(b.startAt!));
    final inMonth = ahead.where((r) => r.startAt!.isBefore(horizon)).length;

    final listings = items.asData?.value ?? const <SpaceListing>[];
    final live = listings.where((l) => l.group == 'live').length;
    final loaded = requests.hasValue && items.hasValue;

    String dash(AsyncValue<Object?> value, String Function() shown) =>
        value.hasValue ? shown() : '—';

    // Who this space is for, and what they do first.
    final addLabel =
        kind.isGear ? l10n.providerAddGear : l10n.providerAddService;
    final firstSteps = [
      FirstStep(
        label: kind.isGear ? l10n.firstStepGear : l10n.firstStepService,
        done: listings.isNotEmpty,
        onTap: () => unawaited(context.push(kind.studio)),
      ),
      FirstStep(
        label: l10n.firstStepPayout,
        done: stripe.asData?.value.onboardingComplete ?? false,
        onTap: () => context.go(kind.earnings),
      ),
    ];
    final stepsLoaded = isNew && items.hasValue && stripe.hasValue;

    Future<void> refresh() async {
      ref
        ..invalidate(requestsSource)
        ..invalidate(listingsSource)
        ..invalidate(payoutsProvider)
        ..invalidate(stripeStatusProvider);
      try {
        await ref.read(requestsSource.future);
      } on Object {
        // The page shows what it has; the tiles read "—" for the rest.
      }
    }

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: SpaceAppBar(title: l10n.spaceTabOverview),
      // A floating "Add gear" / "Add service", as the Venue dashboard's "Add
      // venue". The calendar is a tab in the bar below, so it has no button.
      floatingActionButton: tourTarget(
        spaceTourId(_space, 'dash-actions'),
        FloatingActionButton.extended(
          // Spaces keep their tabs alive side by side (mobile#581).
          heroTag: 'fab-${_space.name}-overview',
          onPressed: () => unawaited(context.push(kind.studio)),
          backgroundColor: fox.primaryStrong,
          foregroundColor: fox.onPrimary,
          icon: const Icon(Icons.add_rounded),
          label: Text(addLabel),
        ),
      ),
      body: RefreshIndicator(
        color: fox.primaryStrong,
        backgroundColor: fox.surface,
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          // Room at the end so the floating button never covers a card.
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            const OverviewGreeting(),
            tourTarget(
              spaceTourId(_space, 'dash-needs'),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (waiting.isNotEmpty) ...[
                    NeedsYouCard(
                      title: l10n.providerRequestsWaiting(waiting.length),
                      text: l10n.providerNeedsText,
                      action: l10n.providerReviewRequests,
                      count: waiting.length,
                      onAction: () => context.push(kind.requests),
                    ),
                    const SizedBox(height: 10),
                  ] else
                    HomeSectionHeader(title: l10n.overviewAttention),
                  if (loaded && waiting.isEmpty)
                    AllClearCard(text: l10n.overviewAllClear),
                ],
              ),
            ),
            if (stepsLoaded) ...[
              const SizedBox(height: 10),
              tourTarget(
                spaceTourId(_space, 'dash-steps'),
                FirstStepsCard(steps: firstSteps, collapseWhenStarted: true),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
            tourTarget(
              spaceTourId(_space, 'dash-earnings'),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: KpiTile(
                        label: l10n.providerStatLive,
                        onTap: () => context.go(kind.listings),
                        value: loaded ? '$live / ${listings.length}' : '—',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: KpiTile(
                        label: l10n.providerStatJobs,
                        onTap: () => context.go(kind.calendar),
                        value: dash(requests, () => '$inMonth'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: KpiTile(
                        label: l10n.venueKpiPaid,
                        onTap: () => context.go(kind.earnings),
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
            HomeSectionHeader(title: l10n.providerComingUp),
            if (ahead.isEmpty)
              Text(
                l10n.providerNothingComing,
                style: AppTypography.body(color: fox.muted),
              )
            else
              for (final request in ahead.take(4)) ...[
                _JobTile(request: request, locale: locale),
                const SizedBox(height: 8),
              ],
            const SizedBox(height: 4),
            AttentionRow(
              icon: Icons.inventory_2_outlined,
              color: fox.muted,
              text: l10n.providerOpenPackagesRow,
              onTap: () => context.push(kind.openPackages),
            ),
          ],
        ),
      ),
    );
  }
}

/// A confirmed job: its day, what is supplied, and for which event.
class _JobTile extends StatelessWidget {
  const _JobTile({required this.request, required this.locale});

  final VenueRequest request;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final start = request.startAt!;
    final now = DateTime.now();
    final isToday = start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    return DateTileRow(
      weekday: isToday
          ? context.l10n.overviewToday.toUpperCase()
          : DateFormat.MMM(locale).format(start).toUpperCase(),
      day: '${start.day}',
      title: request.venueName,
      subtitle: request.eventName,
      today: isToday,
    );
  }
}
