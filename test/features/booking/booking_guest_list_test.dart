import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/ticket_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'pay_steps.dart';

class _MockGuests extends Mock implements GuestsRepository {}

class _MockApi extends Mock implements ApiService {}

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Sky Hall',
  city: 'Davao City',
  capacity: 2,
  price: 25000,
  billingRate: 'daily',
);

/// Books without a server: in capacity it pays, over capacity it is a request.
class _FakeBookings extends BookingRepository {
  _FakeBookings({this.payError}) : super(_MockApi(), StubPaymentGateway());

  final Exception? payError;

  @override
  Future<Set<DateTime>> unavailableDates(
    CatalogItem venue, {
    required DateTime from,
    String? templateId,
  }) async =>
      {};

  @override
  Future<VenuePricing> price(BookingSelection s) async => VenuePricing(
        itemsTotal: 100,
        platformFeeAmount: 5,
        totalAmount: 105,
        needsApproval: s.isOverCapacity,
      );

  @override
  Future<BookingReceipt> create(BookingSelection s, VenuePricing p) async =>
      BookingReceipt(
        id: 'b1',
        reference: 'BKG-1',
        totalAmount: 105,
        currency: 'PHP',
        needsApproval: p.needsApproval,
      );

  @override
  Future<void> pay(
    BookingReceipt booking, {
    bool cardOnScreen = false,
    CardChoice card = const NewCard(),
  }) async {
    if (payError != null) throw payError!;
  }
}

const _jo = Guest(firstName: 'Jo', lastName: 'Reyes');

void main() {
  late _MockGuests guests;

  setUpAll(() => registerFallbackValue(<Guest>[]));
  setUp(() {
    guests = _MockGuests();
    when(() => guests.addAll(any(), any())).thenAnswer((_) async {});
  });

  Future<void> start(WidgetTester tester, {Exception? payError}) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          bookingRepositoryProvider
              .overrideWithValue(_FakeBookings(payError: payError)),
          venueCancellationProvider.overrideWith((ref, venue) async => null),
          guestsRepositoryProvider.overrideWithValue(guests),
          currentUserIdProvider.overrideWithValue('me'),
          displayCurrencyProvider.overrideWithValue('PHP'),
          fxRatesProvider.overrideWith((ref) async => null),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BookingFlowPage(venue: _venue),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  Future<void> addJo(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('booking-guest-list')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add a guest'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('guest-first-name')), 'Jo');
    await tester.enterText(find.byKey(const Key('guest-last-name')), 'Reyes');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Add a guest'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  Future<void> setGuests(WidgetTester tester, String count) async {
    await tester.enterText(find.byKey(const ValueKey('guest-count')), count);
    await tester.pump();
  }

  Future<void> tapAndSettle(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('guests picked while booking are saved once it is paid', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Optional. You can do this later.'), findsOneWidget);
    await addJo(tester);
    expect(find.text('1 guest added'), findsOneWidget);
    verifyNever(() => guests.addAll(any(), any()));

    await tapAndSettle(tester, 'Next');
    await tapAndSettle(tester, 'Continue to payment');
    await payThrough(tester);
    expect(find.text("You're booked"), findsOneWidget);
    verify(() => guests.addAll('b1', [_jo])).called(1);
    expect(find.textContaining('saved yet'), findsNothing);
  });

  testWidgets('a request saves its guest list too', (tester) async {
    await start(tester);
    await setGuests(tester, '5');
    await addJo(tester);
    await tapAndSettle(tester, 'Next');
    await tapAndSettle(tester, 'Request to book');
    expect(find.text('Request sent'), findsOneWidget);
    verify(() => guests.addAll('b1', [_jo])).called(1);
  });

  testWidgets('nothing is saved when the payment is cancelled', (tester) async {
    await start(tester, payError: const PaymentCancelled());
    await addJo(tester);
    await tapAndSettle(tester, 'Next');
    await tapAndSettle(tester, 'Continue to payment');
    await payThrough(tester);
    verifyNever(() => guests.addAll(any(), any()));
  });

  testWidgets('a failed save leaves the booking, and can be tried again', (
    tester,
  ) async {
    when(() => guests.addAll(any(), any())).thenThrow(const NetworkException());
    await start(tester);
    await addJo(tester);
    await tapAndSettle(tester, 'Next');
    await tapAndSettle(tester, 'Continue to payment');
    await payThrough(tester);
    expect(find.text("You're booked"), findsOneWidget);
    expect(find.text("1 guest isn't saved yet"), findsOneWidget);

    when(() => guests.addAll('b1', [_jo], retry: true))
        .thenAnswer((_) async {});
    await tapAndSettle(tester, 'Try again');
    expect(find.text("1 guest isn't saved yet"), findsNothing);
  });

  testWidgets('the list can’t be longer than the guests booked', (
    tester,
  ) async {
    await start(tester);
    await addJo(tester);
    await addJo(tester);
    expect(find.text('2 guests added'), findsOneWidget);
    await setGuests(tester, '1');
    expect(
      find.text(
        'Your guest list has 2 people. Remove some, or book for more guests.',
      ),
      findsOneWidget,
    );
    await tapAndSettle(tester, 'Next');
    expect(find.text('Review'), findsNothing);

    await setGuests(tester, '2');
    await tapAndSettle(tester, 'Next');
    expect(find.text('Review'), findsOneWidget);
  });

  group('on a ticket', () {
    Future<void> show(
      WidgetTester tester,
      String status, {
      Duration startsIn = const Duration(days: 5),
    }) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            guestsRepositoryProvider.overrideWithValue(guests),
            currentUserIdProvider.overrideWithValue('me'),
            displayCurrencyProvider.overrideWithValue('PHP'),
            fxRatesProvider.overrideWith((ref) async => null),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: TicketCard(
                  ticket: Ticket(
                    id: 'b1',
                    eventName: 'Sky Hall',
                    startAt: DateTime.now().add(startsIn),
                    endAt:
                        DateTime.now().add(startsIn + const Duration(hours: 5)),
                    status: status,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('opens the list of a live booking', (tester) async {
      when(() => guests.fetch('b1')).thenAnswer(
        (_) async =>
            const BookingGuests(guests: [_jo], capacity: 2, isMine: true),
      );
      for (final status in ['pending', 'confirmed']) {
        await show(tester, status);
        expect(find.text('Invite a friend'), findsOneWidget);
      }
      await tester.tap(find.text('Invite a friend'));
      await tester.pumpAndSettle();
      expect(find.text('Jo Reyes'), findsOneWidget);
    });

    testWidgets('is not on a cancelled or past booking', (tester) async {
      await show(tester, 'cancelled');
      expect(find.text('Invite a friend'), findsNothing);
      await show(tester, 'confirmed', startsIn: const Duration(days: -3));
      expect(find.text('Invite a friend'), findsNothing);
    });
  });
}
