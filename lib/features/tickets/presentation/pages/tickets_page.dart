import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/calendar/presentation/pages/calendar_page.dart';
import 'package:flutter_template/features/tickets/presentation/pages/booking_detail_page.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/match_request_card.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/offline_note.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/tickets_skeleton.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_tile.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_request_item.dart';
import 'package:flutter_template/shared/matches/match_request_tile.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// What the list shows. The calendar is a different way to look at bookings,
/// not another state, so it is a view switch in the header (see [_ViewToggle]).
enum _Segment { upcoming, requests, past }

/// Tickets: the bookings the user holds, upcoming and past.
class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({this.initialSegment, super.key});

  /// `requests` opens on the Match requests switch, `calendar` on the
  /// calendar view.
  final String? initialSegment;

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage> {
  late _Segment _segment = _fromParam(widget.initialSegment);
  late bool _calendar = widget.initialSegment == 'calendar';

  static _Segment _fromParam(String? value) => switch (value) {
        'requests' => _Segment.requests,
        _ => _Segment.upcoming,
      };

  @override
  void didUpdateWidget(TicketsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The shell keeps this page alive, so a link arrives as an update.
    if (oldWidget.initialSegment != widget.initialSegment &&
        widget.initialSegment != null) {
      setState(() {
        _segment = _fromParam(widget.initialSegment);
        _calendar = widget.initialSegment == 'calendar';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tickets = _segment == _Segment.upcoming
        ? ref.watch(upcomingTicketsProvider)
        : ref.watch(pastTicketsProvider);
    final requests = ref.watch(myMatchRequestsProvider);
    // Match requests (mobile#534); the legacy ones above stay readable.
    final sent = ref.watch(myMatchRequestsV2Provider);

    final header = Row(
      children: [
        if (Navigator.canPop(context))
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        Expanded(
          child: Text(
            l10n.bookings,
            style: AppTypography.display(size: 28, color: context.fox.ink),
          ),
        ),
        FoxIconButton(
          icon: Icons.search_rounded,
          tooltip: l10n.search,
          onPressed: () => unawaited(context.push(RouteNames.search)),
        ),
        const SizedBox(width: 6),
        _ViewToggle(
          calendar: _calendar,
          onChanged: (calendar) => setState(() => _calendar = calendar),
        ),
      ],
    );
    // The board's Upcoming | History, with Requests between them so match
    // requests keep a place.
    final pills = UnderlineTabBar(
      labels: [
        l10n.ticketsUpcoming,
        l10n.ticketsRequests,
        l10n.bookingsHistory,
      ],
      selected: _segment.index,
      onChanged: (i) => setState(() => _segment = _Segment.values[i]),
    );

    // The calendar draws its own scrolling month, so it sits below a fixed
    // header instead of inside the list the other views share. It has its own
    // role filter, so the Upcoming / Requests / Past switch is not shown.
    if (_calendar) {
      return Scaffold(
        backgroundColor: context.fox.ground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: header,
              ),
              Expanded(
                child: CalendarView(
                  onOpenTickets: () => setState(() {
                    _calendar = false;
                    _segment = _Segment.upcoming;
                  }),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.fox.ground,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: context.fox.primaryStrong,
          backgroundColor: context.fox.surface,
          onRefresh: () async {
            ref
              ..invalidate(upcomingTicketsProvider)
              ..invalidate(pastTicketsProvider)
              ..invalidate(myItemBookingsProvider)
              ..invalidate(myMatchRequestsProvider)
              ..invalidate(myMatchRequestsV2Provider);
          },
          child: ListView(
            padding:
                const EdgeInsets.fromLTRB(16, 12, 16, FoxBottomNav.overlap),
            children: [
              header,
              const SizedBox(height: 16),
              ..._needsYou(
                requests.asData?.value ?? const [],
                sent.asData?.value ?? const [],
                l10n,
              ),
              pills,
              const SizedBox(height: 16),
              if (_segment == _Segment.requests) ...[
                ...sent.when(
                  loading: () => const [RequestsSkeleton()],
                  error: (_, __) => [
                    _loadError(
                      l10n.apiLoadFailed,
                      l10n.retry,
                      () => ref.invalidate(myMatchRequestsV2Provider),
                    ),
                  ],
                  data: (list) => [
                    // What needs the person is shown above, once.
                    for (final r in list.where((r) => !_needsYouNew(r)))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        // Each one is the person's own: they are its client.
                        child: MatchRequestTile(request: r, userId: r.clientId),
                      ),
                  ],
                ),
                ...requests.when(
                  loading: () => const [RequestsSkeleton()],
                  error: (_, __) => [
                    _loadError(
                      l10n.apiLoadFailed,
                      l10n.retry,
                      () => ref.invalidate(myMatchRequestsProvider),
                    ),
                  ],
                  data: (list) {
                    final earlier = [
                      for (final r in list)
                        if (!r.needsPayment) r,
                    ];
                    final none =
                        list.isEmpty && (sent.asData?.value.isEmpty ?? false);
                    if (none) {
                      return [
                        _empty(
                          l10n.ticketsEmptyRequests,
                          icon: Icons.mark_email_unread_outlined,
                        ),
                      ];
                    }
                    return [
                      if (earlier.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 12),
                          child: Text(
                            l10n.mrEarlierRequests.toUpperCase(),
                            style: AppTypography.label(),
                          ),
                        ),
                        for (final r in earlier)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: MatchRequestCard(item: r),
                          ),
                      ],
                    ];
                  },
                ),
              ] else
                ...tickets.when(
                  loading: () => const [TicketsSkeleton()],
                  error: (_, __) => [
                    _loadError(l10n.apiLoadFailed, l10n.retry, () {
                      if (_segment == _Segment.upcoming) {
                        ref.invalidate(upcomingTicketsProvider);
                      } else {
                        ref.invalidate(pastTicketsProvider);
                      }
                    }),
                  ],
                  data: (list) {
                    if (list.isEmpty) {
                      return [
                        if (_segment == _Segment.upcoming)
                          _empty(
                            l10n.ticketsEmptyUpcoming,
                            icon: Icons.event_available_outlined,
                            actionLabel: l10n.ticketsBrowseEvents,
                            onAction: () => context.push(RouteNames.search),
                          )
                        else
                          _empty(l10n.ticketsEmptyPast, icon: Icons.history),
                      ];
                    }
                    final saved = list.map((t) => t.cachedAt).nonNulls;
                    return [
                      // Saved on the phone, not just fetched: say so.
                      if (_segment == _Segment.upcoming && saved.isNotEmpty)
                        OfflineTicketsNote(savedAt: saved.first),
                      if (_segment == _Segment.upcoming)
                        ..._upcoming(list)
                      else
                        ..._groupedByMonth(list),
                    ];
                  },
                ),
              // Gear and services the person booked, each with its own page.
              if (_segment != _Segment.requests) ..._itemBookings(l10n),
            ],
          ),
        ),
      ),
    );
  }

  /// The person's gear and service bookings that are still to come
  /// (Upcoming) or over (History). Nothing while loading or on an error: the
  /// event tickets above carry the page.
  List<Widget> _itemBookings(AppLocalizations l10n) {
    final all = ref.watch(myItemBookingsProvider).asData?.value ?? const [];
    final upcoming = _segment == _Segment.upcoming;
    final shown = [
      for (final b in all)
        if (upcoming ==
            (b.isOpen && !b.end.isBefore(DateUtils.dateOnly(DateTime.now()))))
          b,
    ];
    if (shown.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Text(
          l10n.itemBookingsTitle.toUpperCase(),
          style: AppTypography.label(),
        ),
      ),
      for (final b in upcoming ? shown : shown.reversed)
        ItemBookingTile(booking: b),
    ];
  }

  /// A match request the Citizen must act on: answer a quotation, or pay.
  static bool _needsYouNew(MatchRequest r) =>
      r.state == MatchRequestState.quoted ||
      r.state == MatchRequestState.accepted;

  /// Anything waiting on the person, in a lime-bordered block on top.
  List<Widget> _needsYou(
    List<MatchRequestItem> all,
    List<MatchRequest> sent,
    AppLocalizations l10n,
  ) {
    final waiting = [
      for (final r in all)
        if (r.needsPayment) r,
    ];
    final waitingNew = [
      for (final r in sent)
        if (_needsYouNew(r)) r,
    ];
    if (waiting.isEmpty && waitingNew.isEmpty) return const [];
    return [
      Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: AppRadius.brSection,
          border: Border.all(color: context.fox.primaryStrong),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EyebrowLabel(
              l10n.bookingsNeedsYou,
              color: context.fox.primaryStrong,
            ),
            const SizedBox(height: 10),
            for (final r in waitingNew) ...[
              MatchRequestTile(request: r, userId: r.clientId),
              const SizedBox(height: 12),
            ],
            for (final r in waiting) ...[
              MatchRequestCard(item: r),
              if (r != waiting.last) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    ];
  }

  /// Opens one booking, its numbered sections.
  void _open(Ticket ticket) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BookingDetailPage(ticket: ticket),
        ),
      );

  /// A booking as one compact row; it opens the booking.
  Widget _item(Ticket ticket) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _BookingRow(ticket: ticket, onTap: () => _open(ticket)),
      );

  /// The next booking as the "Next up" card, then the rest under "Later".
  List<Widget> _upcoming(List<Ticket> tickets) => [
        _NextUpCard(ticket: tickets.first, onOpen: () => _open(tickets.first)),
        if (tickets.length > 1) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: EyebrowLabel(context.l10n.bookingsLater),
          ),
          for (final t in tickets.skip(1)) _item(t),
        ],
      ];

  /// Groups tickets under month headers, in the order they come: this month
  /// reads "This month", any other "November 2026". The year is part of the
  /// group, so the same month of two years is never mixed.
  List<Widget> _groupedByMonth(List<Ticket> tickets) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = context.l10n;
    final now = DateTime.now();
    final grouped = <(int, int), List<Ticket>>{};
    for (final t in tickets) {
      grouped.putIfAbsent((t.startAt.year, t.startAt.month), () => []).add(t);
    }
    final widgets = <Widget>[];
    for (final entry in grouped.entries) {
      final (year, month) = entry.key;
      final label = year == now.year && month == now.month
          ? l10n.bookingsThisMonth
          : DateFormat.yMMMM(locale).format(DateTime(year, month));
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: EyebrowLabel(label),
        ),
      );
      for (final t in entry.value) {
        widgets.add(_item(t));
      }
    }
    return widgets;
  }

  Widget _empty(
    String message, {
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 40, color: context.fox.muted),
              const SizedBox(height: 12),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: context.fox.muted),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FoxButton(label: actionLabel, onPressed: onAction),
            ],
          ],
        ),
      );

  Widget _loadError(String message, String retry, VoidCallback onRetry) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: context.fox.muted),
              ),
              TextButton(onPressed: onRetry, child: Text(retry)),
            ],
          ),
        ),
      );
}

/// List | Calendar: two icons in a small pill, level with the title. The
/// chosen one is raised; each is a 44 px thumb target.
class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.calendar, required this.onChanged});

  final bool calendar;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget option({
      required bool isCalendar,
      required IconData icon,
      required String label,
    }) {
      final selected = calendar == isCalendar;
      return Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(isCalendar),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 44,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? context.fox.chip : context.fox.surface,
                borderRadius: AppRadius.brPill,
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected ? context.fox.ink : context.fox.muted,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: context.fox.surface,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: context.fox.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(
            isCalendar: false,
            icon: Icons.view_agenda_outlined,
            label: l10n.ticketsViewList,
          ),
          option(
            isCalendar: true,
            icon: Icons.calendar_month_outlined,
            label: l10n.ticketsViewCalendar,
          ),
        ],
      ),
    );
  }
}

/// A booking's date as the board's block: FRI / 12 / DEC.
class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final fox = context.fox;
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: fox.primarySoft,
        borderRadius: AppRadius.brTile,
      ),
      child: Column(
        children: [
          Text(
            DateFormat.E(locale).format(date).toUpperCase(),
            style: AppTypography.label(color: fox.primaryText),
          ),
          Text(
            '${date.day}',
            style: AppTypography.display(size: 20, color: fox.ink),
          ),
          Text(
            DateFormat.MMM(locale).format(date).toUpperCase(),
            style: AppTypography.label(color: fox.primaryText),
          ),
        ],
      ),
    );
  }
}

/// One booking in the list: its date, what it is, when and where, and where
/// it stands.
class _BookingRow extends StatelessWidget {
  const _BookingRow({required this.ticket, required this.onTap});

  final Ticket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final meta = [
      DateFormat.jm(locale).format(ticket.startAt),
      if (ticket.city != null && ticket.city!.isNotEmpty) ticket.city!,
      l10n.guestsCount(ticket.guestCount),
    ].join(' · ');
    return Material(
      color: fox.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brSection,
        side: BorderSide(color: fox.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _DateBlock(date: ticket.startAt),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.eventName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(size: 15, color: fox.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(size: 12, color: fox.muted),
                    ),
                    const SizedBox(height: 6),
                    StatusChip(
                      label: TicketCard.statusLabel(l10n, ticket.status),
                      colors: TicketCard.statusColors(fox, ticket.status),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: fox.faint),
            ],
          ),
        ),
      ),
    );
  }
}

/// The next booking, large: how soon it starts, what and where, and the two
/// things to do on the way (the pass, directions).
class _NextUpCard extends StatelessWidget {
  const _NextUpCard({required this.ticket, required this.onOpen});

  final Ticket ticket;
  final VoidCallback onOpen;

  /// "Starts in 3 h 20 min", "Starts in 2 days", or "Happening now".
  static String startsIn(AppLocalizations l10n, Ticket ticket, DateTime now) {
    final left = ticket.startAt.difference(now);
    if (left.isNegative) return l10n.bookingsHappeningNow;
    if (left.inDays >= 1) {
      return l10n.bookingsStartsIn(l10n.bookingsDays(left.inDays));
    }
    return l10n.bookingsStartsIn(
      l10n.bookingsHoursMinutes(left.inHours, left.inMinutes.remainder(60)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fox = context.fox;
    final locale = Localizations.localeOf(context).toString();
    final when = [
      ticket.dateLabel(locale),
      DateFormat.jm(locale).format(ticket.startAt),
      if (ticket.city != null && ticket.city!.isNotEmpty) ticket.city!,
    ].join(' · ');
    // Directions only once the place is shared: a confirmed booking.
    final directions = ticket.isSample ||
        (ticket.status == 'confirmed' && ticket.endAt.isAfter(DateTime.now()));
    return InkCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(l10n.bookingsNextUp, color: fox.primarySoft),
          const SizedBox(height: 8),
          Text(
            startsIn(l10n, ticket, DateTime.now()),
            style: AppTypography.label(color: fox.onMedia),
          ),
          const SizedBox(height: 4),
          Text(
            ticket.eventName,
            style: AppTypography.display(size: 22, color: fox.onMedia),
          ),
          const SizedBox(height: 4),
          Text(
            when,
            style: AppTypography.body(size: 13, color: fox.onMedia),
          ),
          const SizedBox(height: 8),
          StatusChip(
            label: [
              TicketCard.statusLabel(l10n, ticket.status),
              l10n.guestsCount(ticket.guestCount),
            ].join(' · '),
            colors: TicketCard.statusColors(fox, ticket.status),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FoxButton(
                  label: l10n.bookingsShowPass,
                  icon: Icons.qr_code_2_rounded,
                  onPressed: onOpen,
                  expand: true,
                ),
              ),
              if (directions) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FoxButton(
                    label: l10n.ticketDirections,
                    icon: Icons.location_on_outlined,
                    variant: FoxButtonVariant.secondary,
                    expand: true,
                    onPressed: () =>
                        unawaited(openTicketDirections(context, ticket)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
