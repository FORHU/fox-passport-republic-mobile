import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/guests/guest.dart';
import 'package:flutter_template/shared/guests/guests_repository.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockVisibility extends Mock implements VisibilityRepository {}

class _MockGuests extends Mock implements GuestsRepository {}

class _MockApi extends Mock implements ApiService {}

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Sky Hall',
  city: 'Davao City',
  capacity: 4,
  price: 25000,
  billingRate: 'daily',
);

class _FakeBookings extends BookingRepository {
  _FakeBookings() : super(_MockApi(), StubPaymentGateway());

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
  Future<void> pay(BookingReceipt booking) async {}
}

void main() {
  late _MockVisibility visibility;
  late _MockGuests guests;

  setUpAll(() {
    registerFallbackValue(const EventVisibility());
    registerFallbackValue(<Guest>[]);
  });
  setUp(() {
    visibility = _MockVisibility();
    guests = _MockGuests();
    when(() => visibility.save(any(), any())).thenAnswer((_) async {});
    when(() => guests.addAll(any(), any())).thenAnswer((_) async {});
  });

  /// Opens the flow and goes to the guests step.
  Future<void> start(
    WidgetTester tester, {
    bool on = true,
    double width = 800,
    double text = 1,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          if (on) publicEventsEnabledProvider.overrideWithValue(true),
          bookingRepositoryProvider.overrideWithValue(_FakeBookings()),
          venueCancellationProvider.overrideWith((ref, venue) async => null),
          visibilityRepositoryProvider.overrideWithValue(visibility),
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

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> goPublic(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('who-public')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('who-name')), 'Rooftop night');
    await tester.enterText(find.byKey(const Key('who-about')), 'Songs');
    await tester.pump();
  }

  Future<void> addGuest(WidgetTester tester, String name) async {
    await tester.tap(find.byKey(const Key('booking-guest-list')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add a guest'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('guest-first-name')), name);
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

  testWidgets('with public events off, booking is as it was', (tester) async {
    await start(tester, on: false);
    expect(find.text('2 OF 3'), findsOneWidget);
    await tap(tester, 'Next');
    expect(find.text('3 OF 3'), findsOneWidget);
    expect(find.text('Who can come?'), findsNothing);
    expect(find.text('Who can come'), findsNothing);
    await tap(tester, 'Continue to payment');
    await tap(tester, 'Pay ₱105');
    expect(find.text("You're booked"), findsOneWidget);
    verifyNever(() => visibility.save(any(), any()));
  });

  testWidgets('asks who can come, private unless changed', (tester) async {
    await start(tester);
    expect(find.text('2 OF 4'), findsOneWidget);
    await tap(tester, 'Next');
    expect(find.text('Who can come?'), findsOneWidget);
    expect(find.text('3 OF 4'), findsOneWidget);
    expect(find.byKey(const Key('who-name')), findsNothing);

    await tap(tester, 'Next');
    expect(find.text('4 OF 4'), findsOneWidget);
    expect(find.text('Who can come'), findsOneWidget);
    expect(find.text('Private'), findsOneWidget);
    await tap(tester, 'Continue to payment');
    await tap(tester, 'Pay ₱105');
    verifyNever(() => visibility.save(any(), any()));
  });

  testWidgets('a public choice is saved once it is paid', (tester) async {
    await start(tester);
    await addGuest(tester, 'Jo');
    await tap(tester, 'Next');
    await goPublic(tester);
    // Every free place, less the one on the guest list.
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.byTooltip('Fewer open spots'));
    await tester.pumpAndSettle();
    await tap(tester, 'Next');
    expect(find.text('Public, 2 open spots'), findsOneWidget);
    verifyNever(() => visibility.save(any(), any()));

    await tap(tester, 'Continue to payment');
    await tap(tester, 'Pay ₱105');
    expect(find.text("You're booked"), findsOneWidget);
    verify(
      () => visibility.save(
        'b1',
        const EventVisibility(
          isPublic: true,
          name: 'Rooftop night',
          description: 'Songs',
          openSpots: 2,
        ),
      ),
    ).called(1);
    verify(() => guests.addAll('b1', any())).called(1);
  });

  testWidgets('a public event needs a name and a description', (tester) async {
    await start(tester);
    await tap(tester, 'Next');
    await tester.tap(find.byKey(const Key('who-public')));
    await tester.pumpAndSettle();
    await tap(tester, 'Next');
    expect(find.text('Who can come?'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('who-name')), 'Rooftop night');
    await tester.enterText(find.byKey(const Key('who-about')), 'Songs');
    await tester.pump();
    await tap(tester, 'Next');
    expect(find.text('Review'), findsOneWidget);
  });

  testWidgets('open spots stay within the places left', (tester) async {
    await start(tester);
    await tap(tester, 'Next');
    await goPublic(tester);
    final more = find.ancestor(
      of: find.byTooltip('More open spots'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(more).onPressed, isNull);
    await tap(tester, 'Next');
    expect(find.text('Public, 4 open spots'), findsOneWidget);

    // Fewer guests than the spots: says so, and won't go on.
    await tester.tap(find.text('Guests'));
    await tester.pumpAndSettle();
    await setGuests(tester, '2');
    await tap(tester, 'Next');
    expect(
      find.text(
        'Only 2 places are free. Lower the open spots, or book for more '
        'guests.',
      ),
      findsOneWidget,
    );
    await tap(tester, 'Next');
    expect(find.text('Review'), findsNothing);
    await tester.tap(find.byTooltip('Fewer open spots'));
    await tester.pumpAndSettle();
    await tap(tester, 'Next');
    expect(find.text('Review'), findsOneWidget);
  });

  testWidgets('a full guest list leaves nothing to open', (tester) async {
    await start(tester);
    await setGuests(tester, '1');
    await addGuest(tester, 'Jo');
    await tap(tester, 'Next');
    await goPublic(tester);
    expect(
      find.text(
        'Your guest list takes every place. Remove someone, or book for more '
        'guests.',
      ),
      findsOneWidget,
    );
    await tap(tester, 'Next');
    expect(find.text('Review'), findsNothing);
    await tester.tap(find.byKey(const Key('who-private')));
    await tester.pumpAndSettle();
    await tap(tester, 'Next');
    expect(find.text('Review'), findsOneWidget);
  });

  testWidgets('what was typed survives going back and to private', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Next');
    await goPublic(tester);
    await tester.tap(find.byKey(const Key('who-private')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('How many guests?'), findsOneWidget);
    await tap(tester, 'Next');
    await tester.tap(find.byKey(const Key('who-public')));
    await tester.pumpAndSettle();
    expect(find.text('Rooftop night'), findsOneWidget);
    await tap(tester, 'Next');
    await tap(tester, 'Who can come');
    expect(find.text('Who can come?'), findsOneWidget);
    expect(find.text('Songs'), findsOneWidget);
  });

  testWidgets('a failed save leaves the booking, and can be tried again', (
    tester,
  ) async {
    when(() => visibility.save(any(), any()))
        .thenThrow(const NetworkException());
    await start(tester);
    await tap(tester, 'Next');
    await goPublic(tester);
    await tap(tester, 'Next');
    await tap(tester, 'Continue to payment');
    await tap(tester, 'Pay ₱105');
    expect(find.text("You're booked"), findsOneWidget);
    const failed = "Your event is still private: we couldn't save who can come";
    expect(find.text(failed), findsOneWidget);
    when(() => visibility.save(any(), any())).thenAnswer((_) async {});
    await tap(tester, 'Try again');
    expect(find.text(failed), findsNothing);
  });

  testWidgets('fits a narrow phone with large text', (tester) async {
    await start(tester, width: 360, text: 1.6);
    // The calendar's legend, on the step before, overflows at this size.
    tester.takeException();
    await tap(tester, 'Next');
    await goPublic(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, 'Next');
    expect(find.text('Public, 4 open spots'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
