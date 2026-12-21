import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_requests_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_home_widgets.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// One request for a venue, on its own screen: who asked, for what, the facts
/// that decide the answer, and Accept and Decline fixed at the bottom while it
/// waits for a reply. Only what the API returns is shown.
class VenueRequestDetailPage extends ConsumerWidget {
  const VenueRequestDetailPage({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final requests = ref.watch(venueRequestsProvider);
    final request =
        requests.asData?.value.where((r) => r.id == requestId).firstOrNull;

    return Scaffold(
      backgroundColor: fox.ground,
      appBar: AppBar(
        backgroundColor: fox.ground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          l10n.requestDetailTitle,
          style: AppTypography.sheetTitle(color: fox.ink),
        ),
      ),
      body: requests.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: fox.primaryStrong),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(venueRequestsProvider),
        ),
        data: (_) => request == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.requestGone,
                    textAlign: TextAlign.center,
                    style: AppTypography.body(color: fox.muted),
                  ),
                ),
              )
            : _Detail(request: request),
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.request});

  final VenueRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final money = ref.watch(moneyFormatterProvider);
    final start = request.startAt;
    final replyBy = request.replyBy;
    final who = request.clientName;

    final rows = <(String, String)>[
      (l10n.requestRowVenue, request.venueName),
      if (start != null)
        (l10n.requestRowDate, DateFormat.yMMMEd(locale).format(start)),
      if (request.price != null)
        (
          l10n.requestRowPrice,
          money.format(request.price!, kBaseCurrency, locale: locale),
        ),
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: spaceCardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (who != null && who.isNotEmpty) ...[
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: fox.roleEvent.background,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              who.characters.first.toUpperCase(),
                              style: AppTypography.button(
                                color: fox.roleEvent.foreground,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              who,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.button(color: fox.ink),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      l10n.requestWantsVenue,
                      style: AppTypography.body(size: 13, color: fox.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      request.eventName,
                      style: AppTypography.sectionTitle(color: fox.ink),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: spaceCardDecoration(context),
                child: Column(
                  children: [
                    for (final (i, row) in rows.indexed) ...[
                      if (i > 0) Divider(height: 1, color: fox.line),
                      _FactRow(label: row.$1, value: row.$2),
                    ],
                    if (request.needsReply && replyBy != null) ...[
                      Divider(height: 1, color: fox.line),
                      _FactRow(
                        label: l10n.requestRowAnswerBy,
                        value: DateFormat.MMMd(locale).add_jm().format(replyBy),
                        valueColor: fox.gold,
                      ),
                    ],
                  ],
                ),
              ),
              if (request.needsReply) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.requestDeclineHint,
                  style: AppTypography.body(size: 13, color: fox.muted),
                ),
              ],
            ],
          ),
        ),
        if (request.needsReply || request.canDecline)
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
                    if (request.needsReply) ...[
                      FoxButton(
                        label: l10n.requestAcceptFull,
                        expand: true,
                        onPressed: () => unawaited(
                          answerVenueRequest(
                            context,
                            ref,
                            request,
                            accept: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FoxButton(
                        label: l10n.requestDecline,
                        variant: FoxButtonVariant.secondary,
                        expand: true,
                        onPressed: () => unawaited(
                          answerVenueRequest(
                            context,
                            ref,
                            request,
                            accept: false,
                          ),
                        ),
                      ),
                    ] else
                      FoxButton(
                        label: l10n.requestDeclineBooked,
                        variant: FoxButtonVariant.secondary,
                        expand: true,
                        onPressed: () => unawaited(
                          declineBookedRequest(context, ref, request),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Text(label, style: AppTypography.body(color: fox.muted)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.button(color: valueColor ?? fox.ink),
            ),
          ),
        ],
      ),
    );
  }
}
