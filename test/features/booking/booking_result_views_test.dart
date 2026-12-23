import 'package:flutter/material.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/widgets/booking_result_views.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_fox.dart';

const _item = CatalogItem(
  id: 'e1',
  kind: CatalogKind.events,
  title: 'Golden Hour Rooftop',
);

const _receipt = BookingReceipt(
  id: 'b1',
  reference: 'FOX-2412',
  totalAmount: 350,
  currency: 'PHP',
  needsApproval: false,
);

void main() {
  testWidgets('an event booking says "You\'re going", with a way home', (
    tester,
  ) async {
    var home = false;
    await pumpFox(
      tester,
      BookingConfirmedView(
        selection: const BookingSelection(
          venue: _item,
          guests: 2,
          package: EventPackage(
            id: 'p1',
            name: 'Golden Hour Rooftop',
            estimatedTotal: 350,
            platformFeeAmount: 0,
          ),
        ),
        receipt: _receipt,
        onViewTicket: () {},
        onMessageOwner: () {},
        onBackHome: () => home = true,
      ),
    );

    expect(find.text("You're going"), findsOneWidget);
    expect(
      find.textContaining('Show your ticket at the door.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Back to home'));
    expect(home, isTrue);
  });

  testWidgets('a venue booking stays "You\'re booked"', (tester) async {
    await pumpFox(
      tester,
      BookingConfirmedView(
        selection: const BookingSelection(venue: _item),
        receipt: _receipt,
        onViewTicket: () {},
        onMessageOwner: () {},
        onBackHome: () {},
      ),
    );

    expect(find.text("You're booked"), findsOneWidget);
    expect(find.text('Your ticket is in the Bookings tab.'), findsOneWidget);
    // No date picked: the line starts with the guests, not a dot.
    expect(find.text('1 guest'), findsOneWidget);
    expect(find.textContaining('Show your ticket'), findsNothing);
    // No guest list to open (a sample): no Invite guests.
    expect(find.text('Invite guests'), findsNothing);
  });

  testWidgets('Invite guests opens the guest list when there is one', (
    tester,
  ) async {
    var invited = false;
    await pumpFox(
      tester,
      BookingConfirmedView(
        selection: const BookingSelection(venue: _item),
        receipt: _receipt,
        onViewTicket: () {},
        onInviteGuests: () => invited = true,
        onMessageOwner: () {},
        onBackHome: () {},
      ),
    );

    await tester.ensureVisible(find.text('Invite guests'));
    await tester.tap(find.text('Invite guests'));
    expect(invited, isTrue);
  });

  testWidgets('waiting for Suppliers points to Bookings, not a ticket', (
    tester,
  ) async {
    var opened = false;
    await pumpFox(
      tester,
      BookingAwaitingSuppliersView(
        receipt: const BookingReceipt(
          id: 'b2',
          reference: 'FOX-2413',
          totalAmount: 350,
          currency: 'PHP',
          needsApproval: false,
          awaitingSuppliers: 2,
        ),
        onViewBooking: () => opened = true,
        onBackHome: () {},
      ),
    );

    expect(find.text('View ticket'), findsNothing);
    await tester.ensureVisible(find.text('See it in Bookings'));
    await tester.tap(find.text('See it in Bookings'));
    expect(opened, isTrue);
  });

  testWidgets('waiting for Suppliers lists who has answered', (tester) async {
    await pumpFox(
      tester,
      BookingAwaitingSuppliersView(
        receipt: BookingReceipt(
          id: 'b2',
          reference: 'FOX-2413',
          totalAmount: 350,
          currency: 'PHP',
          needsApproval: false,
          awaitingSuppliers: 1,
          suppliers: [
            const SupplierReply(
              name: 'Capitol Rooftop',
              kind: PackageItemKind.venue,
              answer: SupplierAnswer.agreed,
            ),
            SupplierReply(
              name: 'DJ set',
              kind: PackageItemKind.service,
              answer: SupplierAnswer.waiting,
              deadline: DateTime.now().add(
                const Duration(hours: 17, minutes: 30),
              ),
            ),
            const SupplierReply(
              name: 'Photo booth',
              kind: PackageItemKind.gear,
              answer: SupplierAnswer.declined,
            ),
          ],
        ),
        onViewBooking: () {},
        onBackHome: () {},
      ),
    );

    expect(find.text('1 of 3 agreed'), findsOneWidget);
    expect(find.text('Capitol Rooftop'), findsOneWidget);
    expect(find.text('Venue'), findsOneWidget);
    expect(find.text('Agreed'), findsOneWidget);
    expect(find.text('Waiting · 18 h left'), findsOneWidget);
    expect(find.text('Declined'), findsOneWidget);
  });

  testWidgets('without the detail, no Supplier list', (tester) async {
    await pumpFox(
      tester,
      BookingAwaitingSuppliersView(
        receipt: const BookingReceipt(
          id: 'b2',
          reference: 'FOX-2413',
          totalAmount: 350,
          currency: 'PHP',
          needsApproval: false,
          awaitingSuppliers: 2,
        ),
        onViewBooking: () {},
        onBackHome: () {},
      ),
    );

    expect(find.byKey(const Key('booking-supplier-answers')), findsNothing);
  });

  testWidgets('a package booking offers to message its host', (tester) async {
    await pumpFox(
      tester,
      BookingConfirmedView(
        selection: const BookingSelection(
          venue: _item,
          package: EventPackage(
            id: 'p1',
            name: 'Golden Hour Rooftop',
            estimatedTotal: 350,
            platformFeeAmount: 0,
            hostId: 'host-1',
          ),
        ),
        receipt: _receipt,
        onViewTicket: () {},
        onMessageOwner: () {},
        onBackHome: () {},
      ),
    );

    expect(find.text('Message your host'), findsOneWidget);
    expect(find.text('Message the venue'), findsNothing);
  });

  testWidgets('a venue booking messages the venue', (tester) async {
    await pumpFox(
      tester,
      BookingConfirmedView(
        selection: const BookingSelection(venue: _item),
        receipt: _receipt,
        onViewTicket: () {},
        onMessageOwner: () {},
        onBackHome: () {},
      ),
    );

    expect(find.text('Message the venue'), findsOneWidget);
  });

  test("a package reads its host's id", () {
    expect(
      EventPackage.fromJson(const {
        'id': 'p1',
        'name': 'Golden Hour Rooftop',
        'owner': {'id': 'host-1', 'name': 'Aya Mendoza'},
      }).hostId,
      'host-1',
    );
    expect(
      EventPackage.fromJson(const {'id': 'p1', 'name': 'x', 'ownerId': 'h2'})
          .hostId,
      'h2',
    );
  });
}
