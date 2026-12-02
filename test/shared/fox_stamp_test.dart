import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/citizens/citizen_profile.dart';
import 'package:flutter_template/shared/fox_stamp/fox_stamp.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('the fox stamp (mobile#572)', () {
    testWidgets('shows the place and the date in its band', (tester) async {
      await tester.pumpWidget(
        _wrap(const FoxStamp(placeName: 'Casa Verde', detail: '02 DEC 2026')),
      );
      expect(find.text('CASA VERDE'), findsOneWidget);
      expect(find.text('02 DEC 2026'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Passport stamp: Casa Verde, 02 DEC 2026'),
        findsOneWidget,
      );
    });

    testWidgets('fits a long place name without overflowing', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const FoxStamp(
            placeName:
                'The Grand Seaside Pavilion and Garden Resort of Batangas',
            detail: '02 DEC 2026',
            width: 120,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        find.text('THE GRAND SEASIDE PAVILION AND GARDEN RESORT OF BATANGAS'),
        findsOneWidget,
      );
    });

    test('formats the date line', () {
      expect(formatStampDate(DateTime.utc(2026, 12, 2, 4)), '02 DEC 2026');
    });
  });

  group('a stamp from the API', () {
    test('takes the place and city it was earned at', () {
      final s = CitizenStamp.tryParse({
        'id': 's1',
        'eventName': 'Garden party',
        'locationName': 'Casa Verde',
        'locationCity': 'Taguig',
        'eventDate': '2026-12-02T10:00:00Z',
        'venue': {'name': 'Old venue name', 'city': 'Makati'},
      })!;
      expect(s.place, 'Casa Verde');
      expect(s.city, 'Taguig');
      expect(s.date, isNotNull);
    });

    test("someone else's profile: the venue only, no date", () {
      final s = CitizenStamp.tryParse({
        'id': 's1',
        'venue': {'name': 'Casa Verde', 'city': 'Taguig'},
      })!;
      expect(s.place, 'Casa Verde');
      expect(s.city, 'Taguig');
      expect(s.date, isNull);
    });
  });
}
