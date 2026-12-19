import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/personal_code/personal_qr_provider.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

const _personal = 'https://foxpassport.com/u/0123456789abcdef0123456789abcdef';

Ticket _ticket({String status = 'confirmed', String? code}) => Ticket(
      id: 'b1',
      eventName: 'Sky Hall',
      startAt: DateTime.now().add(const Duration(days: 5)),
      endAt: DateTime.now().add(const Duration(days: 5, hours: 5)),
      status: status,
      ticketCode: code,
    );

Widget _card(Ticket ticket, {String? personal = _personal}) => ProviderScope(
      retry: (_, __) => null,
      overrides: [
        displayCurrencyProvider.overrideWithValue('PHP'),
        fxRatesProvider.overrideWith((ref) async => null),
        myPersonalQrProvider.overrideWith((ref) async => personal),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: TicketCard(ticket: ticket)),
        ),
      ),
    );

String? _qrData(WidgetTester tester) {
  final qr = find.descendant(
    of: find.byKey(const ValueKey('ticket-qr')),
    matching: find.byType(QrImageView),
  );
  if (qr.evaluate().isEmpty) return null;
  return (tester.widget<QrImageView>(qr).key! as ValueKey<String>).value;
}

void main() {
  testWidgets('a confirmed booking shows the personal QR, and says so', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_card(_ticket()));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(_qrData(tester), _personal);
    expect(find.text('Your personal QR'), findsOneWidget);
    expect(
      find.text('This is the QR on your profile, not one made for this '
          'event. The same code checks you in at every event.'),
      findsOneWidget,
    );
  });

  testWidgets('the personal QR is used even when an old ticket code exists', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_card(_ticket(code: 'FXP-1234')));
    await tester.pump();

    expect(_qrData(tester), _personal);
  });

  testWidgets('without the personal QR, an old ticket code still shows', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_card(_ticket(code: 'FXP-1234'), personal: null));
    await tester.pump();

    expect(_qrData(tester), 'FXP-1234');
  });

  testWidgets('a pending booking shows no QR and no note yet', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_card(_ticket(status: 'pending')));
    await tester.pump();

    expect(_qrData(tester), isNull);
    expect(find.text('Your personal QR'), findsNothing);
  });
}
