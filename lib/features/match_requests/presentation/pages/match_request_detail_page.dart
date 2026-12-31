import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/match_requests/presentation/widgets/quote_sheet.dart';
import 'package:flutter_template/features/match_requests/presentation/widgets/reason_sheet.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_request_tile.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// One match request, for everyone on it: the Citizen, the Event Foxer and
/// the venue's Mayor see the same record, each with the steps their role
/// allows now (mobile#534).
class MatchRequestDetailPage extends ConsumerStatefulWidget {
  const MatchRequestDetailPage({required this.id, super.key});

  final String id;

  @override
  ConsumerState<MatchRequestDetailPage> createState() =>
      _MatchRequestDetailPageState();
}

class _MatchRequestDetailPageState
    extends ConsumerState<MatchRequestDetailPage> {
  bool _busy = false;

  MatchRequestsRepository get _repo =>
      ref.read(matchRequestsRepositoryProvider);

  /// Runs one step, then reads the request again. [done] is shown on
  /// success; the API's own message on failure.
  Future<void> _run(Future<void> Function() step, {String? done}) async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await step();
      if (mounted && done != null) showTopToast(context, done);
    } on PaymentsUnavailable {
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on PaymentCancelled {
      if (mounted) showTopToast(context, l10n.bookPaymentCancelled);
    } on Object catch (e) {
      if (mounted) {
        showTopToast(
          context,
          e is AppException ? e.message : l10n.mrActionFailed,
        );
      }
    } finally {
      if (mounted) {
        refreshMatchRequests(ref, widget.id);
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _respond({required bool asMayor, required bool accept}) async {
    var reason = '';
    if (!accept) {
      final given = await showReasonSheet(context);
      if (given == null) return;
      reason = given;
    }
    await _run(
      () => _repo.respond(
        widget.id,
        asMayor: asMayor,
        accept: accept,
        reason: reason,
      ),
    );
  }

  Future<void> _declineQuote() async {
    final reason = await showReasonSheet(context);
    if (reason == null) return;
    await _run(() => _repo.declineQuote(widget.id, reason: reason));
  }

  Future<void> _cancel() async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.mrCancelConfirm, style: AppTypography.display()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.mrKeep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.mrCancel,
              style: AppTypography.body(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (sure ?? false) await _run(() => _repo.cancel(widget.id));
  }

  Future<void> _quote(MatchRequest request) async {
    final sent = await showQuoteSheet(context, request: request);
    if (sent ?? false) refreshMatchRequests(ref, widget.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(matchRequestDetailProvider(widget.id));
    final userId = ref.watch(currentUserIdProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.textPrimary,
        title: Text(l10n.mrRequestTitle, style: AppTypography.display()),
      ),
      body: async.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (_, __) => AppStateView(
          kind: AppStateKind.error,
          title: l10n.apiLoadFailed,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(matchRequestDetailProvider(widget.id)),
        ),
        data: (detail) {
          final actions = MatchActions.of(detail, userId);
          return RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            onRefresh: () async =>
                ref.invalidate(matchRequestDetailProvider(widget.id)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _Summary(detail: detail, userId: userId),
                if (_shownQuote(detail) case final quote?) ...[
                  const SizedBox(height: 16),
                  _QuoteCard(quote: quote),
                ],
                if (actions.any) ...[
                  const SizedBox(height: 20),
                  _actionsFor(detail, actions),
                ],
                if (detail.history.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _History(entries: detail.history),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// The quotation waiting for an answer, else the accepted one, else the
  /// latest (declined or expired), so its reason can be read.
  static MatchQuote? _shownQuote(MatchRequestDetail d) =>
      d.openQuote ??
      d.acceptedQuote ??
      (d.quotes.isEmpty ? null : d.quotes.first);

  Widget _actionsFor(MatchRequestDetail detail, MatchActions a) {
    final l10n = context.l10n;
    final r = detail.request;
    Widget pair(
      VoidCallback onAccept,
      VoidCallback onDecline, {
      String? acceptLabel,
      String? declineLabel,
    }) =>
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: acceptLabel ?? l10n.mrAccept,
                onPressed: _busy ? null : onAccept,
                isLoading: _busy,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SecondaryButton(
                label: declineLabel ?? l10n.mrDecline,
                onPressed: _busy ? null : onDecline,
              ),
            ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (a.mayorRespond)
          pair(
            () => _respond(asMayor: true, accept: true),
            () => _respond(asMayor: true, accept: false),
          ),
        if (a.foxerRespond)
          pair(
            () => _respond(asMayor: false, accept: true),
            () => _respond(asMayor: false, accept: false),
          ),
        if (a.sendQuote)
          PrimaryButton(
            label: l10n.mrSendQuote,
            onPressed: _busy ? null : () => _quote(r),
          ),
        if (a.answerQuote)
          pair(
            () => _run(() => _repo.acceptQuote(widget.id)),
            _declineQuote,
            acceptLabel: l10n.mrAcceptQuote,
            declineLabel: l10n.mrDeclineQuote,
          ),
        if (a.pay)
          PrimaryButton(
            label: l10n.matchPayNow,
            isLoading: _busy,
            onPressed: _busy
                ? null
                : () => _run(() => _repo.pay(widget.id), done: l10n.mrPaidDone),
          ),
        if (a.cancel) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy ? null : _cancel,
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(
              l10n.mrCancel,
              style: AppTypography.body(
                color: AppColors.error,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.detail, required this.userId});

  final MatchRequestDetail detail;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final r = detail.request;
    final viewer = r.viewerOf(userId);
    final day = DateFormat('EEEE d MMMM y', locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          matchStateLabel(l10n, r.state).toUpperCase(),
          style: AppTypography.label(color: matchStateColor(r.state)),
        ),
        const SizedBox(height: 8),
        Text(
          r.subject?.label ?? matchKindLabel(l10n, r.kind),
          style: AppTypography.display(size: 24),
        ),
        const SizedBox(height: 16),
        _Row(label: l10n.mrWhat, value: matchKindLabel(l10n, r.kind)),
        if (viewer != MatchViewer.client && r.client != null)
          _Row(label: l10n.mrFrom, value: r.client!.name),
        if (viewer != MatchViewer.foxer && r.foxer != null)
          _Row(label: l10n.mrEventFoxer, value: r.foxer!.name),
        _Row(label: l10n.mrWhen, value: day.format(r.startAt)),
        _Row(label: l10n.mrGuests, value: l10n.guestsCount(r.guests)),
        if (r.note case final note?) _Row(label: l10n.mrNote, value: note),
        if (r.state == MatchRequestState.awaitingMayor &&
            r.mayorDeadline != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.mrMayorDeadline(day.format(r.mayorDeadline!)),
              style: AppTypography.body(size: 13),
            ),
          ),
        if (r.declineReason case final reason?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.mrReason(reason),
              style: AppTypography.body(size: 13, color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(label, style: AppTypography.body(size: 13)),
            ),
            Expanded(
              child: Text(
                value,
                style: AppTypography.body(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      );
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote});

  final MatchQuote quote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    // The API sends no currency on a quotation; it is the platform's.
    String money(num v) => formatMoney(v, kBaseCurrency, locale: locale);
    final status = switch (quote.status) {
      MatchQuoteStatus.sent => l10n.mrQuoteExpires(
          DateFormat('EEE d MMM, HH:mm', locale).format(quote.expiresAt),
        ),
      MatchQuoteStatus.accepted => l10n.mrQuoteAccepted,
      MatchQuoteStatus.declined => l10n.mrQuoteDeclined,
      MatchQuoteStatus.expired => l10n.mrQuoteExpired,
    };

    Widget line(String label, String value, {bool strong = false}) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: strong
                      ? AppTypography.display()
                      : AppTypography.body(size: 13),
                ),
              ),
              Text(
                value,
                style: strong
                    ? AppTypography.display()
                    : AppTypography.body(color: AppColors.textPrimary),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: quote.status == MatchQuoteStatus.sent
              ? AppColors.accent
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.mrQuoteTitle.toUpperCase(),
            style: AppTypography.label(color: AppColors.accent),
          ),
          const SizedBox(height: 4),
          Text(status, style: AppTypography.body(size: 12)),
          const SizedBox(height: 8),
          for (final l in quote.lines)
            line(
              l.quantity > 1 ? '${l.name} × ${l.quantity}' : l.name,
              money(l.price),
            ),
          const Divider(color: AppColors.border, height: 20),
          line(l10n.mrQuoteItems, money(quote.itemsTotal)),
          line(l10n.mrQuotePlatformFee, money(quote.platformFee)),
          if (quote.processingFee > 0)
            line(l10n.mrQuoteProcessingFee, money(quote.processingFee)),
          line(l10n.mrQuoteTotal, money(quote.total), strong: true),
          if (quote.note case final note?) ...[
            const SizedBox(height: 10),
            Text(note, style: AppTypography.body(size: 13)),
          ],
          if (quote.declineReason case final reason?) ...[
            const SizedBox(height: 10),
            Text(
              l10n.mrReason(reason),
              style: AppTypography.body(size: 13, color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.entries});

  final List<MatchHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final when = DateFormat('d MMM, HH:mm', locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.mrHistory, style: AppTypography.display()),
        const SizedBox(height: 8),
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    when.format(e.at),
                    style: AppTypography.body(size: 12),
                  ),
                ),
                Expanded(
                  child: Text(
                    [
                      matchStateLabel(l10n, e.state),
                      if (e.note != null) e.note!,
                    ].join(' · '),
                    style: AppTypography.body(
                      size: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
