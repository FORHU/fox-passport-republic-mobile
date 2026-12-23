import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/pages/item_booking_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

const _gear = CatalogItem(
  id: 'asset-1',
  kind: CatalogKind.gear,
  title: 'PA system',
  price: 1000,
  billingRate: 'daily',
);
const _service = CatalogItem(
  id: 'svc-1',
  kind: CatalogKind.services,
  title: 'Wedding photographer',
  price: 8000,
);
const _sample = CatalogItem(
  id: 'sample-gear',
  kind: CatalogKind.gear,
  title: 'Sample speaker',
  price: 500,
  billingRate: 'daily',
  isSample: true,
);

/// Picks the 28th of next month (always ahead, whatever today is).
Future<void> _pickDay(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Next month'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('28').first);
  await tester.pumpAndSettle();
}

/// Taps the bottom bar's button with [label].
Future<void> _tapBar(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(ElevatedButton, label));
  await tester.pumpAndSettle();
}

void main() {
  late _MockApi api;
  late ItemBookingRepository repo;

  setUp(() {
    AppConfig.instance = const AppConfig.prod();
    api = _MockApi();
    repo = ItemBookingRepository(api, StubPaymentGateway());
  });

  test('lists what the person already has on the chosen days', () async {
    when(
      () => api.get(any(), query: any(named: 'query')),
    ).thenAnswer(
      (_) async => {
        'data': [
          {'id': 'b1', 'type': 'event', 'title': 'Beach party'},
          {'id': 'a1', 'type': 'asset', 'title': 'PA system'},
        ],
      },
    );
    final found = await repo.conflicts(
      ItemBookingRequest(item: _gear, start: DateTime(2030, 3, 5), days: 2),
    );
    expect(found.map((c) => '${c.type}:${c.title}'), [
      'event:Beach party',
      'asset:PA system',
    ]);
    final query = verify(
      () => api.get(
        '/bookings/schedule-conflicts',
        query: captureAny(named: 'query'),
      ),
    ).captured.single as Map;
    expect(
      DateTime.parse('${query['startDate']}').toLocal(),
      DateTime(2030, 3, 5),
    );
    expect(
      DateTime.parse('${query['endDate']}').toLocal(),
      DateTime(2030, 3, 6, 23, 59, 59),
    );
  });

  test('a failed clash check is treated as no clash', () async {
    when(
      () => api.get(any(), query: any(named: 'query')),
    ).thenThrow(Exception('offline'));
    final found = await repo.conflicts(
      ItemBookingRequest(item: _gear, start: DateTime(2030, 3, 5), days: 1),
    );
    expect(found, isEmpty);
  });

  test('gear is blocked only on days where every unit is out', () async {
    when(
      () => api.get(any(), query: any(named: 'query')),
    ).thenAnswer(
      (_) async => {
        'data': {
          'totalQty': 2,
          'bookedRanges': [
            {
              'startDate': '2030-01-10',
              'endDate': '2030-01-11',
              'bookedQty': 1,
            },
            {
              'startDate': '2030-01-11',
              'endDate': '2030-01-11',
              'bookedQty': 1,
            },
          ],
        },
      },
    );
    final blocked = await repo.blockedDays(_gear);
    expect(blocked, {DateTime(2030, 1, 11)});
  });

  test('a service is blocked on booked and travel days', () async {
    when(
      () => api.get(any(), query: any(named: 'query')),
    ).thenAnswer(
      (_) async => {
        'data': {
          'bookedDates': ['2030-02-01'],
          'travelBlockedDates': ['2030-02-02'],
        },
      },
    );
    final blocked = await repo.blockedDays(_service, location: 'Davao');
    expect(blocked, {DateTime(2030, 2), DateTime(2030, 2, 2)});
  });

  test('gear prices over the days chosen and books delivery', () async {
    when(
      () => api.get(any(), query: any(named: 'query')),
    ).thenAnswer(
      (_) async => {
        'data': {
          'itemsTotal': 3000,
          'discountAmount': 0,
          'platformFeeAmount': 150,
          'totalAmount': 3150,
        },
      },
    );
    when(() => api.post(any(), any())).thenAnswer(
      (_) async => {
        'data': {'id': 'b1', 'ticketCode': 'TKT1', 'totalAmount': '3150'},
      },
    );
    final request = ItemBookingRequest(
      item: _gear,
      start: DateTime(2030, 3, 5),
      days: 3,
      quantity: 2,
      delivery: true,
      address: '1 Main St',
    );
    expect(request.endAt, DateTime(2030, 3, 7, 23, 59, 59));

    final price = await repo.price(request);
    expect(price.totalAmount, 3150);
    final query = verify(
      () => api.get(any(), query: captureAny(named: 'query')),
    ).captured.single as Map;
    expect(query['assetId'], 'asset-1');
    expect(query['quantity'], 2);

    final receipt = await repo.create(request, price);
    expect(receipt.id, 'b1');
    expect(receipt.reference, 'TKT1');
    expect(receipt.totalAmount, 3150);
    final body =
        verify(() => api.post(any(), captureAny())).captured.single as Map;
    expect(body['fulfillmentType'], 'delivery');
    expect(body['deliveryAddress'], '1 Main St');
  });

  test('a service books with its location and no end for one day', () async {
    when(() => api.post(any(), any())).thenAnswer(
      (_) async => {
        'data': {'id': 's1'},
      },
    );
    final request = ItemBookingRequest(
      item: _service,
      start: DateTime(2030, 3, 5),
      days: 1,
      location: 'Davao City',
    );
    await repo.create(
      request,
      const VenuePricing(
        itemsTotal: 8000,
        platformFeeAmount: 400,
        totalAmount: 8400,
      ),
    );
    final body =
        verify(() => api.post(any(), captureAny())).captured.single as Map;
    expect(body['serviceId'], 'svc-1');
    expect(body['location'], 'Davao City');
    expect(body.containsKey('endDate'), isFalse);
  });

  test('a request equals another with the same choices, not a changed one', () {
    final a =
        ItemBookingRequest(item: _gear, start: DateTime(2030, 3, 5), days: 2);
    final same =
        ItemBookingRequest(item: _gear, start: DateTime(2030, 3, 5), days: 2);
    final longer =
        ItemBookingRequest(item: _gear, start: DateTime(2030, 3, 5), days: 3);
    expect(a, same);
    expect(a, isNot(longer));
  });

  testWidgets('the steppers and month arrows say what they do', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [itemBookingRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemBookingPage(item: _sample),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Close'), findsOneWidget);
    expect(find.byTooltip('Previous month'), findsOneWidget);
    expect(find.byTooltip('Next month'), findsOneWidget);
    // The days are chosen with the date; the quantity on the next step.
    expect(find.byTooltip('Decrease How many days?'), findsOneWidget);
    expect(find.byTooltip('Increase How many days?'), findsOneWidget);

    await _pickDay(tester);
    await _tapBar(tester, 'Next');
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.byTooltip('Decrease How many?'), findsOneWidget);
    expect(find.byTooltip('Increase How many?'), findsOneWidget);
  });

  group('the gear quantity can be typed (mobile#382)', () {
    Future<void> openGear(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [itemBookingRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ItemBookingPage(item: _sample),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _pickDay(tester);
      await _tapBar(tester, 'Next');
    }

    // The quantity is the one field that starts at "1".
    Finder field() => find.widgetWithText(TextField, '1');
    String shown(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField).first).controller!.text;
    const invalid = 'Enter a number from 1 to 999';

    testWidgets('a typed number is the quantity, and the buttons follow it', (
      tester,
    ) async {
      await openGear(tester);

      await tester.enterText(field(), '25');
      await tester.pumpAndSettle();
      expect(shown(tester), '25');

      await tester.tap(find.byTooltip('Increase How many?'));
      await tester.pumpAndSettle();
      expect(shown(tester), '26');

      await tester.tap(find.byTooltip('Decrease How many?'));
      await tester.pumpAndSettle();
      expect(shown(tester), '25');
    });

    testWidgets('999 is the most, and a bigger number is refused', (
      tester,
    ) async {
      await openGear(tester);

      await tester.enterText(field(), '999');
      await tester.pumpAndSettle();
      expect(shown(tester), '999');
      // The days stepper has a plus too; this is the quantity's.
      final plus = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (w) => w is IconButton && w.tooltip == 'Increase How many?',
        ),
      );
      expect(plus.onPressed, isNull);

      // One more digit would make 9999: the entry stays at 999.
      await tester.enterText(find.byType(TextField).first, '9999');
      await tester.pumpAndSettle();
      expect(shown(tester), '999');
      expect(find.text(invalid), findsNothing);
    });

    testWidgets('letters and a decimal point are not accepted', (tester) async {
      await openGear(tester);

      await tester.enterText(field(), '2.5');
      await tester.pumpAndSettle();
      expect(shown(tester), '25');

      await tester.enterText(find.byType(TextField).first, '-3');
      await tester.pumpAndSettle();
      expect(shown(tester), '3');
    });

    testWidgets('empty or zero says what is allowed, and leaving restores it', (
      tester,
    ) async {
      await openGear(tester);

      await tester.enterText(field(), '0');
      await tester.pumpAndSettle();
      expect(find.text(invalid), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      expect(find.text(invalid), findsOneWidget);

      // Leaving the field shows the quantity that is really booked.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(shown(tester), '1');
      expect(find.text(invalid), findsNothing);
    });
  });

  testWidgets('a sample item shows its price once a day is picked', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemBookingRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemBookingPage(item: _sample),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sample speaker'), findsWidgets);
    expect(find.text('Pick a date'), findsOneWidget);

    await _pickDay(tester);
    // The bar keeps the total in view on every step.
    expect(find.textContaining('Total '), findsOneWidget);

    await _tapBar(tester, 'Next');
    await _tapBar(tester, 'Next');
    expect(find.text('Review'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Sample amounts'), findsOneWidget);
  });

  testWidgets(
      'on a common phone, the content after a six-row month peeks above '
      'the Pay bar so the page reads as scrollable', (tester) async {
    // A 393 dp wide phone whose list area matches a real device (#404).
    tester.view
      ..physicalSize = const Size(393, 818)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [itemBookingRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemBookingPage(item: _service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The tallest calendar: a month that needs six week rows (Monday first).
    bool sixRows(DateTime m) =>
        (m.weekday - 1) + DateTime(m.year, m.month + 1, 0).day > 35;
    final now = DateTime.now();
    var ahead = 0;
    while (!sixRows(DateTime(now.year, now.month + ahead)) && ahead < 11) {
      ahead++;
    }
    expect(sixRows(DateTime(now.year, now.month + ahead)), isTrue);
    for (var i = 0; i < ahead; i++) {
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
    }

    final payTop = tester.getTopLeft(find.byType(ElevatedButton)).dy - 12;
    final legend = tester.getRect(find.text('Selected'));
    final stepper = tester.getRect(find.byTooltip('Decrease How many days?'));

    expect(legend.bottom, lessThan(payTop));
    // At least 30% of the next control shows before any scrolling.
    expect(payTop - stepper.top, greaterThanOrEqualTo(stepper.height * 0.3));
  });

  // mobile#496: the reference was the whole booking id, wrapped and set to
  // the left.
  group('the booking reference', () {
    const id = 'b1132ca0-2e48-4fad-b255-63d5340b1949';

    test('a bare booking id is shortened to its first eight characters', () {
      expect(shortReference(id), '#B1132CA0');
      expect(shortReference(' ${id.toUpperCase()} '), '#B1132CA0');
    });

    test('a ticket code, or anything else, is kept as it is', () {
      expect(shortReference('BKG-1A2B3C4D5E'), 'BKG-1A2B3C4D5E');
      expect(shortReference('TKT1'), 'TKT1');
      expect(shortReference('#0000SAMPLE'), '#0000SAMPLE');
    });

    test('the receipt keeps the full id; only what is shown is short', () {
      const receipt = BookingReceipt(
        id: id,
        reference: id,
        totalAmount: 5250,
        currency: 'PHP',
        needsApproval: false,
      );
      expect(receipt.reference, id);
      expect(receipt.shownReference, '#B1132CA0');
    });

    testWidgets('You are booked shows it short, centred, on one line', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(393, 818)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => ItemBookedView(
              receipt: const BookingReceipt(
                id: id,
                reference: id,
                totalAmount: 5250,
                currency: 'PHP',
                needsApproval: false,
              ),
              l10n: AppLocalizations.of(context)!,
              locale: 'en',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('#B1132CA0'), findsOneWidget);
      expect(find.textContaining('b1132ca0-2e48'), findsNothing);
      expect(find.text('Reference'), findsOneWidget);

      final shown = find.byKey(const Key('booking-reference'));
      expect(
        tester.widget<SelectableText>(shown).textAlign,
        TextAlign.center,
      );
      // Centred on the screen, and short enough for one line.
      final box = tester.getRect(shown);
      expect(box.center.dx, closeTo(393 / 2, 1));
      expect(box.height, lessThan(32));
    });
  });
}
