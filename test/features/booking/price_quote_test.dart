import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'pay_steps.dart';

/// Prices come from the API and are sent back when booking (mobile#741).
class _MockApi extends Mock implements ApiService {}

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Sky Hall',
  price: 1000,
);

PackageItem _item(
  String id,
  PackageItemKind kind,
  num price, {
  bool optional = false,
}) =>
    PackageItem(
      id: id,
      kind: kind,
      name: id,
      price: price,
      isOptional: optional,
      charge: PackageCharge(
        price: price,
        commission: price * 0.1,
        commissionPct: 10,
        platformFee: price * 0.05,
        processingFee: price * 0.03,
        processingFeePct: 3,
        total: price * 1.18,
      ),
    );

final _package = EventPackage(
  id: 'p1',
  name: 'Social Night',
  estimatedTotal: 1416,
  platformFeeAmount: 60,
  items: [
    _item('hall', PackageItemKind.venue, 1000),
    _item('lights', PackageItemKind.gear, 100, optional: true),
    _item('band', PackageItemKind.service, 100, optional: true),
  ],
);

/// Two days without the lights. A cent less than the phone's own sum, as when
/// the API rounds a line on the whole stay.
Map<String, dynamic> _quote({num items = 2200}) => {
      'itemsTotal': items,
      'subtotalAmount': 2485.99,
      'discountAmount': 0,
      'platformFeeAmount': 110,
      'totalAmount': 2595.99,
      'hostMarkupAmount': 220,
      'processingFeeAmount': 65.99,
      'periods': 2,
    };

const _changed = ServerException(
  'The price has changed since you saw it.',
  statusCode: 409,
  body: {'success': false, 'code': 'PRICE_CHANGED'},
);

void main() {
  late _MockApi api;
  late BookingRepository repo;
  final selection = BookingSelection(
    venue: _venue,
    package: _package,
    excluded: const {'lights'},
    guests: 2,
  ).withDates(DateTime(2027, 1, 10), DateTime(2027, 1, 11));

  setUp(() {
    AppConfig.instance = const AppConfig.prod();
    api = _MockApi();
    repo = BookingRepository(api, StubPaymentGateway());
  });

  void answersQuote(Object body) => when(
        () => api.get(
          '/bookings/package-price-preview',
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => {'data': body});

  void refusesQuote(Exception error) => when(
        () => api.get(
          '/bookings/package-price-preview',
          query: any(named: 'query'),
        ),
      ).thenThrow(error);

  Map<String, dynamic> sentTo(String path) =>
      verify(() => api.post(path, captureAny())).captured.single
          as Map<String, dynamic>;

  group('a package', () {
    test('asks for the same stay and choices it books', () async {
      answersQuote(_quote());
      when(() => api.post('/bookings/from-template', any())).thenAnswer(
        (_) async => {
          'data': {
            'booking': {'id': 'b1'},
          },
        },
      );
      when(() => api.get('/bookings/b1')).thenThrow(const NetworkException());

      final price = await repo.price(selection);
      await repo.create(selection, price);

      final asked = verify(
        () => api.get(any(), query: captureAny(named: 'query')),
      ).captured.first as Map<String, dynamic>;
      final booked = sentTo('/bookings/from-template');
      expect(asked['templateId'], 'p1');
      expect(asked['startAt'], booked['startAt']);
      expect(asked['endAt'], booked['endAt']);
      expect(asked['excludedAssetIds'], 'lights');
      expect(asked['excludedServiceIds'], '');
      expect(booked['excludedAssetIds'], ['lights']);
      expect(booked['quotedTotal'], 2595.99);
    });

    test('shows the API amounts, and lines that add up to them', () async {
      answersQuote(_quote());
      final price = await repo.price(selection);
      expect(price.totalAmount, 2595.99);
      expect(price.isQuote, isTrue);
      final parts = price.breakdown!;
      expect([for (final i in parts.items) i.price], [2000, 200]);
      final lines = parts.items.fold<num>(0, (sum, i) => sum + i.price) +
          parts.commission +
          parts.platformFee +
          parts.processingFee;
      expect(lines, closeTo(price.totalAmount, 0.001));
    });

    test("drops the item lines once a Foxer's price has changed", () async {
      answersQuote(_quote(items: 2400));
      final price = await repo.price(selection);
      expect(price.breakdown, isNull);
      expect(price.itemsTotal, 2485.99);
    });

    test('with an older API, is worked out here and sends no total', () async {
      refusesQuote(const ServerException('Booking not found', statusCode: 404));
      when(() => api.post('/bookings/from-template', any())).thenAnswer(
        (_) async => {
          'data': {
            'booking': {'id': 'b1'},
          },
        },
      );
      when(() => api.get('/bookings/b1')).thenThrow(const NetworkException());

      final price = await repo.price(selection);
      expect(price.totalAmount, closeTo(2596, 0.001));
      expect(price.breakdown!.commission, closeTo(220, 0.001));
      expect(price.isQuote, isFalse);
      await repo.create(selection, price);
      expect(
        sentTo('/bookings/from-template').containsKey('quotedTotal'),
        isFalse,
      );
    });

    test('never guesses a price when the API fails', () {
      refusesQuote(const NetworkException());
      expect(repo.price(selection), throwsA(isA<NetworkException>()));
    });
  });

  group('a venue', () {
    final stay = const BookingSelection(venue: _venue, guests: 2)
        .withDates(DateTime(2027, 1, 10), null);
    for (final (api850, body) in [
      (true, {'totalAmount': 1050, 'periods': 1}),
      (false, {'totalAmount': 1050}),
    ]) {
      test('sends the total back only to an API that quotes: $api850',
          () async {
        when(
          () => api.get(
            '/bookings/venue-price-preview',
            query: any(named: 'query'),
          ),
        ).thenAnswer((_) async => {'data': body});
        when(() => api.post('/bookings/draft', any())).thenAnswer(
          (_) async => {
            'data': {'id': 'b1'},
          },
        );
        await repo.create(stay, await repo.price(stay));
        expect(
          sentTo('/bookings/draft')['quotedTotal'],
          api850 ? 1050 : isNull,
        );
      });
    }
  });

  group('gear and services', () {
    for (final kind in [CatalogKind.gear, CatalogKind.services]) {
      final path =
          kind == CatalogKind.gear ? '/asset/bookings' : '/service/bookings';
      for (final quotes in [true, false]) {
        test('$path sends the total back: $quotes', () async {
          final request = ItemBookingRequest(
            item: CatalogItem(id: 'i1', kind: kind, title: 'Item'),
            start: DateTime(2027, 1, 10),
            days: 1,
          );
          when(() => api.post(path, any())).thenAnswer(
            (_) async => {
              'data': {'id': 'b1', 'totalAmount': 500},
            },
          );
          await ItemBookingRepository(api, StubPaymentGateway()).create(
            request,
            VenuePricing.fromJson({
              'totalAmount': 500,
              if (quotes) 'periods': 1,
            }),
          );
          expect(sentTo(path)['quotedTotal'], quotes ? 500 : isNull);
        });
      }
    }
  });

  test('only a changed price counts as one', () {
    expect(isPriceChanged(_changed), isTrue);
    expect(
      isPriceChanged(
        const ServerException(
          'Taken',
          statusCode: 409,
          body: {'code': 'AVAILABILITY_CONFLICT'},
        ),
      ),
      isFalse,
    );
    expect(isPriceChanged(const NetworkException()), isFalse);
  });

  testWidgets('a changed price goes back to Review with the new one', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _PriceRises();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookingRepositoryProvider.overrideWithValue(repo),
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
    // Next month: every day in it is still ahead, whatever today is.
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();
    for (final button in ['Next', 'Next', 'Continue to payment']) {
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }
    await payThrough(tester);

    expect(find.text(_changed.message), findsOneWidget);
    expect(find.text('Continue to payment'), findsOneWidget);
    expect(find.text('₱1,200'), findsWidgets);
    expect(repo.paid, isFalse);

    // Seen and accepted: the new price is the one booked.
    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();
    await payThrough(tester);
    expect(repo.bookedAt, 1200);
    expect(repo.paid, isTrue);
  });
}

/// Costs 1,000 when first shown and 1,200 from then on.
class _PriceRises extends BookingRepository {
  _PriceRises() : super(_MockApi(), StubPaymentGateway());

  int _shown = 0;
  num? bookedAt;
  bool paid = false;

  @override
  Future<Set<DateTime>> unavailableDates(
    CatalogItem venue, {
    required DateTime from,
    String? templateId,
  }) async =>
      {};

  @override
  Future<VenuePricing> price(BookingSelection s) async {
    final total = _shown++ == 0 ? 1000 : 1200;
    return VenuePricing(
      itemsTotal: total,
      platformFeeAmount: 0,
      totalAmount: total,
      isQuote: true,
    );
  }

  @override
  Future<BookingReceipt> create(BookingSelection s, VenuePricing p) async {
    if (p.totalAmount != 1200) throw _changed;
    bookedAt = p.totalAmount;
    return BookingReceipt(
      id: 'b1',
      reference: 'T1',
      totalAmount: p.totalAmount,
      currency: 'PHP',
      needsApproval: false,
    );
  }

  @override
  Future<void> pay(
    BookingReceipt booking, {
    bool cardOnScreen = false,
    CardChoice card = const NewCard(),
  }) async {
    paid = true;
  }
}
