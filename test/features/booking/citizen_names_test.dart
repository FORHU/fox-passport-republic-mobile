import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/widgets/booking_result_views.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_fox.dart';

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Skyline Hall',
);

const _receipt = BookingReceipt(
  id: 'b1',
  reference: 'FOX-2412',
  totalAmount: 350,
  currency: 'PHP',
  needsApproval: true,
);

/// mobile#782: citizens see the Provider for gear and services, their host
/// for an event package, and the venue for a venue booking. Never "owner".
void main() {
  final arb = (jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>)
      .cast<String, dynamic>();

  test('citizen booking text never says owner', () {
    const keys = [
      'messageOwnerSample',
      'bookOverCapacity',
      'bookOverCapacityHost',
      'bookNotesTitle',
      'bookNotesTitleHost',
      'bookMessageOwner',
      'bookMessageHost',
      'bookRequestSentSub',
      'bookRequestSentSubHost',
      'bookReqDeliveredBody',
      'bookReqDeliveredBodyHost',
      'itemBookedSub',
      'agreementSentBody',
      'agreementWaitingAllBody',
      'agreementOwnerChanged',
      'agreementDeclined',
      'agreementNoAnswer',
      'agreementReason',
      'agreementCanAskAgain',
      'agreementVenueOwner',
    ];
    for (final key in keys) {
      expect(arb[key], isA<String>(), reason: key);
      expect(
        (arb[key] as String).toLowerCase(),
        isNot(contains('owner')),
        reason: key,
      );
    }
  });

  test('gear and services say the Provider, never Supplier or owner', () {
    for (final key in [
      'itemBookedSub',
      'itemPassSupplierCancelled',
      'itemChangePending',
    ]) {
      final text = arb[key] as String;
      expect(text, contains('Provider'), reason: key);
      expect(text, isNot(contains('Supplier')), reason: key);
    }
  });

  test('a package names your host, not the Event Foxer', () {
    for (final key in [
      'bookMessageHost',
      'bookCommission',
      'agreementFoxerChanged',
      'agreementEventFoxer',
      'agreementWaitingAllBody',
    ]) {
      final text = arb[key] as String;
      expect(text.toLowerCase(), contains('host'), reason: key);
      expect(text, isNot(contains('Event Foxer')), reason: key);
    }
  });

  Widget sent(EventPackage? package) => BookingRequestSentView(
        selection: BookingSelection(venue: _venue, guests: 3, package: package),
        receipt: _receipt,
        onMessageOwner: () {},
        onBackHome: () {},
      );

  testWidgets('a venue request waits for the venue', (tester) async {
    await pumpFox(tester, sent(null));
    expect(find.text('Waiting for the venue to confirm.'), findsOneWidget);
    expect(
      find.text('The venue can accept or decline 3 guests.'),
      findsOneWidget,
    );
    expect(find.text('Message the venue'), findsOneWidget);
  });

  testWidgets('a package request waits for your host', (tester) async {
    await pumpFox(
      tester,
      sent(
        const EventPackage(
          id: 'p1',
          name: 'Golden Hour',
          estimatedTotal: 350,
          platformFeeAmount: 0,
          hostId: 'host1',
        ),
      ),
    );
    expect(find.text('Waiting for your host to confirm.'), findsOneWidget);
    expect(
      find.text('Your host can accept or decline 3 guests.'),
      findsOneWidget,
    );
    expect(find.text('Message your host'), findsOneWidget);
  });
}
