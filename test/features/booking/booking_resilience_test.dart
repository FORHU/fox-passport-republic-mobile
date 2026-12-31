import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/features/booking/presentation/pages/item_booking_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/location/address_locator.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Booking stays in hand when the network misbehaves: a price that could not
/// load can be asked for again, and the page cannot be left while a payment
/// is going through.
class _MockApi extends Mock implements ApiService {}

const _down = ServerException("We couldn't reach the server.");

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Sky Hall',
  capacity: 200,
  price: 25000,
  billingRate: 'daily',
);

/// A venue whose first [failures] price requests and first [daysFailures]
/// booked-day requests fail, and whose payment waits until [payment] is
/// completed.
class _VenueRepo extends BookingRepository {
  _VenueRepo({this.failures = 0, this.daysFailures = 0})
      : super(_MockApi(), StubPaymentGateway());

  int failures;
  int daysFailures;
  int priceCalls = 0;
  int daysCalls = 0;
  final payment = Completer<void>();

  @override
  Future<Set<DateTime>> unavailableDates(
    CatalogItem venue, {
    required DateTime from,
    String? templateId,
  }) async {
    daysCalls++;
    if (daysFailures > 0) {
      daysFailures--;
      throw _down;
    }
    return {};
  }

  @override
  Future<VenuePricing> price(BookingSelection s) async {
    priceCalls++;
    if (failures > 0) {
      failures--;
      throw _down;
    }
    return const VenuePricing(
      itemsTotal: 25000,
      platformFeeAmount: 1250,
      totalAmount: 26250,
    );
  }

  @override
  Future<BookingReceipt> create(BookingSelection s, VenuePricing p) async =>
      BookingReceipt(
        id: 'b1',
        reference: 'T1',
        totalAmount: p.totalAmount,
        currency: 'PHP',
        needsApproval: false,
      );

  @override
  Future<void> pay(
    BookingReceipt booking, {
    bool cardOnScreen = false,
    CardChoice card = const NewCard(),
  }) =>
      payment.future;
}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

/// Pays only once [payment] is completed.
class _SlowGateway implements PaymentGateway {
  final payment = Completer<String>();

  @override
  Future<String> pay({
    required String? clientSecret,
    required num amount,
    required String currency,
  }) =>
      payment.future;
}

/// Sample gear, whose first [failures] price requests and first
/// [daysFailures] booked-day requests fail.
class _ItemRepo extends ItemBookingRepository {
  _ItemRepo(
    PaymentGateway gateway, {
    this.failures = 0,
    this.daysFailures = 0,
  }) : super(_MockApi(), gateway);

  int failures;
  int daysFailures;
  int daysCalls = 0;

  @override
  Future<Set<DateTime>> blockedDays(
    CatalogItem item, {
    String location = '',
  }) async {
    daysCalls++;
    if (daysFailures > 0) {
      daysFailures--;
      throw _down;
    }
    return {};
  }

  @override
  Future<VenuePricing> price(ItemBookingRequest r) async {
    if (failures > 0) {
      failures--;
      throw _down;
    }
    return super.price(r);
  }
}

class _Here implements AddressLocator {
  @override
  Future<AddressLookup> current() async =>
      const AddressLookup(LocateOutcome.failed);
}

const _gear = CatalogItem(
  id: 'sample-gear',
  kind: CatalogKind.gear,
  title: 'Sample speaker',
  price: 500,
  billingRate: 'daily',
  isSample: true,
);

void _bigScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openVenue(WidgetTester tester, _VenueRepo repo) async {
  await _pumpVenue(tester, repo);
  // Next month: every day in it is still ahead, whatever today is.
  await tester.tap(find.byIcon(Icons.chevron_right_rounded));
  await tester.pumpAndSettle();
  await tester.tap(find.text('20').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
}

Future<void> _pumpVenue(WidgetTester tester, _VenueRepo repo) async {
  _bigScreen(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        bookingRepositoryProvider.overrideWithValue(repo),
        // No policy on this venue; Pay waits for it to load (mobile#829).
        venueCancellationProvider.overrideWith((ref, venue) async => null),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BookingFlowPage(venue: _venue),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openGear(WidgetTester tester, _ItemRepo repo) async {
  await _pumpGear(tester, repo);
  await tester.tap(find.byTooltip('Next month'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('28').first);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
  await tester.pumpAndSettle();
}

Future<void> _pumpGear(WidgetTester tester, _ItemRepo repo) async {
  _bigScreen(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        itemBookingRepositoryProvider.overrideWithValue(repo),
        authControllerProvider.overrideWith(_Session.new),
        addressLocatorProvider.overrideWithValue(_Here()),
        upcomingTicketsProvider.overrideWith((ref) async => const <Ticket>[]),
        myPlacesProvider.overrideWith((ref) async => const <MyPlace>[]),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ItemBookingPage(item: _gear),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

VoidCallback? _onPressed(WidgetTester tester, String label) => tester
    .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, label))
    .onPressed;

Future<void> _agree(WidgetTester tester) async {
  final terms = find.byKey(const ValueKey('pay-terms'));
  await tester.ensureVisible(terms);
  await tester.tap(terms);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => AppConfig.instance = const AppConfig.prod());

  group('a venue', () {
    testWidgets('a price that failed to load can be asked for again', (
      tester,
    ) async {
      final repo = _VenueRepo(failures: 1);
      await _openVenue(tester, repo);

      expect(find.text('Review'), findsOneWidget);
      expect(find.text("We couldn't reach the server."), findsOneWidget);
      final retry = find.byKey(const Key('booking-price-retry'));
      expect(retry, findsOneWidget);
      // Nothing to pay without a price.
      expect(_onPressed(tester, 'Continue to payment'), isNull);

      await tester.tap(retry);
      await tester.pumpAndSettle();

      expect(repo.priceCalls, 2);
      expect(retry, findsNothing);
      expect(find.text('₱26,250'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cannot be left while the payment is going through', (
      tester,
    ) async {
      final repo = _VenueRepo();
      await _openVenue(tester, repo);
      await tester.tap(find.text('Continue to payment'));
      await tester.pumpAndSettle();
      await _agree(tester);
      await tester.tap(find.textContaining('Pay ₱'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pay-confirm')));
      // The payment is pending: the button spins, so no pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final back = find.widgetWithIcon(IconButton, Icons.arrow_back_rounded);
      expect(tester.widget<IconButton>(back).onPressed, isNull);
      // The phone's own back does nothing either.
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pump();
      expect(find.text('Secured by Stripe'), findsOneWidget);
      expect(find.text('Review'), findsNothing);

      // Once it fails, back works again.
      repo.payment.completeError(const PaymentsUnavailable());
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(back).onPressed, isNotNull);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Review'), findsOneWidget);
    });
  });

  group('gear', () {
    testWidgets('a price that failed to load can be asked for again', (
      tester,
    ) async {
      await _openGear(tester, _ItemRepo(_SlowGateway(), failures: 1));

      expect(find.text('Review'), findsOneWidget);
      final retry = find.byKey(const Key('item-book-price-retry'));
      expect(retry, findsOneWidget);
      expect(_onPressed(tester, 'Continue to payment'), isNull);

      await tester.tap(retry);
      await tester.pumpAndSettle();

      expect(retry, findsNothing);
      expect(_onPressed(tester, 'Continue to payment'), isNotNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cannot be left while the payment is going through', (
      tester,
    ) async {
      final gateway = _SlowGateway();
      await _openGear(tester, _ItemRepo(gateway));
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Continue to payment'),
      );
      await tester.pumpAndSettle();
      await _agree(tester);
      await tester.tap(find.textContaining('Pay ₱').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final back = find.widgetWithIcon(IconButton, Icons.arrow_back_rounded);
      expect(tester.widget<IconButton>(back).onPressed, isNull);
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pump();
      expect(find.text('Secured by Stripe'), findsOneWidget);

      gateway.payment.completeError(const PaymentCancelled());
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(back).onPressed, isNotNull);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Review'), findsOneWidget);
    });
  });

  group('booked days that failed to load', () {
    const failed = Key('booked-days-failed');
    const retry = Key('booked-days-retry');

    testWidgets('say so on a venue, and can be asked for again', (
      tester,
    ) async {
      final repo = _VenueRepo(daysFailures: 1);
      await _pumpVenue(tester, repo);

      expect(find.byKey(failed), findsOneWidget);
      expect(
        find.text("We couldn't check which days are booked."),
        findsOneWidget,
      );

      await tester.tap(find.byKey(retry));
      await tester.pumpAndSettle();

      expect(repo.daysCalls, 2);
      expect(find.byKey(failed), findsNothing);
    });

    testWidgets('say so for gear, and can be asked for again', (
      tester,
    ) async {
      final repo = _ItemRepo(_SlowGateway(), daysFailures: 1);
      await _pumpGear(tester, repo);

      expect(find.byKey(failed), findsOneWidget);

      await tester.tap(find.byKey(retry));
      await tester.pumpAndSettle();

      expect(repo.daysCalls, 2);
      expect(find.byKey(failed), findsNothing);
    });

    testWidgets('are not mentioned when they load', (tester) async {
      await _pumpVenue(tester, _VenueRepo());
      expect(find.byKey(failed), findsNothing);
    });
  });
}
