import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/domain/booking_models.dart';
import 'package:flutter_template/features/booking/domain/schedule_conflict.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// A venue or event booking warns when the person already has something on
/// the chosen days, as gear and services do (#718).
class _MockApi extends Mock implements ApiService {}

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Sky Hall',
  capacity: 200,
  price: 25000,
  billingRate: 'daily',
);

/// Answers [found] for every clash check, and counts them.
class _ClashRepo extends BookingRepository {
  _ClashRepo(this.found) : super(_MockApi(), StubPaymentGateway());

  final List<ScheduleConflict> found;
  int checks = 0;

  @override
  Future<Set<DateTime>> unavailableDates(
    CatalogItem venue, {
    required DateTime from,
    String? templateId,
  }) async =>
      {};

  @override
  Future<List<ScheduleConflict>> conflicts(BookingSelection s) async {
    checks++;
    return found;
  }

  @override
  Future<VenuePricing> price(BookingSelection s) async => const VenuePricing(
        itemsTotal: 25000,
        platformFeeAmount: 1250,
        totalAmount: 26250,
      );
}

Future<void> _open(WidgetTester tester, BookingRepository repo) async {
  tester.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [bookingRepositoryProvider.overrideWithValue(repo)],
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
}

void main() {
  setUp(() => AppConfig.instance = const AppConfig.prod());

  group('the clash check', () {
    late _MockApi api;
    late BookingRepository repo;

    setUp(() {
      api = _MockApi();
      repo = BookingRepository(api, StubPaymentGateway());
    });

    test('asks for the chosen days and reads what is booked', () async {
      when(
        () => api.get(any(), query: any(named: 'query')),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'id': 'b1', 'type': 'event', 'title': 'Beach party'},
          ],
        },
      );
      final found = await repo.conflicts(
        const BookingSelection(venue: _venue)
            .withDates(DateTime(2030, 3, 5), DateTime(2030, 3, 6)),
      );

      expect(found.map((c) => '${c.type}:${c.title}'), ['event:Beach party']);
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

    test('a failed check is treated as no clash', () async {
      when(
        () => api.get(any(), query: any(named: 'query')),
      ).thenThrow(Exception('offline'));
      final found = await repo.conflicts(
        const BookingSelection(venue: _venue)
            .withDates(DateTime(2030, 3, 5), null),
      );
      expect(found, isEmpty);
    });

    test('a sample venue, or no day yet, asks nothing', () async {
      const sample = CatalogItem(
        id: 'sample-venue-1',
        kind: CatalogKind.venues,
        title: 'Sample hall',
        isSample: true,
      );
      expect(
        await repo.conflicts(
          const BookingSelection(venue: sample)
              .withDates(DateTime(2030, 3, 5), null),
        ),
        isEmpty,
      );
      expect(
        await repo.conflicts(const BookingSelection(venue: _venue)),
        isEmpty,
      );
      verifyNever(() => api.get(any(), query: any(named: 'query')));
    });
  });

  testWidgets('a clash shows under the calendar and on Review', (
    tester,
  ) async {
    final repo = _ClashRepo(
      const [ScheduleConflict(type: 'event', title: 'Beach party')],
    );
    await _open(tester, repo);

    expect(repo.checks, 1);
    expect(find.byKey(const Key('booking-conflicts')), findsOneWidget);
    expect(find.textContaining('Beach party'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Review'), findsOneWidget);
    expect(find.byKey(const Key('booking-conflicts')), findsOneWidget);
    // Only a heads-up: booking goes on.
    expect(find.text('Continue to payment'), findsOneWidget);
  });

  testWidgets('nothing shows when there is no clash', (tester) async {
    final repo = _ClashRepo(const []);
    await _open(tester, repo);

    expect(repo.checks, 1);
    expect(find.byKey(const Key('booking-conflicts')), findsNothing);
  });
}
