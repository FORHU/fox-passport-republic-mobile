import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Where a request stands, in words.
String matchStateLabel(AppLocalizations l10n, MatchRequestState state) =>
    switch (state) {
      MatchRequestState.awaitingMayor => l10n.mrStateAwaitingMayor,
      MatchRequestState.awaitingFoxer => l10n.mrStateAwaitingFoxer,
      MatchRequestState.awaitingQuote => l10n.mrStateAwaitingQuote,
      MatchRequestState.quoted => l10n.mrStateQuoted,
      MatchRequestState.accepted => l10n.mrStateAccepted,
      MatchRequestState.paid => l10n.mrStatePaid,
      MatchRequestState.declined => l10n.mrStateDeclined,
      MatchRequestState.expired => l10n.mrStateExpired,
      MatchRequestState.cancelled => l10n.mrStateCancelled,
    };

/// Lime when someone must act, green once booked, red once it ended, amber
/// while waiting.
Color matchStateColor(MatchRequestState state) => switch (state) {
      MatchRequestState.paid => AppColors.success,
      MatchRequestState.quoted ||
      MatchRequestState.accepted =>
        AppColors.accent,
      _ when state.isFinished => AppColors.error,
      _ => AppColors.warning,
    };

String matchKindLabel(AppLocalizations l10n, MatchRequestKind kind) =>
    switch (kind) {
      MatchRequestKind.package => l10n.mrKindPackage,
      MatchRequestKind.venue => l10n.mrKindVenue,
      MatchRequestKind.ownIdea => l10n.mrKindOwnIdea,
    };

/// One match request in a list: its state, what and where, with whom and
/// when. Opens the request page.
class MatchRequestTile extends StatelessWidget {
  const MatchRequestTile({
    required this.request,
    required this.userId,
    super.key,
  });

  final MatchRequest request;

  /// The signed-in person, to name the other side of the request.
  final String? userId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final r = request;
    final viewer = r.viewerOf(userId);
    final other = viewer == MatchViewer.client ? r.foxer : r.client;
    final title = r.subject?.label ?? matchKindLabel(l10n, r.kind);
    final color = matchStateColor(r.state);

    return InkWell(
      onTap: () => unawaited(context.push(RouteNames.matchRequest(r.id))),
      borderRadius: AppRadius.brMd,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              matchStateLabel(l10n, r.state).toUpperCase(),
              style: AppTypography.label(color: color),
            ),
            const SizedBox(height: 8),
            Text(title, style: AppTypography.display(size: 18)),
            const SizedBox(height: 4),
            Text(
              [
                matchKindLabel(l10n, r.kind),
                if (other != null && other.name.isNotEmpty) other.name,
                DateFormat('EEE d MMM', locale).format(r.startAt),
                l10n.guestsCount(r.guests),
              ].join(' · '),
              style: AppTypography.body(size: 13),
            ),
          ],
        ),
      ),
    );
  }
}
