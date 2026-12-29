import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/presentation/pages/item_booking_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/location/address_locator.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/payments/payment_gateway.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

class _Guest extends AuthController {
  @override
  AuthState build() => const AuthState();
}

/// Pays at once, and counts the payments.
class _Gateway implements PaymentGateway {
  int paid = 0;

  @override
  Future<String> pay({
    required String? clientSecret,
    required num amount,
    required String currency,
  }) async {
    paid++;
    return 'pi_test';
  }
}

const _gear = CatalogItem(
  id: 'sample-gear',
  kind: CatalogKind.gear,
  title: 'Sample speaker',
  price: 500,
  billingRate: 'daily',
  isSample: true,
);
const _service = CatalogItem(
  id: 'sample-svc',
  kind: CatalogKind.services,
  title: 'Sample DJ set',
  price: 6000,
  category: 'photography',
  host: 'Derek Perez',
  isSample: true,
);

/// Answers "where am I" with a fixed result.
class _Here implements AddressLocator {
  _Here(this.result);

  final AddressLookup result;

  @override
  Future<AddressLookup> current() async => result;
}

const _sessionRoad = AddressLookup(
  LocateOutcome.ok,
  DeviceAddress(
    street: '12 Session Road',
    barangay: 'Kayang-Hilltop',
    city: 'Baguio City',
    province: 'Benguet',
    postalCode: '2600',
  ),
);

void main() {
  late _Gateway gateway;

  setUp(() {
    AppConfig.instance = const AppConfig.prod();
    gateway = _Gateway();
  });

  Future<void> open(
    WidgetTester tester,
    CatalogItem item, {
    bool signedIn = true,
    ThemeData? theme,
    AddressLookup here = _sessionRoad,
    List<Ticket> tickets = const [],
    List<MyPlace> places = const [],
    Future<CancellationTerms?> Function()? policy,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemBookingRepositoryProvider.overrideWithValue(
            ItemBookingRepository(_MockApi(), gateway),
          ),
          authControllerProvider.overrideWith(
            signedIn ? _Session.new : _Guest.new,
          ),
          addressLocatorProvider.overrideWithValue(_Here(here)),
          upcomingTicketsProvider.overrideWith((ref) async => tickets),
          myPlacesProvider.overrideWith((ref) async => places),
          if (policy != null)
            itemCancellationProvider.overrideWith((ref, _) => policy()),
        ],
        child: MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemBookingPage(item: item),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pickDay(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('28').first);
    await tester.pumpAndSettle();
  }

  Future<void> pickPlace(WidgetTester tester, String label) async {
    await tester.tap(find.byKey(const Key('item-book-place')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Finder bar(String label) => find.widgetWithText(ElevatedButton, label);

  Future<void> tapBar(WidgetTester tester, String label) async {
    await tester.tap(bar(label));
    await tester.pumpAndSettle();
  }

  String counter(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('item-book-counter'))).data!;

  testWidgets('gear is booked in three counted steps, then Pay', (
    tester,
  ) async {
    await open(tester, _gear);

    expect(counter(tester), '1 OF 3');
    expect(find.text('When is it?'), findsOneWidget);
    // Next waits for a day.
    expect(tester.widget<ElevatedButton>(bar('Next')).onPressed, isNull);

    await pickDay(tester);
    await tapBar(tester, 'Next');
    expect(counter(tester), '2 OF 3');
    expect(find.text('The details'), findsOneWidget);
    expect(find.text('Anything the Provider should know?'), findsOneWidget);

    await tapBar(tester, 'Next');
    expect(counter(tester), '3 OF 3');
    expect(find.text('Review'), findsOneWidget);
    expect(find.text('Pick up'), findsOneWidget);

    await tapBar(tester, 'Continue to payment');
    expect(find.byKey(const Key('item-book-counter')), findsNothing);
    expect(find.text('Secured by Stripe'), findsOneWidget);
    expect(find.text('See the breakdown'), findsOneWidget);
  });

  testWidgets('like an event, a first and a last day count every day between',
      (tester) async {
    await open(tester, _gear);
    String summary() =>
        tester.widget<Text>(find.byKey(const Key('item-book-summary'))).data!;

    // No separate day counter under the calendar.
    expect(find.text('How many days?'), findsNothing);

    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10').first);
    await tester.pumpAndSettle();
    expect(summary(), endsWith('1 day'));

    await tester.tap(find.text('14').first);
    await tester.pumpAndSettle();
    expect(summary(), endsWith('5 days'));
    expect(summary(), contains('–'));

    // A third tap starts again from that day.
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();
    expect(summary(), endsWith('1 day'));

    // A day before the first one starts again from there too.
    await tester.tap(find.text('12').first);
    await tester.pumpAndSettle();
    expect(summary(), endsWith('1 day'));
    await tester.tap(find.text('13').first);
    await tester.pumpAndSettle();
    expect(summary(), endsWith('2 days'));
  });

  group('what is missing is shown at the field (mobile#790)', () {
    String? errorOf(WidgetTester tester, String key) {
      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(TextField),
          matchRoot: true,
        ),
      );
      return field.decoration?.errorText;
    }

    testWidgets('a service: no place, then no street or city', (
      tester,
    ) async {
      await open(tester, _service);
      await pickDay(tester);
      await tapBar(tester, 'Next');
      // Nothing is marked before Next.
      expect(find.text('Choose where the event is'), findsNothing);

      await tapBar(tester, 'Next');
      expect(find.text('Choose where the event is'), findsOneWidget);
      // The message at the top stays.
      expect(find.text('Add where the event is.'), findsOneWidget);

      await pickPlace(tester, 'Somewhere else…');
      expect(find.text('Choose where the event is'), findsNothing);
      expect(errorOf(tester, 'item-book-street'), 'Add the street');
      expect(errorOf(tester, 'item-book-city'), 'Add the city');

      await tester.enterText(
        find.byKey(const Key('item-book-street')),
        '3 Upper Session Road',
      );
      await tester.pump();
      expect(errorOf(tester, 'item-book-street'), isNull);
      expect(errorOf(tester, 'item-book-city'), 'Add the city');
    });

    testWidgets('gear delivery marks the street and city', (tester) async {
      await open(tester, _gear);
      await pickDay(tester);
      await tapBar(tester, 'Next');
      await tester.tap(find.text('Delivery'));
      await tester.pumpAndSettle();
      expect(errorOf(tester, 'item-book-street'), isNull);

      await tapBar(tester, 'Next');
      expect(errorOf(tester, 'item-book-street'), 'Add the street');
      expect(errorOf(tester, 'item-book-city'), 'Add the city');
      // Barangay is not needed, so it is never marked.
      expect(errorOf(tester, 'item-book-barangay'), isNull);
    });

    testWidgets("the address boxes take the theme's rounded field", (
      tester,
    ) async {
      await open(tester, _gear);
      await pickDay(tester);
      await tapBar(tester, 'Next');
      await tester.tap(find.text('Delivery'));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('item-book-street')),
      );
      expect(field.decoration?.border, isNull);
    });
  });

  group('the delivery address', () {
    Future<void> toDelivery(WidgetTester tester, {AddressLookup? here}) async {
      await open(tester, _gear, here: here ?? _sessionRoad);
      await pickDay(tester);
      await tapBar(tester, 'Next');
      await tester.tap(find.text('Delivery'));
      await tester.pumpAndSettle();
    }

    testWidgets('has a box for each part, and needs the street and city', (
      tester,
    ) async {
      await toDelivery(tester);

      for (final label in [
        'House/Unit & Street',
        'Barangay',
        'City/Municipality',
        'ZIP code',
        'Province',
      ]) {
        expect(find.widgetWithText(TextField, label), findsOneWidget);
      }

      await tapBar(tester, 'Next');
      expect(counter(tester), '2 OF 3');
      expect(
        find.text('Add the street and city for delivery.'),
        findsOneWidget,
      );
    });

    testWidgets('the phone fills it in, and Review shows it whole', (
      tester,
    ) async {
      await toDelivery(tester);

      await tester.tap(find.byKey(const Key('item-book-use-location')));
      await tester.pumpAndSettle();

      String box(String key) =>
          tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
      expect(box('item-book-street'), '12 Session Road');
      expect(box('item-book-barangay'), 'Kayang-Hilltop');
      expect(box('item-book-city'), 'Baguio City');
      expect(box('item-book-zip'), '2600');
      expect(box('item-book-province'), 'Benguet');

      await tapBar(tester, 'Next');
      expect(counter(tester), '3 OF 3');
      expect(
        find.text(
          'Delivery · 12 Session Road, Kayang-Hilltop, Baguio City, '
          'Benguet 2600',
        ),
        findsOneWidget,
      );
    });

    String box(WidgetTester tester, String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

    testWidgets('in Metro Manila the province box says Metro Manila', (
      tester,
    ) async {
      await toDelivery(
        tester,
        here: const AddressLookup(
          LocateOutcome.ok,
          DeviceAddress(
            street: '6750 Ayala Avenue',
            barangay: 'San Lorenzo',
            city: 'Makati City',
            province: 'Metro Manila',
            postalCode: '1226',
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('item-book-use-location')));
      await tester.pumpAndSettle();
      expect(box(tester, 'item-book-province'), 'Metro Manila');

      await tapBar(tester, 'Next');
      expect(
        find.text(
          'Delivery · 6750 Ayala Avenue, San Lorenzo, Makati City, '
          'Metro Manila 1226',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a reading with no province leaves the typed one alone', (
      tester,
    ) async {
      await toDelivery(
        tester,
        here: const AddressLookup(
          LocateOutcome.ok,
          DeviceAddress(street: '5 Rizal Street', city: 'Tabaco'),
        ),
      );
      await tester.enterText(
        find.byKey(const Key('item-book-province')),
        'Albay',
      );
      await tester.tap(find.byKey(const Key('item-book-use-location')));
      await tester.pumpAndSettle();

      expect(box(tester, 'item-book-street'), '5 Rizal Street');
      expect(box(tester, 'item-book-city'), 'Tabaco');
      expect(box(tester, 'item-book-province'), 'Albay');
    });

    testWidgets('a typed address, then an edit, is what Review shows', (
      tester,
    ) async {
      await toDelivery(tester);
      await tester.tap(find.byKey(const Key('item-book-use-location')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('item-book-street')),
        '14 Legarda Road',
      );
      await tester.enterText(find.byKey(const Key('item-book-barangay')), '');

      await tapBar(tester, 'Next');
      expect(
        find.text('Delivery · 14 Legarda Road, Baguio City, Benguet 2600'),
        findsOneWidget,
      );
    });

    testWidgets('typed by hand, without the phone, it is used as typed', (
      tester,
    ) async {
      await toDelivery(
        tester,
        here: const AddressLookup(LocateOutcome.failed),
      );
      for (final (key, value) in [
        ('item-book-street', '3 Mabini Street'),
        ('item-book-city', 'Legazpi City'),
        ('item-book-province', 'Albay'),
      ]) {
        await tester.enterText(find.byKey(Key(key)), value);
      }

      await tapBar(tester, 'Next');
      expect(
        find.text('Delivery · 3 Mabini Street, Legazpi City, Albay'),
        findsOneWidget,
      );
    });

    testWidgets('without permission it says so and leaves the boxes', (
      tester,
    ) async {
      await toDelivery(
        tester,
        here: const AddressLookup(LocateOutcome.denied),
      );
      await tester.enterText(
        find.byKey(const Key('item-book-street')),
        '5 Legarda Road',
      );

      await tester.tap(find.byKey(const Key('item-book-use-location')));
      await tester.pumpAndSettle();

      expect(find.textContaining('location'), findsWidgets);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('item-book-street')))
            .controller!
            .text,
        '5 Legarda Road',
      );
    });
  });

  testWidgets('Back goes one step back, and the first step closes', (
    tester,
  ) async {
    await open(tester, _gear);
    expect(find.byTooltip('Close'), findsOneWidget);

    await pickDay(tester);
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Next');
    expect(counter(tester), '3 OF 3');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(counter(tester), '2 OF 3');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(counter(tester), '1 OF 3');
    expect(find.byTooltip('Close'), findsOneWidget);
  });

  testWidgets('a service needs where it is before Review', (tester) async {
    await open(tester, _service);
    // Who it is booked from, by name.
    expect(find.text('DEREK PEREZ · PHOTOS'), findsOneWidget);
    await pickDay(tester);
    await tapBar(tester, 'Next');

    await tapBar(tester, 'Next');
    expect(find.text('Add where the event is.'), findsOneWidget);
    expect(counter(tester), '2 OF 3');

    await pickPlace(tester, 'Somewhere else…');
    await tester.enterText(
      find.byKey(const Key('item-book-venue-name')),
      'Pines Hall',
    );
    await tester.enterText(find.byKey(const Key('item-book-city')), 'Baguio');
    await tapBar(tester, 'Next');
    // A city alone is not enough to find the event.
    expect(find.text('Add the street and city of the event.'), findsOneWidget);
    expect(counter(tester), '2 OF 3');

    await tester.enterText(
      find.byKey(const Key('item-book-street')),
      '3 Upper Session Road',
    );
    await tapBar(tester, 'Next');
    expect(counter(tester), '3 OF 3');
    expect(
      find.text('Pines Hall, 3 Upper Session Road, Baguio'),
      findsOneWidget,
    );
  });

  group('where the event is (mobile#787)', () {
    final now = DateTime.now();
    // The day [pickDay] chooses: the 28th of next month.
    final day = DateTime(now.year, now.month + 1, 28, 15);
    Ticket booking(
      String id,
      DateTime start, {
      String status = 'confirmed',
      String venue = 'The Glass Garden',
    }) =>
        Ticket(
          id: id,
          eventName: 'Ana and Ben',
          startAt: start,
          endAt: start.add(const Duration(hours: 6)),
          status: status,
          city: 'Tagaytay',
          venueName: venue,
          venueAddress: '1 Ridge Road, Tagaytay',
        );
    const lola = MyPlace(
      id: 'p1',
      name: "Lola's house",
      city: 'Silang',
      addressLine: '5 Acacia Street',
    );

    Future<void> toDetails(WidgetTester tester) async {
      await pickDay(tester);
      await tapBar(tester, 'Next');
    }

    testWidgets(
        'lists the bookings on those days, the places, and somewhere '
        'else', (tester) async {
      await open(
        tester,
        _service,
        tickets: [
          booking('b1', day),
          booking('b2', day, venue: 'Sky Hall'),
          // Another day, and a cancelled one: not offered.
          booking('b3', day.add(const Duration(days: 9)), venue: 'Far Hall'),
          booking('b4', day, status: 'cancelled', venue: 'Gone Hall'),
        ],
        places: const [lola],
      );
      await toDetails(tester);
      // Two bookings on that day: nothing is chosen for the person.
      expect(find.text('Choose where it is'), findsOneWidget);

      await tester.tap(find.byKey(const Key('item-book-place')));
      await tester.pumpAndSettle();
      expect(find.text('YOUR BOOKINGS'), findsOneWidget);
      expect(find.text('The Glass Garden'), findsWidgets);
      expect(find.text('Sky Hall'), findsWidgets);
      expect(find.text('Far Hall'), findsNothing);
      expect(find.text('Gone Hall'), findsNothing);
      expect(find.text('YOUR PLACES'), findsOneWidget);
      expect(find.text('5 Acacia Street, Silang'), findsWidgets);
      expect(find.text('Somewhere else…'), findsWidgets);

      await tester.tap(find.text("Lola's house").last);
      await tester.pumpAndSettle();
      // No address boxes for a saved Place.
      expect(find.byKey(const Key('item-book-street')), findsNothing);
      await tapBar(tester, 'Next');
      expect(counter(tester), '3 OF 3');
      expect(
        find.text("Lola's house, 5 Acacia Street, Silang"),
        findsOneWidget,
      );
    });

    testWidgets('the one booking on those days is chosen', (tester) async {
      await open(tester, _service, tickets: [booking('b1', day)]);
      await toDetails(tester);
      expect(find.text('The Glass Garden'), findsOneWidget);

      await tapBar(tester, 'Next');
      expect(counter(tester), '3 OF 3');
      expect(
        find.text('The Glass Garden, 1 Ridge Road, Tagaytay'),
        findsOneWidget,
      );
    });

    testWidgets('somewhere else fills from where the phone is', (
      tester,
    ) async {
      await open(tester, _service);
      await toDetails(tester);
      await pickPlace(tester, 'Somewhere else…');
      await tester.tap(find.byKey(const Key('item-book-use-location')));
      await tester.pumpAndSettle();
      await tapBar(tester, 'Next');
      expect(counter(tester), '3 OF 3');
      expect(
        find.text(
          '12 Session Road, Kayang-Hilltop, Baguio City, Benguet 2600',
        ),
        findsOneWidget,
      );
    });

    testWidgets('gear has no place to choose', (tester) async {
      await open(tester, _gear, tickets: [booking('b1', day)]);
      await toDetails(tester);
      expect(find.byKey(const Key('item-book-place')), findsNothing);
    });
  });

  testWidgets('a Review line goes back to the step that changes it', (
    tester,
  ) async {
    await open(tester, _gear);
    await pickDay(tester);
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Next');

    await tester.tap(find.text('When'));
    await tester.pumpAndSettle();
    expect(counter(tester), '1 OF 3');
  });

  testWidgets('signed out, Review asks to sign in instead of opening Pay', (
    tester,
  ) async {
    await open(tester, _gear, signedIn: false);
    await pickDay(tester);
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Next');

    await tapBar(tester, 'Continue to payment');
    expect(find.text('Sign in to book.'), findsOneWidget);
    expect(find.text('Secured by Stripe'), findsNothing);
  });

  testWidgets('Pay waits for the terms, then shows You are booked', (
    tester,
  ) async {
    await open(tester, _gear);
    await pickDay(tester);
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Continue to payment');

    final pay = find.byWidgetPredicate(
      (w) =>
          w is ElevatedButton &&
          w.child is Text &&
          (w.child! as Text).data!.startsWith('Pay '),
    );
    expect(tester.widget<ElevatedButton>(pay).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('pay-terms')));
    await tester.pumpAndSettle();
    await tester.tap(pay);
    await tester.pumpAndSettle();

    expect(gateway.paid, 1);
    expect(find.text("You're booked"), findsOneWidget);
  });

  // mobile#833 review: no agreeing to a policy that isn't on screen.
  testWidgets('Pay stays off until the cancellation policy is on screen', (
    tester,
  ) async {
    var calls = 0;
    await open(
      tester,
      _gear,
      policy: () async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return null;
      },
    );
    await pickDay(tester);
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Continue to payment');

    final terms = find.byKey(const ValueKey('pay-terms'));
    final pay = find.byWidgetPredicate(
      (w) =>
          w is ElevatedButton &&
          w.child is Text &&
          (w.child! as Text).data!.startsWith('Pay '),
    );
    expect(tester.widget<Checkbox>(terms).onChanged, isNull);
    expect(find.byKey(const ValueKey('pay-terms-note')), findsOneWidget);
    expect(tester.widget<ElevatedButton>(pay).onPressed, isNull);

    // Back on Review, Try again loads it, and the box and Pay work.
    await tester.tap(find.widgetWithIcon(IconButton, Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('item-cancellation-retry')));
    await tester.pumpAndSettle();
    await tapBar(tester, 'Continue to payment');
    expect(find.byKey(const ValueKey('pay-terms-note')), findsNothing);
    await tester.tap(terms);
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(pay).onPressed, isNotNull);
  });

  // On the phone the page was blank: the app's buttons are full width, and
  // "Next" sat in a row beside the day and total.
  testWidgets('with the app theme, every step lays out', (tester) async {
    await open(tester, _gear, theme: AppTheme.light);
    expect(tester.takeException(), isNull);
    expect(find.text('When is it?'), findsOneWidget);

    await pickDay(tester);
    await tapBar(tester, 'Next');
    await tapBar(tester, 'Next');
    expect(tester.takeException(), isNull);
    expect(counter(tester), '3 OF 3');

    await tapBar(tester, 'Continue to payment');
    expect(tester.takeException(), isNull);
    expect(find.text('Secured by Stripe'), findsOneWidget);
  });
}
