import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/visibility/event_visibility.dart';
import 'package:flutter_template/shared/visibility/visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'pay_steps.dart';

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

  /// How many times a booking was paid.
  int paid = 0;

  @override
  Future<void> pay(
    BookingReceipt booking, {
    bool cardOnScreen = false,
    CardChoice card = const NewCard(),
  }) async =>
      paid++;
}

void main() {
  late _MockVisibility visibility;
  late _MockGuests guests;
  late _FakeBookings bookings;

  setUpAll(() {
    registerFallbackValue(const EventVisibility());
    registerFallbackValue(<Guest>[]);
  });
  setUp(() {
    visibility = _MockVisibility();
    guests = _MockGuests();
    bookings = _FakeBookings();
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
          bookingRepositoryProvider.overrideWithValue(bookings),
          venueCancellationProvider.overrideWith((ref, venue) async => null),
          visibilityRepositoryProvider.overrideWithValue(visibility),
          guestsRepositoryProvider.overrideWithValue(guests),
          currentUserIdProvider.overrideWithValue('me'),
          displayCurrencyProvider.overrideWithValue('PHP'),
          fxRatesProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => const BookingFlowPage(venue: _venue),
              ),
              // A public booking asks the owner first (mobile#571).
              GoRoute(
                path: '/public-agreement/:id',
                builder: (_, state) =>
                    Text('agreement ${state.pathParameters['id']}'),
              ),
            ],
          ),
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
    await payThrough(tester);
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
    await payThrough(tester);
    verifyNever(() => visibility.save(any(), any()));
  });

  testWidgets('a public choice asks the owner first and pays nothing yet', (
    tester,
  ) async {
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

    expect(find.text('Continue to payment'), findsNothing);
    await tap(tester, 'Send request');
    // On to where the agreement stands; nothing is paid before it.
    expect(find.text('agreement b1'), findsOneWidget);
    expect(bookings.paid, 0);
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

  testWidgets('a request that fails to send can be sent again', (
    tester,
  ) async {
    when(() => visibility.save(any(), any()))
        .thenThrow(const NetworkException());
    await start(tester);
    await tap(tester, 'Next');
    await goPublic(tester);
    await tap(tester, 'Next');
    await tester.tap(find.text('Send request'));
    await tester.pump();
    expect(
      find.text("We couldn't send your request. Try again."),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(bookings.paid, 0);

    when(() => visibility.save(any(), any())).thenAnswer((_) async {});
    await tap(tester, 'Send request');
    expect(find.text('agreement b1'), findsOneWidget);
    expect(bookings.paid, 0);
  });

  testWidgets('a private booking still pays straight away', (tester) async {
    await start(tester);
    await tap(tester, 'Next');
    await tap(tester, 'Next');
    await tap(tester, 'Continue to payment');
    await payThrough(tester);
    expect(find.byKey(const ValueKey('pay-success')), findsNothing);
    expect(find.text("You're booked"), findsOneWidget);
    expect(bookings.paid, 1);
    verifyNever(() => visibility.save(any(), any()));
  });

  testWidgets('a paid booking says so before its page', (tester) async {
    await start(tester);
    await tap(tester, 'Next');
    await tap(tester, 'Next');
    await tap(tester, 'Continue to payment');
    await tester.ensureVisible(find.byKey(const ValueKey('pay-terms')));
    await tester.tap(find.byKey(const ValueKey('pay-terms')));
    await tester.pumpAndSettle();
    await tap(tester, 'Pay ₱105');
    await tester.tap(find.byKey(const ValueKey('pay-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Payment successful'), findsOneWidget);
    expect(find.textContaining('₱105 paid for'), findsOneWidget);
    await tester.tap(find.text('See my booking'));
    await tester.pumpAndSettle();
    expect(find.text('Payment successful'), findsNothing);
    expect(find.text("You're booked"), findsOneWidget);
    expect(bookings.paid, 1);
  });

  testWidgets('paying taps the phone once, the shortest tap (mobile#782)', (
    tester,
  ) async {
    final taps = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        taps.add('${call.arguments}');
      }
      return null;
    });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await start(tester);
    await tap(tester, 'Next');
    await tap(tester, 'Next');
    await tap(tester, 'Continue to payment');
    await tester.ensureVisible(find.byKey(const ValueKey('pay-terms')));
    await tester.tap(find.byKey(const ValueKey('pay-terms')));
    await tester.pumpAndSettle();
    await tap(tester, 'Pay ₱105');
    await tester.tap(find.byKey(const ValueKey('pay-confirm')));
    await tester.pumpAndSettle();
    expect(taps, ['HapticFeedbackType.selectionClick']);

    // "You're booked" after the dialog draws its check without a second tap.
    await tester.tap(find.text('See my booking'));
    await tester.pumpAndSettle();
    expect(find.text("You're booked"), findsOneWidget);
    expect(taps, ['HapticFeedbackType.selectionClick']);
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
