import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/change_request_card.dart';
import 'package:flutter_template/shared/currency/currency.dart';
import 'package:flutter_template/shared/tickets/edit_request.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_template/shared/widgets/app_state_view.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:intl/intl.dart';

/// A change a citizen asked for on a booking at this person's venue: what is
/// booked now, what would change and cost, and Approve or Decline (mobile#746).
/// The API decides who may answer; anyone else only reads it.
class VenueBookingChangePage extends ConsumerWidget {
  const VenueBookingChangePage({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final change = ref.watch(editRequestProvider(bookingId));
    final booking = ref.watch(changedBookingProvider(bookingId));

    void reload() => ref
      ..invalidate(editRequestProvider(bookingId))
      ..invalidate(changedBookingProvider(bookingId));

    final Widget body;
    if (change.hasError || booking.hasError) {
      body = AppStateView(
        kind: AppStateKind.error,
        title: l10n.itemPassNotFound,
        actionLabel: l10n.retry,
        onAction: reload,
      );
    } else if (!change.hasValue || !booking.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = RefreshIndicator(
        onRefresh: () async {
          reload();
          await ref.read(editRequestProvider(bookingId).future);
        },
        child: _Body(
          booking: booking.requireValue,
          change: change.requireValue,
          onAnswered: reload,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.venueChangeTitle)),
      body: body,
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({
    required this.booking,
    required this.change,
    required this.onAnswered,
  });

  final ChangedBooking booking;
  final EditRequest? change;
  final VoidCallback onAnswered;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _busy = false;

  /// Sends an answer once, then shows the change as the API has it now: it may
  /// have been answered elsewhere, withdrawn, or run out of time.
  Future<void> _answer(Future<void> Function() send, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    var message = context.l10n.apiActionFailed;
    try {
      await send();
      message = done;
    } on AppException catch (e) {
      message = e.message;
    } on Object {
      // The general message stands.
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showTopToast(context, message);
    widget.onAnswered();
  }

  Future<void> _decline(String id) async {
    final l10n = context.l10n;
    final why = await askReason(
      context,
      l10n.itemPassDeclineTitle,
      required: false,
    );
    if (why == null || !mounted) return;
    await _answer(
      () => ref.read(editRequestsRepositoryProvider).decline(id, why),
      l10n.itemPassChangeDeclined,
    );
  }

  String? _booked(BuildContext context) {
    final booking = widget.booking;
    final start = booking.start;
    if (start == null) return null;
    final dates = DateFormat.yMMMd();
    final end = switch (booking.end) {
      final end? when end.isAfter(start) => lastDayBefore(end),
      _ => start,
    };
    final guests = booking.guests;
    return [
      if (DateUtils.isSameDay(start, end))
        dates.format(start)
      else
        '${dates.format(start)} – ${dates.format(end)}',
      if (guests != null) context.l10n.guestsCount(guests),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final booking = widget.booking;
    final change = widget.change;
    final booked = _booked(context);
    final canAnswer = change != null && change.isPending && change.canApprove;

    return ListView(
      key: const Key('venue-change'),
      padding: const EdgeInsets.all(16),
      children: [
        if (booking.eventName.isNotEmpty)
          Text(
            booking.eventName,
            style: AppTypography.display(size: 22, color: fox.ink),
          ),
        if (booking.citizenName case final name?)
          Text(
            l10n.itemPassBookedBy(name),
            style: AppTypography.body(color: fox.muted),
          ),
        if (booked != null)
          Text(
            l10n.venueChangeBookedNow(booked),
            style: AppTypography.body(color: fox.muted),
          ),
        const SizedBox(height: 16),
        if (change == null)
          Text(
            l10n.venueChangeNone,
            style: AppTypography.body(color: fox.ink),
          )
        else
          ChangeRequestCard(
            change: change,
            currency: change.price?.currency ?? kBaseCurrency,
            forProvider: true,
            busy: _busy,
            onApprove: canAnswer
                ? () => _answer(
                      () => ref
                          .read(editRequestsRepositoryProvider)
                          .approve(change.id),
                      l10n.itemPassChangeApproved,
                    )
                : null,
            onDecline: canAnswer ? () => _decline(change.id) : null,
          ),
      ],
    );
  }
}
