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
}
