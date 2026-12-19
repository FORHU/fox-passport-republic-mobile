import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/tickets/event_perks.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_test/flutter_test.dart';

Ticket _ticket({String? hostId}) => Ticket(
      id: 'b1',
      eventName: 'Golden Hour Rooftop',
      startAt: DateTime.now().add(const Duration(days: 2)),
      endAt: DateTime.now().add(const Duration(days: 2, hours: 4)),
      status: 'confirmed',
      guestCount: 2,
      ticketCode: 'FOX-2412',
      templateId: 'tpl1',
      hostId: hostId,
      venueName: 'Capitol Commons, Rooftop Level 5',
      venueAddress: 'Meralco Ave, Pasig',
      lat: 14.57,
      lng: 121.06,
    );

Widget _card(Ticket ticket, {String? me = 'me'}) => ProviderScope(
      retry: (_, __) => null,
      overrides: [
        displayCurrencyProvider.overrideWithValue('PHP'),
        fxRatesProvider.overrideWith((ref) async => null),
        currentUserIdProvider.overrideWithValue(me),
        eventPerksProvider.overrideWith(
          (ref, templateId) async => const [
            EventPerk(
              id: 'k1',
              title: 'Welcome drink',
              description: 'One per guest',
              tokenCost: 50,
            ),
          ],
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: TicketCard(ticket: ticket)),
        ),
      ),
    );

void _size(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the pass says who it admits and opens large', (tester) async {
    _size(tester);
    await tester.pumpWidget(_card(_ticket()));
    await tester.pump();

    expect(find.text('Booking FOX-2412'), findsOneWidget);
    expect(find.text('Admits 2'), findsOneWidget);
    expect(find.text('Add to wallet'), findsNothing);

    await tester.tap(find.byKey(const Key('ticket-open-pass')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticket-pass-dialog')), findsOneWidget);
  });

  testWidgets('Getting there names the venue, with a map', (tester) async {
    _size(tester);
    await tester.pumpWidget(_card(_ticket()));
    await tester.pump();

    expect(find.text('Capitol Commons, Rooftop Level 5'), findsOneWidget);
    expect(find.text('Meralco Ave, Pasig'), findsOneWidget);
    expect(find.byKey(const Key('ticket-map')), findsOneWidget);
    expect(find.text('Get directions'), findsOneWidget);
  });

  testWidgets('perks are listed with their price', (tester) async {
    _size(tester);
    await tester.pumpWidget(_card(_ticket()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome drink'), findsOneWidget);
    expect(find.text('One per guest · 50 Tokens'), findsOneWidget);
    expect(find.text('1 perk'), findsOneWidget);
  });

  testWidgets("Contact the host shows for someone else's event only", (
    tester,
  ) async {
    _size(tester);
    await tester.pumpWidget(_card(_ticket(hostId: 'host1')));
    await tester.pump();
    expect(find.byKey(const Key('manage-host')), findsOneWidget);

    await tester.pumpWidget(_card(_ticket(hostId: 'me')));
    await tester.pump();
    expect(find.byKey(const Key('manage-host')), findsNothing);
  });
}
