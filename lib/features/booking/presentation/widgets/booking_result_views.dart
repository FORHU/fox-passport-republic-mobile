import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/formatting/money.dart';
import 'package:flutter_template/shared/widgets/booked_check.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// "You're booked": the booking is paid and the ticket is in the Bookings tab.
class BookingConfirmedView extends StatelessWidget {
  const BookingConfirmedView({
    required this.selection,
    required this.receipt,
    required this.onViewTicket,
    required this.onMessageOwner,
    required this.onBackHome,
    this.onInviteGuests,
    this.notice,
    this.vibrate = true,
    super.key,
  });

  /// Shown under what was booked: the guest list, until it is saved.
  final Widget? notice;

  /// False right after the payment dialog, which already tapped.
  final bool vibrate;

  final BookingSelection selection;
  final BookingReceipt receipt;
  final VoidCallback onViewTicket;

  /// Opens the booking's guest list; null hides the button (a sample).
  final VoidCallback? onInviteGuests;
  final VoidCallback onMessageOwner;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final when = selection.dateLabel(locale) ?? '';

    final fox = context.fox;
    // An event is a night out: "You're going" (HANDOFF FlowTicket).
    final event = selection.package != null;
    return _ResultScaffold(
      icon: BookedCheck(
        key: const Key('booked-check'),
        background: fox.primaryStrong,
        tick: fox.onPrimary,
        vibrate: vibrate,
      ),
      title: event ? l10n.joinYoureGoing : l10n.bookBookedTitle,
      subtitle: l10n.bookBookedSub,
      body: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  EyebrowLabel(l10n.bookConfirmed, color: fox.primaryStrong),
                  if (receipt.isSample)
                    Text(
                      l10n.bookSampleTag.toUpperCase(),
                      style: AppTypography.label(),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                selection.venue.title,
                style: AppTypography.display(size: 18),
              ),
              const SizedBox(height: 2),
              Text(
                [
                  if (when.isNotEmpty) when,
                  l10n.guestsCount(selection.guests),
                ].join(' · '),
                style: AppTypography.body(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: fox.line, height: 1),
              ),
              _KeyValue(
                label: l10n.bookReference,
                value: receipt.shownReference,
                mono: true,
              ),
              const SizedBox(height: 8),
              _KeyValue(
                label: l10n.bookTotalCharged,
                value: formatMoney(
                  receipt.totalAmount,
                  receipt.currency,
                  locale: locale,
                ),
                strong: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              event
                  ? Icons.qr_code_2_rounded
                  : Icons.workspace_premium_outlined,
              size: 16,
              color: fox.primaryStrong,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                event
                    ? '${l10n.joinShowAtDoor} ${l10n.bookAttendHint}'
                    : l10n.bookAttendHint,
                style: AppTypography.body(size: 12),
              ),
            ),
          ],
        ),
        if (notice != null) notice!,
      ],
      actions: [
        _PrimaryButton(label: l10n.bookViewTicket, onTap: onViewTicket),
        if (onInviteGuests case final invite?) ...[
          const SizedBox(height: 10),
          _OutlineButton(
            label: l10n.bookInviteGuests,
            icon: Icons.person_add_alt_1_rounded,
            onTap: invite,
          ),
        ],
        const SizedBox(height: 10),
        _OutlineButton(
          label: selection.package?.hostId != null
              ? l10n.bookMessageHost
              : l10n.bookMessageOwner,
          icon: Icons.chat_bubble_outline_rounded,
          onTap: onMessageOwner,
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: onBackHome, child: Text(l10n.bookBackHome)),
      ],
    );
  }
}

/// "Request sent": guests are over capacity, so the owner decides first and
/// nothing has been charged.
class BookingRequestSentView extends StatelessWidget {
  const BookingRequestSentView({
    required this.selection,
    required this.receipt,
    required this.onMessageOwner,
    required this.onBackHome,
    this.notice,
    super.key,
  });

  /// Shown under what was booked: the guest list, until it is saved.
  final Widget? notice;

  final BookingSelection selection;
  final BookingReceipt receipt;
  final VoidCallback onMessageOwner;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

    final hosted = selection.package?.hostId != null;
    return _ResultScaffold(
      icon: _StatusBadge(
        color: context.fox.statusPending.foreground,
        child: Icon(
          Icons.hourglass_bottom_rounded,
          size: 30,
          color: context.fox.statusPending.foreground,
        ),
      ),
      title: l10n.bookRequestSentTitle,
      // A package's host answers; otherwise the venue (mobile#782).
      subtitle: hosted ? l10n.bookRequestSentSubHost : l10n.bookRequestSentSub,
      body: [
        _Step(
          icon: Icons.mail_outline_rounded,
          title: l10n.bookReqDelivered,
          body: hosted
              ? l10n.bookReqDeliveredBodyHost(selection.guests)
              : l10n.bookReqDeliveredBody(selection.guests),
        ),
        const SizedBox(height: 14),
        _Step(
          icon: Icons.notifications_none_rounded,
          title: l10n.bookNotified,
          body: l10n.bookNotifiedBody,
        ),
        const SizedBox(height: 14),
        _Step(
          icon: Icons.credit_card_rounded,
          title: l10n.bookPayAfter,
          body: l10n.bookPayAfterBody,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(context),
          child: Column(
            children: [
              _KeyValue(
                label: l10n.bookReference,
                value: receipt.shownReference,
                mono: true,
              ),
              const SizedBox(height: 8),
              _KeyValue(
                label: l10n.bookAmountIfApproved,
                value: formatMoney(
                  receipt.totalAmount,
                  receipt.currency,
                  locale: locale,
                ),
                strong: true,
              ),
            ],
          ),
        ),
        if (notice != null) notice!,
      ],
      actions: [
        _PrimaryButton(
          label: selection.package?.hostId != null
              ? l10n.bookMessageHost
              : l10n.bookMessageOwner,
          onTap: onMessageOwner,
        ),
        const SizedBox(height: 10),
        _OutlineButton(label: l10n.bookBackHome, onTap: onBackHome),
      ],
    );
  }
}

/// "Waiting for Suppliers": a package whose host isn't matched with some of
/// its Suppliers asks them first (API ADR 0010). Nothing is charged; the
/// booking is paid from Bookings once they confirm.
class BookingAwaitingSuppliersView extends StatelessWidget {
  const BookingAwaitingSuppliersView({
    required this.receipt,
    required this.onViewBooking,
    required this.onBackHome,
    this.notice,
    super.key,
  });

  /// Shown under what was booked: the guest list, until it is saved.
  final Widget? notice;

  final BookingReceipt receipt;
  final VoidCallback onViewBooking;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

    return _ResultScaffold(
      icon: _StatusBadge(
        color: context.fox.statusPending.foreground,
        child: Icon(
          Icons.hourglass_bottom_rounded,
          size: 30,
          color: context.fox.statusPending.foreground,
        ),
      ),
      title: l10n.bookAwaitingTitle,
      subtitle: l10n.bookAwaitingSub(receipt.awaitingSuppliers),
      body: [
        _Step(
          icon: Icons.notifications_none_rounded,
          title: l10n.bookNotified,
          body: l10n.bookAwaitingNext,
        ),
        if (receipt.suppliers.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SupplierAnswers(suppliers: receipt.suppliers),
        ],
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(context),
          child: Column(
            children: [
              _KeyValue(
                label: l10n.bookReference,
                value: receipt.shownReference,
                mono: true,
              ),
              const SizedBox(height: 8),
              _KeyValue(
                label: l10n.bookAmountToPay,
                value: formatMoney(
                  receipt.totalAmount,
                  receipt.currency,
                  locale: locale,
                ),
                strong: true,
              ),
            ],
          ),
        ),
        if (notice != null) notice!,
      ],
      actions: [
        // Nothing is booked yet, so there is no ticket: the booking waits in
        // the Bookings tab.
        _PrimaryButton(label: l10n.bookSeeInBookings, onTap: onViewBooking),
        const SizedBox(height: 10),
        _OutlineButton(label: l10n.bookBackHome, onTap: onBackHome),
      ],
    );
  }
}

/// "1 of 3 agreed", then each Supplier with where they stand.
class _SupplierAnswers extends StatelessWidget {
  const _SupplierAnswers({required this.suppliers});

  final List<SupplierReply> suppliers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final agreed =
        suppliers.where((s) => s.answer == SupplierAnswer.agreed).length;
    final now = DateTime.now();
    return Container(
      key: const Key('booking-supplier-answers'),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.bookAgreedCount(agreed, suppliers.length),
            style: AppTypography.display(size: 15, color: fox.ink),
          ),
          for (final s in suppliers) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: fox.line),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(size: 14, color: fox.ink),
                      ),
                      Text(
                        switch (s.kind) {
                          PackageItemKind.venue => l10n.bookKindVenue,
                          PackageItemKind.service => l10n.bookKindService,
                          PackageItemKind.gear => l10n.bookKindGear,
                        },
                        style: AppTypography.body(size: 12, color: fox.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                switch (s.answer) {
                  SupplierAnswer.agreed => StatusChip(
                      label: l10n.bookSupplierAgreed,
                      colors: fox.statusLive,
                    ),
                  SupplierAnswer.declined => StatusChip(
                      label: l10n.bookSupplierDeclined,
                      colors: FoxPair(fox.primarySoft, fox.primaryText),
                    ),
                  SupplierAnswer.waiting => StatusChip(
                      label: _waitingLabel(l10n, s.deadline, now),
                      colors: fox.statusPending,
                    ),
                },
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// "Waiting · 18 h left", rounded up so the last hour still shows 1 h.
  static String _waitingLabel(
    AppLocalizations l10n,
    DateTime? deadline,
    DateTime now,
  ) {
    if (deadline == null || !deadline.isAfter(now)) {
      return l10n.bookSupplierWaiting;
    }
    final hours = (deadline.difference(now).inMinutes / 60).ceil();
    return l10n.bookSupplierWaitingLeft(hours);
  }
}

BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
      color: context.fox.surface,
      borderRadius: AppRadius.brTile,
      border: Border.all(color: context.fox.line),
    );

class _ResultScaffold extends StatelessWidget {
  const _ResultScaffold({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.actions,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final List<Widget> body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            children: [
              Center(child: icon),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.display(size: 24),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTypography.body(),
              ),
              const SizedBox(height: 24),
              ...body,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(children: actions),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: child,
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: context.fox.chip,
            borderRadius: AppRadius.brSm,
          ),
          child: Icon(icon, size: 18, color: context.fox.primaryStrong),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.display(size: 14),
              ),
              const SizedBox(height: 2),
              Text(body, style: AppTypography.body(size: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({
    required this.label,
    required this.value,
    this.mono = false,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.body(size: 13)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: mono
                ? AppTypography.label(color: context.fox.ink)
                : AppTypography.display(size: strong ? 16 : 14),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      FoxButton(label: label, onPressed: onTap, height: 52, expand: true);
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FoxButton(
        label: label,
        onPressed: onTap,
        variant: FoxButtonVariant.secondary,
        icon: icon,
        height: 52,
        expand: true,
      );
}
