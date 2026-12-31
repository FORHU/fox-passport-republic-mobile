import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/controllers/payout_setup_controller.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/payout_wait_text.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_top_actions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// What the person has been paid, what is still owed, the latest payouts, and
/// whether their payout account is set up. Setting it up takes bank and
/// identity details, entered in Stripe's own form, opened inside the app.
class EarningsPage extends ConsumerWidget {
  const EarningsPage({super.key});

  Future<void> _setUp(BuildContext context, WidgetRef ref) async {
    final message = context.l10n.payoutSetupFailed;
    final result = await ref.read(payoutSetupControllerProvider).open();
    if (result == PayoutSetupResult.failed && context.mounted) {
      showTopToast(context, message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fox = context.fox;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    final payouts = ref.watch(payoutsProvider);
    final stripe = ref.watch(stripeStatusProvider);
    // The commission rate belongs to the Event Owner's space only.
    final isEvent = ref.watch(activeSpaceProvider) == AppSpace.event;
    final rate =
        isEvent ? ref.watch(commissionPctProvider).asData?.value : null;

    String format(num amount, [String currency = kBaseCurrency]) =>
        money.format(amount, currency, locale: locale);

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: const SpaceHeaderBar(),
      body: payouts.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(payoutsProvider),
        ),
        data: (summary) => RefreshIndicator(
          color: fox.primaryStrong,
          backgroundColor: fox.surface,
          onRefresh: () async {
            ref
              ..invalidate(stripeStatusProvider)
              ..invalidate(payoutsProvider);
            try {
              await ref.read(payoutsProvider.future);
            } on Object {
              // The page shows its own error state with a retry.
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
            children: [
              Text(
                l10n.spaceTabEarnings,
                style: AppTypography.screenTitle(color: fox.ink),
              ),
              if (isEvent) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.earningsSubtitleEvent,
                  style: AppTypography.body(size: 13, color: fox.muted),
                ),
              ],
              const SizedBox(height: 14),
              InkCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.earningsPaidOut.toUpperCase(),
                      style: AppTypography.eyebrow(color: fox.inkCardMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      format(summary.totals.paid),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bigNumber(
                        color: fox.onMedia,
                        size: 36,
                      ),
                    ),
                    if (summary.totals.pending > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.earningsPendingPayouts(
                          format(summary.totals.pending),
                        ),
                        style: AppTypography.body(
                          size: 13,
                          color: fox.inkCardMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (rate != null) ...[
                    Expanded(
                      child: _Total(
                        label: l10n.earningsYourRate,
                        value: '$rate%',
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _Total(
                      label: l10n.earningsPending,
                      value: format(summary.totals.pending),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Total(
                      label: l10n.earningsPayouts,
                      value: '${summary.rows.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _SetupCard(
                status: stripe.asData?.value,
                onSetUp: () => _setUp(context, ref),
              ),
              const SizedBox(height: 14),
              _UpcomingPayouts(locale: locale, format: format),
              const SizedBox(height: 14),
              Text(
                l10n.earningsRecent.toUpperCase(),
                style: AppTypography.eyebrow(color: fox.muted),
              ),
              const SizedBox(height: 8),
              if (summary.rows.isEmpty)
                Text(
                  l10n.earningsNone,
                  style: AppTypography.body(color: fox.muted),
                )
              else
                for (final row in summary.rows) ...[
                  _PayoutTile(row: row, locale: locale, format: format),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingPayouts extends ConsumerWidget {
  const _UpcomingPayouts({required this.locale, required this.format});

  final String locale;
  final String Function(num, [String]) format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fox = context.fox;
    final l10n = context.l10n;
    final payouts = ref.watch(upcomingPayoutsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.payoutUpcomingTitle.toUpperCase(),
          style: AppTypography.eyebrow(color: fox.muted),
        ),
        const SizedBox(height: 8),
        payouts.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, __) => Row(
            children: [
              Expanded(
                child: Text(
                  l10n.payoutUpcomingLoadFailed,
                  style: AppTypography.body(color: fox.muted),
                ),
              ),
              IconButton(
                tooltip: l10n.retry,
                onPressed: () => ref.invalidate(upcomingPayoutsProvider),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          data: (rows) => rows.isEmpty
              ? Text(
                  l10n.payoutUpcomingEmpty,
                  style: AppTypography.body(color: fox.muted),
                )
              : Column(
                  children: [
                    for (final row in rows) ...[
                      _UpcomingPayoutTile(
                        row: row,
                        locale: locale,
                        format: format,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _UpcomingPayoutTile extends StatelessWidget {
  const _UpcomingPayoutTile({
    required this.row,
    required this.locale,
    required this.format,
  });

  final UpcomingPayout row;
  final String locale;
  final String Function(num, [String]) format;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.name.isEmpty
                          ? row.kind == 'asset'
                              ? l10n.payoutUpcomingGear
                              : l10n.payoutUpcomingService
                          : row.name,
                      style: AppTypography.cardTitle(color: fox.ink, size: 15),
                    ),
                    Text(
                      row.kind == 'asset'
                          ? l10n.payoutUpcomingGear
                          : l10n.payoutUpcomingService,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                  ],
                ),
              ),
              Text(
                format(row.amount, row.currency),
                style: AppTypography.cardTitle(color: fox.ink, size: 15),
              ),
            ],
          ),
          PayoutWaitText(
            eligibleAt: row.eligibleAt,
            delayReason: row.delayReason,
            locale: locale,
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: fox.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bigNumber(color: fox.ink, size: 22),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.body(size: 12, color: fox.muted)),
        ],
      ),
    );
  }
}

/// Where payout setup stands, and the way to finish it.
class _SetupCard extends StatelessWidget {
  const _SetupCard({required this.status, required this.onSetUp});

  /// Null while it loads or if it could not be read.
  final StripeStatus? status;
  final VoidCallback onSetUp;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final ready = status?.payoutsEnabled ?? false;
    final started = status?.hasAccount ?? false;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(
          color: ready ? fox.success : fox.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ready
                    ? Icons.check_circle_rounded
                    : Icons.account_balance_outlined,
                color: ready ? fox.success : fox.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ready ? l10n.earningsSetupReady : l10n.earningsSetup,
                  style: AppTypography.display(size: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            ready ? l10n.earningsSetupReadyHint : l10n.earningsSetupHint,
            style: AppTypography.body(size: 12),
          ),
          if (!ready) ...[
            const SizedBox(height: 12),
            SecondaryButton(
              label:
                  started ? l10n.earningsSetupFinish : l10n.earningsSetupStart,
              icon: Icons.open_in_new_rounded,
              onPressed: onSetUp,
            ),
          ],
        ],
      ),
    );
  }
}

class _PayoutTile extends StatelessWidget {
  const _PayoutTile({
    required this.row,
    required this.locale,
    required this.format,
  });

  final PayoutRow row;
  final String locale;
  final String Function(num) format;

  static String _status(AppLocalizations l10n, String status) =>
      switch (status) {
        'paid' => l10n.payoutPaid,
        'failed' => l10n.payoutFailed,
        _ => l10n.payoutPending,
      };

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    final colors = switch (row.status) {
      'paid' => FoxPair(fox.successSoft, fox.successText),
      'failed' => FoxPair(fox.primarySoft, fox.primaryText),
      _ => FoxPair(fox.goldSoft, fox.socialText),
    };
    final when = row.paidAt ?? row.createdAt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: fox.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.source == 'event_venue_transaction'
                      ? l10n.payoutSourceVenue
                      : l10n.payoutSourceOther,
                  style: AppTypography.cardTitle(color: fox.ink, size: 15),
                ),
                if (when != null)
                  Text(
                    DateFormat.MMMd(locale).format(when),
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
                if (row.status != 'paid')
                  PayoutWaitText(
                    eligibleAt: row.eligibleAt,
                    delayReason: row.delayReason,
                    onHold: row.onHold,
                    locale: locale,
                  ),
                if (row.sent case final sent?)
                  Text(
                    l10n.payoutSentAs(
                      sent.currency,
                      sent.amount.toStringAsFixed(2),
                      sent.rate.toStringAsFixed(2),
                      sent.from,
                    ),
                    style: AppTypography.body(size: 12, color: fox.muted),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                format(row.amount),
                style: AppTypography.cardTitle(color: fox.ink, size: 15),
              ),
              const SizedBox(height: 4),
              StatusChip(label: _status(l10n, row.status), colors: colors),
            ],
          ),
        ],
      ),
    );
  }
}
