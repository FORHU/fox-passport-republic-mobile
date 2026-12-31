import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Where a service is wanted: one of the person's venue bookings on those
/// days, one of their saved Places, or somewhere else (typed as an address).
class EventPlace {
  const EventPlace._(this.key, this.title, this.subtitle, this.location);

  /// A venue booking: its venue name, with its address or city.
  factory EventPlace.booking(Ticket t) {
    final name = (t.venueName ?? '').trim().isNotEmpty
        ? t.venueName!.trim()
        : t.eventName.trim();
    final where = (t.venueAddress ?? '').trim().isNotEmpty
        ? t.venueAddress!.trim()
        : (t.city ?? '').trim();
    return EventPlace._(
      'booking:${t.id}',
      name,
      where,
      [name, if (where.isNotEmpty) where].join(', '),
    );
  }

  /// A saved Place: its name, with its street and city.
  factory EventPlace.place(MyPlace p) {
    final where = [p.addressLine, p.city]
        .map((s) => (s ?? '').trim())
        .where((s) => s.isNotEmpty)
        .join(', ');
    return EventPlace._(
      'place:${p.id}',
      p.name.trim(),
      where,
      [p.name.trim(), if (where.isNotEmpty) where].join(', '),
    );
  }

  /// Not on the list: the address is typed below the field.
  static const other = EventPlace._(otherKey, '', '', '');
  static const otherKey = 'other';

  final String key;
  final String title;
  final String subtitle;

  /// What the booking sends as its place; empty for [other].
  final String location;

  bool get isOther => key == otherKey;
}

/// The person's venue bookings that share a day with [start]..[end], soonest
/// first. Cancelled ones and the demo ticket are left out.
List<Ticket> bookingsOnDays(
  Iterable<Ticket> tickets,
  DateTime start,
  DateTime end,
) {
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final first = day(start);
  final last = day(end);
  return [
    for (final t in tickets)
      if (!t.isSample &&
          t.status != 'cancelled' &&
          !day(t.startAt).isAfter(last) &&
          !day(t.endAt).isBefore(first))
        t,
  ]..sort((a, b) => a.startAt.compareTo(b.startAt));
}

/// "Where is the event?" as a dropdown: the venue bookings on those days, the
/// saved Places, then "Somewhere else…". When exactly one venue booking falls
/// on those days and nothing is chosen yet, it is chosen for the person.
class EventPlaceField extends ConsumerStatefulWidget {
  const EventPlaceField({
    required this.start,
    required this.end,
    required this.selected,
    required this.onPick,
    this.errorText,
    super.key,
  });

  final DateTime start;
  final DateTime end;

  /// The chosen [EventPlace.key], or null.
  final String? selected;
  final ValueChanged<EventPlace> onPick;

  /// The line under the field, in red, when no place is chosen after Next.
  final String? errorText;

  @override
  ConsumerState<EventPlaceField> createState() => _EventPlaceFieldState();
}

class _EventPlaceFieldState extends ConsumerState<EventPlaceField> {
  /// The one booking is chosen once; after that the person decides.
  bool _autoPicked = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ticketsAsync = ref.watch(upcomingTicketsProvider);
    final placesAsync = ref.watch(myPlacesProvider);
    final bookings = [
      for (final t in bookingsOnDays(
        ticketsAsync.asData?.value ?? const [],
        widget.start,
        widget.end,
      ))
        EventPlace.booking(t),
    ];
    final places = [
      for (final p in placesAsync.asData?.value ?? const <MyPlace>[])
        EventPlace.place(p),
    ];
    final loading = ticketsAsync.isLoading || placesAsync.isLoading;

    if (!_autoPicked && widget.selected == null && bookings.length == 1) {
      _autoPicked = true;
      final only = bookings.single;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.selected == null) widget.onPick(only);
      });
    }

    final byKey = {
      for (final p in [...bookings, ...places, EventPlace.other]) p.key: p,
    };
    // A choice no longer on the list (its booking moved) is not shown.
    final value = byKey.containsKey(widget.selected) ? widget.selected : null;

    DropdownMenuItem<String> header(String text) => DropdownMenuItem<String>(
          enabled: false,
          child: Text(
            text.toUpperCase(),
            style: AppTypography.label(),
          ),
        );
    DropdownMenuItem<String> choice(EventPlace p) => DropdownMenuItem<String>(
          value: p.key,
          child: _ChoiceText(p.title, p.subtitle),
        );

    final items = <DropdownMenuItem<String>>[
      if (bookings.isNotEmpty) ...[
        header(l10n.itemBookPlaceBookings),
        ...bookings.map(choice),
      ],
      if (places.isNotEmpty) ...[
        header(l10n.itemBookPlacePlaces),
        ...places.map(choice),
      ],
      DropdownMenuItem<String>(
        value: EventPlace.otherKey,
        child: Text(l10n.itemBookPlaceOther),
      ),
    ];

    // The field keeps its first value, so a new choice (the one booking
    // chosen for the person) makes a new field.
    return KeyedSubtree(
      key: const Key('item-book-place'),
      child: DropdownButtonFormField<String>(
        key: ValueKey(value),
        initialValue: value,
        isExpanded: true,
        items: items,
        hint: Text(
          loading ? l10n.itemBookPlaceLoading : l10n.itemBookPlaceHint,
        ),
        // The chosen place on one line in the box.
        selectedItemBuilder: (_) => [
          for (final item in items)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                switch (byKey[item.value]) {
                  final EventPlace p when p.isOther => l10n.itemBookPlaceOther,
                  final EventPlace p => p.title,
                  null => '',
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        decoration: InputDecoration(
          labelText: l10n.itemBookPlaceLabel,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          errorText: widget.errorText,
          prefixIcon: const Icon(Icons.place_outlined),
        ),
        onChanged: (key) {
          final p = byKey[key];
          if (p != null) widget.onPick(p);
        },
      ),
    );
  }
}

class _ChoiceText extends StatelessWidget {
  const _ChoiceText(this.title, this.subtitle);

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(size: 13, color: context.fox.muted),
              ),
          ],
        ),
      );
}
