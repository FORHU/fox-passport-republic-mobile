import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/booking/data/item_booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/presentation/pages/item_booking_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// mobile#810: a service booked on separate days books each as its own
/// session (api#857), priced for those days only, and the booking lists them.
class _MockApi extends Mock implements ApiService {}

const _service = CatalogItem(
  id: 'svc-1',
  kind: CatalogKind.services,
  title: 'Wedding photographer',
  price: 8000,
);

void main() {
  late _MockApi api;
  late ItemBookingRepository repo;

  setUp(() {
    AppConfig.instance = const AppConfig.prod();
    api = _MockApi();
    repo = ItemBookingRepository(api, StubPaymentGateway());
  });

  final separate = ItemBookingRequest(
    item: _service,
    start: DateTime(2030, 3, 5),
    days: 1,
    location: 'Davao City',
    sessionDays: [DateTime(2030, 3, 8), DateTime(2030, 3, 5)],
  );

  test('separate days make one whole-day session each, in order', () {
    expect(separate.sessions, [
      (startAt: DateTime(2030, 3, 5), endAt: DateTime(2030, 3, 5, 23, 59, 59)),
      (startAt: DateTime(2030, 3, 8), endAt: DateTime(2030, 3, 8, 23, 59, 59)),
    ]);
    expect(separate.chargedDays, 2);
    // One day picked is booked as before.
    final one = ItemBookingRequest(
      item: _service,
      start: DateTime(2030, 3, 5),
      days: 1,
      sessionDays: [DateTime(2030, 3, 5)],
    );
    expect(one.sessions, isEmpty);
  });

  test('the price preview sends the sessions, not one span', () async {
    when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
      (_) async => {
        'data': {
          'itemsTotal': 16000,
          'platformFeeAmount': 800,
          'totalAmount': 16800,
          'periods': 2,
        },
      },
    );
    await repo.price(separate);
    final query = verify(
      () => api.get(
        '/service/bookings/price-preview',
        query: captureAny(named: 'query'),
      ),
    ).captured.single as Map;
    expect(query.containsKey('scheduledDate'), isFalse);
    final sent = jsonDecode('${query['sessions']}') as List;
    expect(sent, hasLength(2));
    expect(
      DateTime.parse('${(sent.first as Map)['startAt']}').toLocal(),
      DateTime(2030, 3, 5),
    );
  });

  test('the booking sends the sessions', () async {
    when(() => api.post(any(), any())).thenAnswer(
      (_) async => {
        'data': {'id': 's1'},
      },
    );
    await repo.create(
      separate,
      const VenuePricing(
        itemsTotal: 16000,
        platformFeeAmount: 800,
        totalAmount: 16800,
      ),
    );
    final body =
        verify(() => api.post(any(), captureAny())).captured.single as Map;
    expect(body['sessions'], hasLength(2));
    expect(body.containsKey('scheduledDate'), isFalse);
    expect(body.containsKey('endDate'), isFalse);
    expect(body['location'], 'Davao City');
  });

  test('a booking record reads its sessions', () {
    final record = ItemBookingRecord.fromJson('service', {
      'id': 'b1',
      'scheduledDate': '2030-03-05T10:00:00.000Z',
      'endDate': '2030-03-08T13:00:00.000Z',
      'sessions': [
        {
          'startAt': '2030-03-05T10:00:00.000Z',
          'endAt': '2030-03-05T13:00:00.000Z',
        },
        {
          'startAt': '2030-03-08T10:00:00.000Z',
          'endAt': '2030-03-08T13:00:00.000Z',
        },
      ],
      'service': {'name': 'Act'},
    });
    expect(record.hasSessions, isTrue);
    expect(
      record.sessions.map((s) => s.start.toUtc()),
      [DateTime.utc(2030, 3, 5, 10), DateTime.utc(2030, 3, 8, 10)],
    );
    final single = ItemBookingRecord.fromJson('service', {
      'id': 'b2',
      'scheduledDate': '2030-03-05T10:00:00.000Z',
      'sessions': [
        {
          'startAt': '2030-03-05T10:00:00.000Z',
          'endAt': '2030-03-05T13:00:00.000Z',
        },
      ],
    });
    expect(single.hasSessions, isFalse);
  });

  testWidgets('separate days are picked one by one and counted as sessions', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
      (_) async => {
        'data': {
          'itemsTotal': 16000,
          'platformFeeAmount': 800,
          'totalAmount': 16800,
          'periods': 2,
          'bookedDates': <String>[],
        },
      },
    );

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemBookingRepositoryProvider.overrideWithValue(repo),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemBookingPage(item: _service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Separate days'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Each is its own session'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('2 sessions'), findsWidgets);
    final queries = verify(
      () => api.get(
        '/service/bookings/price-preview',
        query: captureAny(named: 'query'),
      ),
    ).captured;
    final last = queries.last as Map;
    expect(jsonDecode('${last['sessions']}'), hasLength(2));

    // A second tap on a day takes it off again.
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('2 sessions'), findsNothing);
  });
}
