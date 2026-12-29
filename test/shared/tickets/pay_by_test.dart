import 'package:flutter/material.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/pay_by_line.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // api#815: an agreed, unpaid private booking is cancelled at `payBy`.
  group('Ticket.payBy', () {
    final now = DateTime(2030, 3, 1, 12);
    Ticket ticket({String status = 'pending', Object? payBy}) =>
        Ticket.fromBooking({
          'id': 'b1',
          'status': status,
          'startAt': '2030-03-10T10:00:00.000Z',
          'endAt': '2030-03-10T16:00:00.000Z',
          'event': const {'name': 'Social Night'},
          'payBy': payBy,
        });

    test('is read from the booking', () {
      final t = ticket(payBy: '2030-03-02T13:00:00.000Z');
      expect(t.payBy, DateTime.utc(2030, 3, 2, 13).toLocal());
      expect(t.payByFrom(now), t.payBy);
    });

    test('is null when the API sends none', () {
      expect(ticket().payBy, isNull);
      expect(ticket().payByFrom(now), isNull);
    });

    test('is not shown once paid, or once the time has passed', () {
      expect(
        ticket(status: 'confirmed', payBy: '2030-03-02T13:00:00.000Z')
            .payByFrom(now),
        isNull,
      );
      expect(
        ticket(payBy: '2030-02-27T13:00:00.000Z').payByFrom(now),
        isNull,
      );
    });
  });

  testWidgets('PayByLine says when, and that it is cancelled after', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PayByLine(payBy: DateTime(2030, 3, 2, 21), note: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Pay by Sat, Mar 2'), findsOneWidget);
    expect(find.textContaining('the booking is cancelled.'), findsOneWidget);
  });
}
