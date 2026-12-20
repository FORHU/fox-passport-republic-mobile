import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/event/data/event_repository.dart';
import 'package:flutter_template/features/event/presentation/pages/event_detail_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/favorites/favorites_repository.dart';
import 'package:flutter_template/shared/location/area.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

/// Keeps the saved ids in memory, as the server would.
class _Favorites extends Fake implements FavoritesRepository {
  final saved = <String>{};

  @override
  Future<void> add(CatalogItem item) async => saved.add(item.id);

  @override
  Future<void> remove(CatalogItem item) async => saved.remove(item.id);
}

/// A signed-in Citizen: the page reads who is looking for the booking window
/// (api#675).
class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

const _item = CatalogItem(
  id: 'ev1',
  kind: CatalogKind.events,
  title: 'Garden Birthday',
  city: 'Cebu City',
  category: 'birthday',
);

const Map<String, Object> _json = {
  'id': 'ev1',
  'name': 'Garden Birthday',
  'description': 'A birthday in the garden.',
  'category': 'birthday',
  'targetCity': 'Cebu City',
  'targetState': 'Cebu',
  'owner': {'id': 'o', 'name': 'Ivan Dela Cruz'},
  'maxAttendees': 50,
  'currentAttendees': 10,
  'estimatedTotal': 21000,
  'platformFeeAmount': 1000,
  // No photo: a network image would keep a spinner animating forever.
  'images': <Object>[],
  'templateVenues': [
    {
      'id': 'tv1',
      'isOptional': false,
      'agreedPrice': '12000',
      'venue': {'name': 'Garden Hall'},
    },
  ],
  'templateAssets': [
    {
      'id': 'ta1',
      'isOptional': true,
      'agreedPrice': 5000,
      'asset': {'name': 'Sound system'},
    },
  ],
  'templateServices': [
    {
      'id': 'ts1',
      'isOptional': true,
      'agreedPrice': 3000,
      'service': {'name': 'Photographer'},
    },
  ],
};

void main() {
  // The event page reads the config for its save and share buttons.
  setUpAll(() => AppConfig.instance = const AppConfig.dev());

  group('EventPackage', () {
    final package = EventPackage.fromJson(_json);

    test('reads the items, the host and the limits', () {
      expect(package.name, 'Garden Birthday');
      expect(package.hostName, 'Ivan Dela Cruz');
      expect(package.spotsLeft, 40);
      expect(package.items.length, 3);
      expect(package.optionalItems.map((i) => i.name), [
        'Sound system',
        'Photographer',
      ]);
      expect(package.isPriced, isTrue);
    });

    test('identifies withdrawn package lines and keeps the API price', () {
      final json = Map<String, dynamic>.of(_json)
        ..['estimatedTotal'] = 15750
        ..['platformFeeAmount'] = 750
        ..['templateAssets'] = [
          {
            'id': 'ta1',
            'isOptional': true,
            'agreedPrice': 5000,
            'supplierWithdrawnAt': '2026-12-18T00:00:00.000Z',
            'asset': {'name': 'Sound system'},
          },
        ];
      final revised = EventPackage.fromJson(json);
      expect(revised.unavailableItemCount, 1);
      expect(revised.items.map((item) => item.id), isNot(contains('ta1')));
      expect(revised.quote({}).total, 15750);
    });

    test('takes the savings and the fee off when items are left out', () {
      // Estimate 21,000 with a 1,000 fee: a 20,000 package at 5%.
      final all = package.quote({});
      expect(all.package, 20000);
      expect(all.fee, 1000);
      expect(all.total, 21000);

      final lean = package.quote({'ta1'});
      expect(lean.package, 15000);
      expect(lean.fee, 750);
      expect(lean.total, 15750);
    });

    test('never goes below nothing', () {
      expect(
        package.quote({'ta1', 'ts1', 'tv1'}).package,
        12000,
        reason: 'a required item cannot be left out',
      );
    });

    test('a venue is never optional, whatever its line says (api#477)', () {
      final old = EventPackage.fromJson(const {
        'id': 'x',
        'name': 'Old package',
        'estimatedTotal': 10500,
        'platformFeeAmount': 500,
        'templateVenues': [
          {
            'id': 'tv9',
            'isOptional': true,
            'agreedPrice': 10000,
            'venue': {'name': 'Sky Hall'},
          },
        ],
      });
      expect(old.optionalItems, isEmpty);
      expect(old.quote({'tv9'}).package, 10000);
    });

    test("an event at the host's own Place names it (mobile#533)", () {
      final atPlace = EventPackage.fromJson(const {
        'id': 'x',
        'name': 'Garden party',
        'estimatedTotal': 0,
        'platformFeeAmount': 0,
        'place': {
          'name': "Lola's garden",
          'city': 'Tagaytay',
          'state': 'Cavite',
        },
      });
      expect(atPlace.placeName, "Lola's garden");
      expect(atPlace.city, 'Tagaytay');
      expect(atPlace.state, 'Cavite');
    });

    test('an event with no price is not bookable', () {
      final empty = EventPackage.fromJson(const {
        'id': 'x',
        'name': 'Empty',
        'estimatedTotal': 0,
        'platformFeeAmount': 0,
      });
      expect(empty.isPriced, isFalse);
      expect(empty.quote({}).total, 0);
    });

    test('knows when it is full', () {
      final full = EventPackage.fromJson(
        Map<String, dynamic>.of(_json)
          ..['maxAttendees'] = 10
          ..['currentAttendees'] = 10,
      );
      expect(full.isFull, isTrue);
    });

    test('lists the left-out items of one kind for the request', () {
      expect(
        package.excludedOf(PackageItemKind.gear, {'ta1', 'ts1'}),
        ['ta1'],
      );
      expect(
        package.excludedOf(PackageItemKind.service, {'ta1', 'ts1'}),
        ['ts1'],
      );
    });
  });

  group('event detail', () {
    Future<GoRouter> open(
      WidgetTester tester, {
      _Favorites? favorites,
    }) async {
      final saved = favorites ?? _Favorites();
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      EventBookingArgs? pushed;
      final router = GoRouter(
        initialLocation: '/start',
        routes: [
          GoRoute(
            path: '/start',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () => context.push(
                  RouteNames.eventDetail,
                  extra: _item,
                ),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: RouteNames.eventDetail,
            builder: (_, state) =>
                EventDetailPage(item: state.extra! as CatalogItem),
          ),
          GoRoute(
            path: RouteNames.book,
            builder: (_, state) {
              pushed = state.extra as EventBookingArgs?;
              return Scaffold(
                body: Text('BOOK ${pushed?.excluded.join(',')}'),
              );
            },
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            eventPackageProvider.overrideWith(
              (ref, item) async => EventPackage.fromJson(_json),
            ),
            authControllerProvider.overrideWith(_Session.new),
            displayCurrencyProvider.overrideWithValue('PHP'),
            fxRatesProvider.overrideWith((ref) async => null),
            profileLocationProvider
                .overrideWith((ref) async => const ProfileLocation()),
            favoritesRepositoryProvider.overrideWithValue(saved),
            favoriteIdsProvider.overrideWith((ref) async => {...saved.saved}),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('shows what is in the package and its price', (tester) async {
      await open(tester);

      expect(find.text('Garden Birthday'), findsOneWidget);
      expect(find.textContaining('BIRTHDAY'), findsOneWidget);
      expect(find.text('Hosted by Ivan Dela Cruz'), findsOneWidget);
      expect(find.text('40 spots left'), findsOneWidget);
      // In the Where fact and as the venue in the package.
      expect(find.text('Garden Hall'), findsNWidgets(2));
      expect(find.text('REQUIRED'), findsOneWidget);
      expect(find.text('3 of 3 included'), findsOneWidget);
      // No date yet: the When fact says the free days come next, and the
      // Where fact names the city under the venue.
      expect(find.text('Free days shown next'), findsOneWidget);
      expect(find.text('Cebu City, Cebu'), findsWidgets);
      expect(find.text('Sound system'), findsOneWidget);
      expect(find.text('₱5,000'), findsOneWidget);
      expect(find.text('₱21,000'), findsOneWidget);
      expect(find.text("I'm in · ₱21,000"), findsOneWidget);
    });

    testWidgets('switching an optional item off lowers the price', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      expect(find.text('₱15,750'), findsOneWidget);
      expect(find.text('1 item left out'), findsOneWidget);
      expect(find.text('2 of 3 included'), findsOneWidget);
    });

    testWidgets('the bookmark saves the event and unsaves it', (
      tester,
    ) async {
      final favorites = _Favorites();
      await open(tester, favorites: favorites);

      expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
      await tester.tap(find.byKey(const Key('event-save')));
      await tester.pumpAndSettle();
      expect(favorites.saved, {'ev1'});
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

      await tester.tap(find.byKey(const Key('event-save')));
      await tester.pumpAndSettle();
      expect(favorites.saved, isEmpty);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
    });

    testWidgets('back and save stay on screen at the bottom (mobile#713)', (
      tester,
    ) async {
      final router = await open(tester);
      // A phone-sized screen, so the page has room to scroll.
      tester.view.physicalSize = const Size(390, 700);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('event-header-title')), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('event-save')).hitTestable(), findsOneWidget);
      expect(find.byTooltip('Back').hitTestable(), findsOneWidget);
      expect(find.byKey(const Key('event-header-title')), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, '/start');
      // Newer Flutter sends a system-fonts message during the test; let it
      // land and draw its frame now, not after the test has ended.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    });

    testWidgets('share is hidden without a website address', (tester) async {
      await open(tester);

      expect(find.byKey(const Key('event-share')), findsNothing);
    });

    testWidgets('share copies the event link', (tester) async {
      AppConfig.instance = const AppConfig.prod();
      addTearDown(() => AppConfig.instance = const AppConfig.dev());
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await open(tester);

      await tester.tap(find.byKey(const Key('event-share')));
      await tester.pump();

      expect(copied, 'https://dev.foxpassport.com/event/ev1');
      expect(find.text('Event link copied.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('booking carries the items that were left out', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining("I'm in"));
      await tester.pumpAndSettle();

      expect(find.text('BOOK ta1'), findsOneWidget);
    });
  });

  group('booking an event package', () {
    late _MockApi api;
    late BookingRepository repository;
    final package = EventPackage.fromJson(_json);

    setUp(() {
      api = _MockApi();
      repository = BookingRepository(api, StubPaymentGateway());
      // An API from before package quotes (api#850); price_quote_test.dart
      // covers the one that has them.
      when(
        () => api.get(
          ApiEndpoints.packagePricePreview,
          query: any(named: 'query'),
        ),
      ).thenThrow(const ServerException('Not found', statusCode: 404));
    });

    test('without an API quote, prices from the package and not the venue',
        () async {
      final price = await repository.price(
        BookingSelection(
          venue: _item,
          package: package,
          excluded: const {'ts1'},
          date: DateTime(2026, 10, 20),
        ),
      );

      expect(price.itemsTotal, 17000);
      expect(price.platformFeeAmount, 850);
      expect(price.totalAmount, 17850);
      verifyNever(
        () => api.get(
          ApiEndpoints.venuePricePreview,
          query: any(named: 'query'),
        ),
      );
    });

    test('reads the days it is already booked', () async {
      when(
        () => api.get(
          ApiEndpoints.bookingsAvailability,
          query: any(named: 'query'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'bookedDates': ['2026-10-24T00:00:00.000Z'],
          },
        },
      );

      final days = await repository.unavailableDates(
        _item,
        templateId: 'ev1',
        from: DateTime(2026, 10),
      );

      expect(days, isNotEmpty);
      verify(
        () => api.get(
          ApiEndpoints.bookingsAvailability,
          query: {'templateId': 'ev1'},
        ),
      ).called(1);
    });

    test('books from the template and charges the server total', () async {
      when(() => api.post(ApiEndpoints.bookingFromTemplate, any())).thenAnswer(
        (_) async => {
          'data': {
            'eventId': 'e1',
            'booking': {'id': 'b1', 'ticketCode': 'BKG-AAA'},
          },
        },
      );
      when(() => api.get(ApiEndpoints.bookingById('b1'))).thenAnswer(
        (_) async => {
          'data': {'totalAmount': '17999', 'ticketCode': 'BKG-AAA'},
        },
      );
      final selection = BookingSelection(
        venue: _item,
        package: package,
        excluded: const {'ta1'},
        guests: 4,
        date: DateTime(2026, 10, 20),
      );
      final price = await repository.price(selection);

      final receipt = await repository.create(selection, price);

      expect(receipt.id, 'b1');
      expect(receipt.reference, 'BKG-AAA');
      expect(
        receipt.totalAmount,
        17999,
        reason: 'the server total wins over the preview',
      );
      expect(receipt.needsApproval, isFalse);
      final sent = verify(
        () => api.post(
          ApiEndpoints.bookingFromTemplate,
          captureAny(),
        ),
      ).captured.single as Map<String, dynamic>;
      expect(sent['templateId'], 'ev1');
      expect(sent['guestCount'], 4);
      expect(sent['excludedAssetIds'], ['ta1']);
      expect(sent['excludedServiceIds'], isEmpty);
      // Every event has a venue (api#477): it is never excluded.
      expect(sent.containsKey('excludedVenueIds'), isFalse);
      expect(receipt.awaitingSuppliers, 0);
    });

    test('says how many Suppliers must confirm before it can be paid',
        () async {
      when(() => api.post(ApiEndpoints.bookingFromTemplate, any())).thenAnswer(
        (_) async => {
          'data': {
            'eventId': 'e1',
            'booking': {'id': 'b1', 'ticketCode': 'BKG-AAA'},
            'awaitingConfirmation': 2,
          },
        },
      );
      when(() => api.get(ApiEndpoints.bookingById('b1'))).thenAnswer(
        (_) async => {
          'data': {'totalAmount': '17999'},
        },
      );
      final selection = BookingSelection(
        venue: _item,
        package: package,
        guests: 4,
        date: DateTime(2026, 10, 20),
      );

      final receipt = await repository.create(
        selection,
        await repository.price(selection),
      );

      expect(receipt.awaitingSuppliers, 2);
    });

    test('with the API breakdown, adds up the lines still in', () {
      Map<String, Object> line(String id, num price) => {
            'itemId': id,
            'price': price,
            'commission': price / 10,
            'commissionPct': 10,
            'platformFee': price / 20,
            'processingFee': price * 3 / 100,
            'processingFeePct': 3,
            'lineTotal': price * 118 / 100,
          };
      final priced = EventPackage.fromJson({
        ..._json,
        'breakdown': {
          'lines': [
            line('tv1', 12000),
            line('ta1', 5000),
            line('ts1', 3000),
          ],
        },
      });

      final all = priced.quote({});
      expect(all.total, 23600);
      expect(all.fee, 1000);

      final quote = priced.quote({'ta1'});
      expect(quote.total, 17700);
      expect(quote.fee, 750);
      expect(quote.package, 16950);
      final parts = quote.breakdown!;
      expect(parts.items.map((i) => i.name), ['Garden Hall', 'Photographer']);
      expect(parts.commission, 1500);
      expect(parts.commissionPct, 10);
      expect(parts.processingFee, 450);
      expect(parts.processingFeePct, 3);
      // Without it, the old estimate and no parts.
      expect(package.quote({'ta1'}).breakdown, isNull);
    });

    test('starts at the picked hour and runs six hours', () async {
      when(() => api.post(ApiEndpoints.bookingFromTemplate, any())).thenAnswer(
        (_) async => {
          'data': {
            'booking': {'id': 'b1'},
          },
        },
      );
      when(() => api.get(ApiEndpoints.bookingById('b1'))).thenAnswer(
        (_) async => {'data': <String, Object>{}},
      );
      final selection = BookingSelection(
        venue: _item,
        package: package,
        date: DateTime(2026, 10, 20),
      ).withStartHour(15);

      await repository.create(selection, await repository.price(selection));

      final sent = verify(
        () => api.post(ApiEndpoints.bookingFromTemplate, captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(
        sent['startAt'],
        DateTime(2026, 10, 20, 15).toUtc().toIso8601String(),
      );
      expect(
        sent['endAt'],
        DateTime(2026, 10, 20, 21).toUtc().toIso8601String(),
      );
    });

    test("reads each Supplier's answer from the booking", () async {
      when(() => api.post(ApiEndpoints.bookingFromTemplate, any())).thenAnswer(
        (_) async => {
          'data': {
            'booking': {'id': 'b1'},
            'awaitingConfirmation': 1,
          },
        },
      );
      final deadline = DateTime.utc(2026, 10, 2, 12);
      when(() => api.get(ApiEndpoints.bookingById('b1'))).thenAnswer(
        (_) async => {
          'data': {
            'venueTransactions': [
              {
                'status': 'pending',
                'venue': {'name': 'Garden Hall'},
              },
            ],
            'serviceTransactions': [
              {
                'status': 'pending_provider_confirmation',
                'confirmationDeadline': deadline.toIso8601String(),
                'service': {'name': 'Photographer'},
              },
              {
                'status': 'cancelled',
                'service': {'name': 'Left out'},
              },
            ],
            'assetTransactions': [
              {
                'status': 'rejected',
                'asset': {'name': 'Sound system'},
              },
            ],
          },
        },
      );
      final selection = BookingSelection(
        venue: _item,
        package: package,
        date: DateTime(2026, 10, 20),
      );

      final receipt = await repository.create(
        selection,
        await repository.price(selection),
      );

      expect(receipt.suppliers, [
        const SupplierReply(
          name: 'Garden Hall',
          kind: PackageItemKind.venue,
          answer: SupplierAnswer.agreed,
        ),
        SupplierReply(
          name: 'Photographer',
          kind: PackageItemKind.service,
          answer: SupplierAnswer.waiting,
          deadline: deadline.toLocal(),
        ),
        const SupplierReply(
          name: 'Sound system',
          kind: PackageItemKind.gear,
          answer: SupplierAnswer.declined,
        ),
      ]);
    });

    test(
        "a booking the API refuses for its window keeps the API's message "
        '(stale page, api#675)', () async {
      const refusal = 'Bookings for you open on Jun 1, 2027, 10:00 AM UTC.';
      when(() => api.post(ApiEndpoints.bookingFromTemplate, any()))
          .thenThrow(const ServerException(refusal));
      final selection = BookingSelection(
        venue: _item,
        package: package,
        guests: 4,
        date: DateTime(2026, 10, 20),
      );

      await expectLater(
        repository.create(selection, await repository.price(selection)),
        throwsA(
          isA<AppException>().having((e) => e.message, 'message', refusal),
        ),
      );
    });
  });

  test('the repository describes a sample row without the network', () async {
    final repo = EventRepository(_MockApi());
    final package = await repo.load(
      const CatalogItem(
        id: 'sample-event-1',
        kind: CatalogKind.events,
        title: 'Rooftop Launch Night',
        isSample: true,
      ),
    );

    expect(package.isSample, isTrue);
    expect(package.isPriced, isTrue);
    expect(package.optionalItems, isNotEmpty);
  });
}
