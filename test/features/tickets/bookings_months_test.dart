import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/tickets/presentation/pages/tickets_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_template/shared/tickets/booking_problems_repository.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements ApiService {}

Ticket _ticket(String id, String name, DateTime start, {String? status}) =>
    Ticket(
      id: id,
      eventName: name,
      startAt: start,
      endAt: start.add(const Duration(hours: 5)),
      status: status ?? 'confirmed',
      ticketCode: 'FXP-$id',
    );

Widget _app({List<Ticket> upcoming = const [], List<Ticket> past = const []}) {
  final api = _Api();
  when(() => api.get(any())).thenAnswer((_) async => {'data': <Object>[]});
  return ProviderScope(
    overrides: [
      bookingProblemsRepositoryProvider.overrideWithValue(
        BookingProblemsRepository(api),
      ),
      realtimeServiceProvider.overrideWithValue(null),
      availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
      upcomingTicketsProvider.overrideWith((ref) async => upcoming),
      pastTicketsProvider.overrideWith((ref) async => past),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TicketsPage(),
    ),
  );
}

void main() {
  void phone(WidgetTester tester, {double width = 800}) {
    tester.view
      ..physicalSize = Size(width, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('the next booking is Next up, the rest are under Later', (
    tester,
  ) async {
    phone(tester);
    final now = DateTime.now();
    final soon = now.add(const Duration(days: 2, hours: 1));
    final later = DateTime(now.year + 1, 3, 12, 18);

    await tester.pumpWidget(
      _app(
        upcoming: [
          _ticket('1', 'Sky Hall', soon),
          _ticket('2', 'March party', later),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NEXT UP'), findsOneWidget);
    expect(find.text('Starts in 2 days'), findsOneWidget);
    expect(find.text('Sky Hall'), findsOneWidget);
    expect(find.text('Show pass'), findsOneWidget);
    expect(find.text('LATER'), findsOneWidget);
    expect(find.text('March party'), findsOneWidget);
    // The later one shows its date block: weekday, day and month.
    expect(find.text('${later.day}'), findsOneWidget);
    expect(
      find.text(DateFormat.MMM().format(later).toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('a row opens the booking, with its pass', (tester) async {
    phone(tester);
    final now = DateTime.now();
    await tester.pumpWidget(
      _app(
        upcoming: [
          _ticket('1', 'Sky Hall', now.add(const Duration(days: 2))),
          _ticket('2', 'March party', DateTime(now.year + 1, 3, 12, 18)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('March party'));
    await tester.pumpAndSettle();

    expect(find.text('Your booking'), findsOneWidget);
    expect(find.text('01'), findsOneWidget);
    expect(find.text('Your pass'), findsOneWidget);
    expect(find.text('Booking FXP-2'), findsOneWidget);
  });

  testWidgets('the same month of two years is two groups', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      _app(
        past: [
          _ticket('1', 'Last year', DateTime(2025, 11, 5, 18)),
          _ticket('2', 'Year before', DateTime(2024, 11, 5, 18)),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('NOVEMBER 2025'), findsOneWidget);
    expect(find.text('NOVEMBER 2024'), findsOneWidget);
  });

  testWidgets('the date block does not squeeze the ticket on a narrow phone', (
    tester,
  ) async {
    phone(tester, width: 320);
    final start = DateTime.now().add(const Duration(days: 3));

    await tester.pumpWidget(_app(upcoming: [_ticket('1', 'Sky Hall', start)]));
    await tester.pumpAndSettle();

    expect(find.text('Sky Hall'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
