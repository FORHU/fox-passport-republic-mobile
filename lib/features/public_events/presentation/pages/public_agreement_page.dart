import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/public_events/presentation/widgets/ask_again_sheet.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/public_agreements/public_agreement.dart';
import 'package:flutter_template/shared/public_agreements/public_agreements_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Where a public booking's agreement stands, for the citizen who booked
/// (screens 6, 20, 21, 22, 24, 26 and 27 of the public-events design):
/// waiting for the venue owner (and the Event Foxer), changed terms to
/// accept, agreed and ready to pay, declined or unanswered, or booked and
/// public. Nothing is charged before everyone agrees.
class PublicAgreementPage extends ConsumerStatefulWidget {
  const PublicAgreementPage({required this.bookingId, super.key});

  final String bookingId;

  @override
  ConsumerState<PublicAgreementPage> createState() =>
      _PublicAgreementPageState();
}

class _PublicAgreementPageState extends ConsumerState<PublicAgreementPage> {
  bool _busy = false;

  Future<void> _act(Future<String?> Function() call) async {
    setState(() => _busy = true);
    final error = await call();
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showTopToast(
        context,
        error.isEmpty ? context.l10n.agreementFailed : error,
      );
    }
  }

  /// Pays what the server says is due; the booking then shows as booked.
  Future<void> _pay(num shownAmount) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(paymentsRepositoryProvider).payDue(
            bookingId: widget.bookingId,
            shownAmount: shownAmount,
          );
      if (!mounted) return;
      showTopToast(context, l10n.agreementPaid);
    } on PaymentsUnavailable {
      if (mounted) showTopToast(context, l10n.bookPaymentsSoon);
    } on PaymentCancelled {
      if (mounted) showTopToast(context, l10n.bookPaymentCancelled);
    } on Object catch (e) {
      if (mounted) showTopToast(context, '$e'.isEmpty ? l10n.bookFailed : '$e');
    } finally {
      ref.invalidate(publicAgreementProvider(widget.bookingId));
      if (mounted) setState(() => _busy = false);
    }
  }

  /// No public event after all: the owners aren't asked any more, and it
  /// can be paid as a private booking.
  Future<void> _bookPrivate(num shownAmount) async {
    setState(() => _busy = true);
    final error = await ref
        .read(publicAgreementActionsProvider)
        .makePrivate(widget.bookingId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showTopToast(
        context,
        error.isEmpty ? context.l10n.agreementFailed : error,
      );
      return;
    }
    await _pay(shownAmount);
  }

  /// New terms for the owner who didn't answer; once sent, the page shows
  /// the request waiting again.
  Future<void> _askAgain() async {
    final l10n = context.l10n;
    final sent = await showAskAgainSheet(context, bookingId: widget.bookingId);
    if (sent && mounted) showTopToast(context, l10n.agreementSent);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(publicAgreementProvider(widget.bookingId));
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(backgroundColor: AppColors.canvas),
      body: SafeArea(
        child: async.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
          error: (_, __) => AppStateView(
            kind: AppStateKind.error,
            title: l10n.agreementLoadError,
            actionLabel: l10n.retry,
            onAction: () =>
                ref.invalidate(publicAgreementProvider(widget.bookingId)),
          ),
          data: (data) => _body(context, data.view, data.booking),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AgreementView view,
    AgreementBooking booking,
  ) {
    final l10n = context.l10n;
    final total = booking.totalAmount;
    switch (view.status) {
      case AgreementStatus.waiting:
        final package = view.parties.length > 1;
        return _Layout(
          title: package ? l10n.agreementWaitingAll : l10n.agreementSent,
          body: package ? l10n.agreementWaitingAllBody : l10n.agreementSentBody,
          actions: [
            PrimaryButton(
              label: l10n.agreementBackHome,
              onPressed: () => context.go(RouteNames.home),
            ),
            if (!booking.paid)
              SecondaryButton(
                label: l10n.agreementBookPrivateInstead,
                isLoading: _busy,
                onPressed: _busy ? null : () => _bookPrivate(total),
              ),
          ],
          children: [
            _EventCard(booking: booking),
            _Parties(parties: view.parties),
            if (!booking.paid) ...[
              _Point(
                title: l10n.agreementDateHeld,
                body: l10n.agreementDateHeldBody,
              ),
              _Point(
                title: l10n.agreementPayAfter,
                body: l10n.agreementPayAfterBody,
              ),
            ],
          ],
        );
      case AgreementStatus.countered:
        final party = view.countered;
        return _Layout(
          title: party?.role == AgreementRole.eventFoxer
              ? l10n.agreementFoxerChanged
              : l10n.agreementOwnerChanged,
          body: l10n.agreementChangedBody,
          actions: [
            PrimaryButton(
              label: l10n.agreementAcceptTerms,
              isLoading: _busy,
              onPressed: _busy
                  ? null
                  : () => _act(
                        () => ref
                            .read(publicAgreementActionsProvider)
                            .accept(widget.bookingId),
                      ),
            ),
            if (!booking.paid)
              SecondaryButton(
                label: l10n.agreementBookPrivate,
                onPressed: _busy ? null : () => _bookPrivate(total),
              ),
          ],
          children: [
            _Box(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (party?.proposedOpenSpots != null) ...[
                    Text(
                      l10n.agreementOpenSpots,
                      style: AppTypography.display(),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${booking.openSpots}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const TextSpan(text: '  '),
                          TextSpan(
                            text: '${party!.proposedOpenSpots}',
                            style: const TextStyle(color: AppColors.warning),
                          ),
                        ],
                      ),
                      style: AppTypography.body(),
                    ),
                  ],
                  if (party?.proposedNotes != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.publicEventHouseRules,
                      style: AppTypography.display(),
                    ),
                    Text(party!.proposedNotes!, style: AppTypography.body()),
                  ],
                ],
              ),
            ),
            Text(
              l10n.agreementHeldNoCharge,
              style: AppTypography.body(size: 12),
            ),
          ],
        );
      case AgreementStatus.agreed:
        if (booking.paid) {
          return _Layout(
            title: l10n.agreementBooked,
            body: l10n.agreementBookedBody,
            actions: [
              PrimaryButton(
                label: l10n.agreementViewTicket,
                onPressed: () => context.go(RouteNames.tickets),
              ),
            ],
            children: [
              _EventCard(booking: booking),
              _Box(
                child: Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: l10n.agreementWhoCanCome,
                        value: l10n.peoplePublic,
                      ),
                    ),
                    Expanded(
                      child: _Stat(
                        label: l10n.agreementOpenSpots,
                        value: '${booking.openSpots}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
        final locale = Localizations.localeOf(context).toLanguageTag();
        return _Layout(
          title: l10n.agreementAgreed,
          body: l10n.agreementAgreedBody,
          actions: [
            PrimaryButton(
              label: l10n.agreementContinuePay,
              isLoading: _busy,
              onPressed: _busy ? null : () => _pay(total),
            ),
          ],
          children: [
            _Box(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.agreementWhatAgreed,
                    style: AppTypography.display(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.agreementOpenSpots,
                          style: AppTypography.body(),
                        ),
                      ),
                      Text(
                        '${booking.openSpots}',
                        style: AppTypography.body(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _Parties(parties: view.parties, bare: true),
                ],
              ),
            ),
            _Box(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.agreementTotal,
                      style: AppTypography.display(),
                    ),
                  ),
                  Text(
                    ref
                        .watch(moneyFormatterProvider)
                        .format(total, booking.currency, locale: locale),
                    style: AppTypography.display(),
                  ),
                ],
              ),
            ),
            if (view.payBy != null)
              Text(
                l10n.agreementPayBy(
                  DateFormat('EEE, d MMM, h:mm a', locale).format(view.payBy!),
                ),
                style: AppTypography.body(size: 12, color: AppColors.warning),
              ),
          ],
        );
      case AgreementStatus.declined:
      case AgreementStatus.expired:
        final ended = view.ended;
        final declined = view.status == AgreementStatus.declined;
        // Nobody said no, so the owner can be asked again, or the citizen
        // can look elsewhere (screen 26); a paid booking simply stays.
        final canRetry = !declined && !booking.paid;
        return _Layout(
          title: declined ? l10n.agreementDeclined : l10n.agreementNoAnswer,
          body: booking.paid
              ? l10n.agreementStaysPrivate
              : l10n.agreementNotCharged,
          actions: [
            if (booking.paid)
              PrimaryButton(
                label: l10n.agreementViewTicket,
                onPressed: () => context.go(RouteNames.tickets),
              )
            else
              PrimaryButton(
                label: l10n.agreementBookPrivate,
                isLoading: _busy,
                onPressed: _busy ? null : () => _pay(total),
              ),
            if (canRetry) ...[
              SecondaryButton(
                key: const Key('agreement-ask-again'),
                label: l10n.agreementAskAgain,
                onPressed: _busy ? null : _askAgain,
              ),
              TextButton(
                key: const Key('agreement-find-venue'),
                onPressed: _busy
                    ? null
                    : () => context.push(RouteNames.searchFor('venues')),
                child: Text(
                  l10n.agreementFindVenue,
                  style: AppTypography.body().copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ],
          children: [
            _EventCard(booking: booking),
            // The time to book it as private or ask again (mobile#577).
            if (!booking.paid && view.decideBy != null)
              _Box(
                child: Text(
                  l10n.agreementDecideBy(
                    DateFormat(
                      'EEE, d MMM, h:mm a',
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(view.decideBy!),
                  ),
                  key: const Key('agreement-decide-by'),
                  style: AppTypography.body(color: AppColors.textPrimary),
                ),
              ),
            if (declined && ended?.reason != null)
              _Box(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.agreementReason,
                      style: AppTypography.body(size: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ended!.reason!,
                      style: AppTypography.body(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            if (!booking.paid)
              Text(
                canRetry
                    ? l10n.agreementCanAskAgain
                    : l10n.agreementCanBookPrivate,
                style: AppTypography.body(),
              ),
          ],
        );
      case AgreementStatus.none:
        return AppStateView(
          title: l10n.agreementNone,
          actionLabel: l10n.agreementViewTicket,
          onAction: () => context.go(RouteNames.tickets),
        );
    }
  }
}

class _Layout extends StatelessWidget {
  const _Layout({
    required this.title,
    required this.body,
    required this.children,
    required this.actions,
  });

  final String title;
  final String body;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(title, style: AppTypography.display(size: 24)),
              const SizedBox(height: 8),
              Text(body, style: AppTypography.body()),
              for (final child in children) ...[
                const SizedBox(height: 16),
                child,
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                actions[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.booking});

  final AgreementBooking booking;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return _Box(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(booking.eventName, style: AppTypography.display()),
          Text(
            DateFormat('EEE, d MMM yyyy', locale).format(booking.startAt),
            style: AppTypography.body(),
          ),
        ],
      ),
    );
  }
}

/// Each party and where their answer stands.
class _Parties extends StatelessWidget {
  const _Parties({required this.parties, this.bare = false});

  final List<AgreementParty> parties;
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final rows = Column(
      children: [
        for (final p in parties)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.firstName, style: AppTypography.display(size: 15)),
                      Text(
                        p.role == AgreementRole.eventFoxer
                            ? l10n.agreementEventFoxer
                            : l10n.agreementVenueOwner,
                        style: AppTypography.body(size: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    textAlign: TextAlign.end,
                    switch (p.answer) {
                      AgreementAnswer.agreed => l10n.agreementPartyAgreed,
                      AgreementAnswer.countered => l10n.agreementPartyChanged,
                      AgreementAnswer.declined => l10n.agreementPartyDeclined,
                      AgreementAnswer.expired => l10n.agreementPartyNoAnswer,
                      AgreementAnswer.pending => p.deadlineAt == null
                          ? l10n.agreementPartyWaiting
                          : l10n.agreementPartyWaitingUntil(
                              DateFormat('EEE, h:mm a', locale)
                                  .format(p.deadlineAt!),
                            ),
                    },
                    style: AppTypography.body(
                      size: 12,
                      color: p.answer == AgreementAnswer.agreed
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return bare ? rows : _Box(child: rows);
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.display(size: 15)),
        Text(body, style: AppTypography.body()),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.body(size: 12)),
        Text(value, style: AppTypography.display(size: 15)),
      ],
    );
  }
}
