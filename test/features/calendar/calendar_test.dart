import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/calendar/presentation/pages/calendar_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/calendar/calendar_entry.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarEntry _entry(
  String id,
  CalendarRole role,
  String title, {
  int startHour = 19,
  int endHour = 23,
}) {
  final now = DateTime.now();
  return CalendarEntry(
    id: id,
    role: role,
    title: title,
    start: DateTime(now.year, now.month, now.day, startHour),
    end: DateTime(now.year, now.month, now.day, endHour),
    status: 'confirmed',
  );
}

Widget _app(
  Future<List<CalendarEntry>> Function() load, {
  VoidCallback? onOpenTickets,
}) {
  return ProviderScope(
    // Riverpod retries a failed provider by itself; the error test wants the
    // error state, then a tap.
    retry: (_, __) => null,
    overrides: [
      calendarEntriesProvider.overrideWith((ref, range) => load()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // The calendar is the Calendar switch of Bookings: no screen of its own.
      home: Scaffold(
        body: CalendarView(onOpenTickets: onOpenTickets ?? () {}),
      ),
    ),
  );
}

void main() {
  group('CalendarEntry', () {
    test('reads a row and ignores one it cannot place', () {
      final entry = CalendarEntry.tryParse({
        'id': 'booking:b1',
        'kind': 'event',
        'role': 'guest',
        'title': 'Garden Party',
        'start': '2026-12-20T10:00:00.000Z',
        'end': '2026-12-20T14:00:00.000Z',
        'status': 'confirmed',
      })!;
      expect(entry.role, CalendarRole.guest);
      expect(entry.title, 'Garden Party');
      expect(entry.end.isAfter(entry.start), isTrue);

      expect(CalendarEntry.tryParse({'role': 'nobody', 'start': 'x'}), isNull);
      expect(
        CalendarEntry.tryParse({
          'role': 'host',
          'start': 'not a date',
        }),
        isNull,
      );
    });

    test('an entry covers each day it touches, not the one after midnight', () {
      final entry = CalendarEntry(
        id: 'e',
        role: CalendarRole.host,
        title: 'Two nights',
        start: DateTime(2026, 12, 20, 20),
        end: DateTime(2026, 12, 22),
        status: '',
      );
      expect(entry.coversDay(DateTime(2026, 12, 19)), isFalse);
      expect(entry.coversDay(DateTime(2026, 12, 20)), isTrue);
      expect(entry.coversDay(DateTime(2026, 12, 21)), isTrue);
      expect(entry.coversDay(DateTime(2026, 12, 22)), isFalse);
    });
  });

  group('CalendarView', () {
    testWidgets('lists what is on the chosen day and filters by role', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          () async => [
            _entry('a', CalendarRole.guest, 'Rooftop Launch Night'),
            _entry('b', CalendarRole.host, 'Garden Birthday', startHour: 10),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rooftop Launch Night'), findsOneWidget);
      expect(find.text('Garden Birthday'), findsOneWidget);

      await tester.tap(find.text('Events I host'));
      await tester.pumpAndSettle();

      expect(find.text('Garden Birthday'), findsNothing);
      expect(find.text('Rooftop Launch Night'), findsOneWidget);
    });

    testWidgets('with one role in the month there is no role filter', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          () async => [_entry('a', CalendarRole.guest, 'Rooftop Launch Night')],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rooftop Launch Night'), findsOneWidget);
      expect(find.byType(FilterChip), findsNothing);
      expect(find.text('My bookings'), findsNothing);
    });

    testWidgets('two roles get a filter, and a hidden role can be turned on', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          () async => [
            _entry('a', CalendarRole.guest, 'Rooftop Launch Night'),
            _entry('b', CalendarRole.host, 'Garden Birthday', startHour: 10),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FilterChip), findsNWidgets(2));
      await tester.tap(find.text('Events I host'));
      await tester.pumpAndSettle();
      // The chip stays after its role is hidden, so it can be turned back on.
      expect(find.byType(FilterChip), findsNWidgets(2));
      expect(find.text('Garden Birthday'), findsNothing);

      await tester.tap(find.text('Events I host'));
      await tester.pumpAndSettle();
      expect(find.text('Garden Birthday'), findsOneWidget);
    });

    testWidgets('a chosen chip is a tint, so its dot is never hidden', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          () async => [
            _entry('a', CalendarRole.guest, 'Rooftop Launch Night'),
            _entry('b', CalendarRole.host, 'Garden Birthday', startHour: 10),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final host = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, 'Events I host'),
      );
      final dot = (host.avatar! as CircleAvatar).backgroundColor!;
      // The fill is a see-through tint of the role colour, not the colour
      // itself (a solid lime fill hid the lime dot).
      expect(host.selectedColor!.a, lessThan(0.5));
      expect(dot.a, 1.0);
      expect(dot, roleColor(CalendarRole.host));
    });

    test('each role has a distinct colour in both light and dark FoxColors',
        () {
      for (final fox in const [FoxColors.light, FoxColors.dark]) {
        final colours = {
          for (final role in CalendarRole.values) roleColor(role, fox),
        };
        expect(colours.length, CalendarRole.values.length);
      }

      expect(roleColor(CalendarRole.guest, FoxColors.light),
          const Color(0xFF7A5600));
      expect(roleColor(CalendarRole.host, FoxColors.light),
          const Color(0xFFA8222D));
      expect(roleColor(CalendarRole.organizer, FoxColors.light),
          const Color(0xFF5B47C9));
      expect(roleColor(CalendarRole.venue, FoxColors.light),
          const Color(0xFF1F4FBF));
      expect(roleColor(CalendarRole.supplier, FoxColors.light),
          const Color(0xFF137A4A));

      expect(roleColor(CalendarRole.guest, FoxColors.dark),
          const Color(0xFFFFD76B));
      expect(roleColor(CalendarRole.host, FoxColors.dark),
          const Color(0xFFFFB3B5));
      expect(roleColor(CalendarRole.organizer, FoxColors.dark),
          const Color(0xFFC9BEFF));
      expect(roleColor(CalendarRole.venue, FoxColors.dark),
          const Color(0xFFA9C2FF));
      expect(roleColor(CalendarRole.supplier, FoxColors.dark),
          const Color(0xFF7FE8B4));
    });

    testWidgets('legend chips show five distinct role colours in dark theme', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            calendarEntriesProvider.overrideWith(
              (ref, range) async => [
                _entry('1', CalendarRole.guest, 'Jazz Night'),
                _entry('2', CalendarRole.host, 'Launch Party', startHour: 10),
                _entry('3', CalendarRole.organizer, 'Gala', startHour: 11),
                _entry('4', CalendarRole.venue, 'Villa Wedding', startHour: 12),
                _entry('5', CalendarRole.supplier, 'Audio Rig', startHour: 13),
              ],
            ),
          ],
          child: MaterialApp(
            theme:
                ThemeData.dark().copyWith(extensions: const [FoxColors.dark]),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: CalendarView(onOpenTickets: () {})),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final chips = tester.widgetList<FilterChip>(find.byType(FilterChip));
      expect(chips.length, CalendarRole.values.length);
      final dotColours = {
        for (final chip in chips)
          (chip.avatar! as CircleAvatar).backgroundColor!,
      };
      expect(dotColours, {
        for (final role in CalendarRole.values) roleColor(role, FoxColors.dark),
      });
    });

    testWidgets('has a Today button and no title or back arrow of its own', (
      tester,
    ) async {
      await tester.pumpWidget(_app(() async => <CalendarEntry>[]));
      await tester.pumpAndSettle();

      expect(find.text('Today'), findsOneWidget);
      // The Bookings screen draws the title; this is only the month.
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      expect(find.text('Calendar'), findsNothing);
    });

    testWidgets('Open tickets on a booking asks to show the Bookings list', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var opened = 0;

      await tester.pumpWidget(
        _app(
          () async => [_entry('a', CalendarRole.guest, 'Rooftop Launch Night')],
          onOpenTickets: () => opened++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rooftop Launch Night'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open tickets'));
      await tester.pumpAndSettle();

      expect(opened, 1);
    });

    testWidgets('says so when the day is empty', (tester) async {
      await tester.pumpWidget(_app(() async => <CalendarEntry>[]));
      await tester.pumpAndSettle();

      expect(find.text('Nothing on this day.'), findsOneWidget);
    });

    testWidgets('a failed load says so and can be retried', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _app(() async {
          calls++;
          if (calls == 1) throw Exception('offline');
          return [_entry('a', CalendarRole.guest, 'Rooftop Launch Night')];
        }),
      );
      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Rooftop Launch Night'), findsOneWidget);
    });
  });
}
