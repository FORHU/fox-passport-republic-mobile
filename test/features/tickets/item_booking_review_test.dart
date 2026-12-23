import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/tickets/presentation/pages/item_booking_detail_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/item_bookings/item_booking_record.dart';
import 'package:flutter_template/shared/item_bookings/item_bookings_repository.dart';
import 'package:flutter_template/shared/reviews/reviews_repository.dart';
import 'package:flutter_template/shared/tickets/edit_requests_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Bookings extends Mock implements ItemBookingsRepository {}

class _Changes extends Mock implements EditRequestsRepository {}

class _Reviews extends Mock implements ReviewsRepository {}

class _Api extends Mock implements ApiService {}

final _past = DateTime(2020, 3, 5);
final _ahead = DateTime(2099, 3, 5);

ItemBookingRecord _gear({
  String status = 'completed',
  DateTime? end,
  bool reviewed = false,
}) =>
    ItemBookingRecord(
      id: 'a1',
      kind: 'asset',
      title: 'PA system',
      start: _past,
      end: end ?? _past.add(const Duration(days: 1)),
      status: status,
      total: 3000,
      currency: 'PHP',
      userId: 'citizen',
      ownerId: 'supplier',
      reviewed: reviewed,
    );

/// mobile#780: once gear arrived or a service was done, the citizen rates it
/// from its pass, once.
void main() {
  group('when a booking can be rated', () {
    test('after "It arrived", or a paid booking whose days are over', () {
      expect(_gear().canReview(), isTrue);
      expect(_gear(status: 'confirmed').canReview(), isTrue);
      expect(_gear(status: 'active').canReview(), isTrue);
    });

    test('not while it runs, once reviewed, or when it went wrong', () {
      expect(_gear(status: 'confirmed', end: _ahead).canReview(), isFalse);
      expect(_gear(reviewed: true).canReview(), isFalse);
      for (final status in ['pending', 'cancelled', 'disputed']) {
        expect(_gear(status: status).canReview(), isFalse, reason: status);
      }
    });

    test('the API says it is reviewed when the booking carries one', () {
      Map<String, dynamic> json(Object? review) => {
            'id': 'a1',
            'status': 'completed',
            'startDate': '2020-03-05T00:00:00Z',
            'endDate': '2020-03-06T00:00:00Z',
            'userId': 'citizen',
            'asset': {'name': 'PA system', 'ownerId': 'supplier'},
            'review': review,
          };
      expect(
        ItemBookingRecord.fromJson('asset', json({'id': 'r1', 'rating': 5}))
            .reviewed,
        isTrue,
      );
      expect(ItemBookingRecord.fromJson('asset', json(null)).reviewed, isFalse);
    });
  });

  group('posting a review names the right booking', () {
    late _Api api;
    late ReviewsRepository repo;

    setUp(() {
      api = _Api();
      repo = ReviewsRepository(api);
      when(() => api.post(any(), any())).thenAnswer((_) async => {});
    });

    for (final (kind, field) in [
      ('asset', 'assetBookingId'),
      ('service', 'serviceBookingId'),
      (null, 'bookingId'),
    ]) {
      test('${kind ?? 'an event'} sends $field', () async {
        await repo.create(bookingId: 'b1', rating: 4, itemKind: kind);
        verify(
          () =>
              api.post(ApiEndpoints.reviewsCreate, {field: 'b1', 'rating': 4}),
        ).called(1);
      });
    }
  });

  group('the pass', () {
    late _Bookings bookings;
    late _Changes changes;
    late _Reviews reviews;

    setUp(() {
      bookings = _Bookings();
      changes = _Changes();
      reviews = _Reviews();
      when(() => changes.latest('a1', kind: 'asset'))
          .thenAnswer((_) async => null);
    });

    Future<void> open(
      WidgetTester tester,
      String me,
      ItemBookingRecord booking,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(() => bookings.byId('asset', 'a1')).thenAnswer((_) async => booking);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, __) => null,
          overrides: [
            currentUserIdProvider.overrideWithValue(me),
            itemBookingsRepositoryProvider.overrideWithValue(bookings),
            editRequestsRepositoryProvider.overrideWithValue(changes),
            reviewsRepositoryProvider.overrideWithValue(reviews),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ItemBookingDetailPage(kind: 'asset', bookingId: 'a1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Rate it posts for the gear booking, then says Reviewed', (
      tester,
    ) async {
      when(
        () => reviews.create(
          bookingId: 'a1',
          rating: 5,
          itemKind: 'asset',
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) async {});
      await open(tester, 'citizen', _gear());

      await tester.tap(find.byKey(const Key('item-pass-rate')));
      await tester.pumpAndSettle();
      expect(find.text('How was it?'), findsOneWidget);
      await tester.tap(find.byTooltip('5'));
      await tester.tap(find.text('Post review'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      verify(
        () => reviews.create(
          bookingId: 'a1',
          rating: 5,
          itemKind: 'asset',
          comment: any(named: 'comment'),
        ),
      ).called(1);
      expect(find.byKey(const Key('item-pass-rate')), findsNothing);
      expect(find.byKey(const Key('item-pass-reviewed')), findsOneWidget);
    });

    testWidgets('closing the sheet leaves Rate it', (tester) async {
      await open(tester, 'citizen', _gear());
      await tester.tap(find.byKey(const Key('item-pass-rate')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(400, 20));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('item-pass-rate')), findsOneWidget);
      verifyNever(
        () => reviews.create(
          bookingId: any(named: 'bookingId'),
          rating: any(named: 'rating'),
          itemKind: any(named: 'itemKind'),
          comment: any(named: 'comment'),
        ),
      );
    });

    testWidgets('one already reviewed says so', (tester) async {
      await open(tester, 'citizen', _gear(reviewed: true));
      expect(find.byKey(const Key('item-pass-reviewed')), findsOneWidget);
      expect(find.byKey(const Key('item-pass-rate')), findsNothing);
    });

    testWidgets('not before it is over', (tester) async {
      await open(tester, 'citizen', _gear(status: 'confirmed', end: _ahead));
      expect(find.byKey(const Key('item-pass-rate')), findsNothing);
      expect(find.byKey(const Key('item-pass-arrived')), findsOneWidget);
    });

    testWidgets('the Provider never sees it', (tester) async {
      await open(tester, 'supplier', _gear());
      expect(find.byKey(const Key('item-pass-rate')), findsNothing);
      expect(find.byKey(const Key('item-pass-reviewed')), findsNothing);
    });
  });
}
