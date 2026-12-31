import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/widgets/booking_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _calendar({DateTime? rangeEnd}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BookingCalendar(
          month: DateTime(2026, 11),
          today: DateTime(2026, 11),
          selected: DateTime(2026, 11, 20),
          rangeEnd: rangeEnd,
          unavailable: const {},
          onSelect: (_) {},
          onMonthChanged: (_) {},
        ),
      ),
    );

/// The band pieces drawn behind one day.
Finder _bandOf(String day) => find.descendant(
      of: find.ancestor(of: find.text(day), matching: find.byType(Stack)),
      matching: find.byKey(const ValueKey('band')),
    );

void main() {
  testWidgets('a range covers every day between its ends', (tester) async {
    // Fri 20 to Mon 30 November 2026.
    await tester.pumpWidget(_calendar(rangeEnd: DateTime(2026, 11, 30)));

    expect(_bandOf('20'), findsOneWidget); // Right half only.
    expect(_bandOf('22'), findsNWidgets(2)); // Sunday: the row ends.
    expect(_bandOf('23'), findsNWidgets(2)); // Monday: a new row.
    // The 30th is a Monday: nothing on its row to join, so no stub.
    expect(_bandOf('30'), findsNothing);
    expect(find.text('Covered'), findsOneWidget);
  });

  testWidgets('a single day has no band and no Covered legend', (
    tester,
  ) async {
    await tester.pumpWidget(_calendar());

    expect(find.byKey(const ValueKey('band')), findsNothing);
    expect(find.text('Covered'), findsNothing);
  });

  // The legend says struck out is Booked; past days were struck out too, so
  // on the 22nd most of the month looked taken.
  testWidgets('past days are faint, only booked days are struck out', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BookingCalendar(
            month: DateTime(2026, 12),
            today: DateTime(2026, 12, 22),
            selected: null,
            unavailable: {DateTime(2026, 12, 25)},
            onSelect: (_) {},
            onMonthChanged: (_) {},
          ),
        ),
      ),
    );

    TextDecoration? lineOf(String day) =>
        tester.widget<Text>(find.text(day)).style?.decoration;
    expect(lineOf('10'), isNot(TextDecoration.lineThrough)); // Past.
    expect(lineOf('25'), TextDecoration.lineThrough); // Booked.
    expect(lineOf('26'), isNot(TextDecoration.lineThrough)); // Free.
  });
}
