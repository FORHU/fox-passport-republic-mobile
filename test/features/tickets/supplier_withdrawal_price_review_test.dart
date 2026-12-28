import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/supplier_withdrawal_price_review_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          ticketsRepositoryProvider.overrideWithValue(
            TicketsRepository(api, 'citizen-1'),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SupplierWithdrawalPriceReviewCard(bookingId: 'booking-1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> review({double? revisedTotal = 12500}) => {
        'success': true,
        'data': {
          'status': 'pending',
          'previousTotal': 15000,
          'revisedTotal': revisedTotal,
          'currency': 'PHP',
          'itemName': 'Sound system',
          'createdAt': '2026-12-18T00:00:00.000Z',
        },
      };

  test(
    'parses revised price and withdrawn item from the API response',
    () async {
      when(
        () => api.get(
          ApiEndpoints.bookingSupplierWithdrawalPriceReview('booking-1'),
        ),
      ).thenAnswer((_) async => review());

      final parsed = await TicketsRepository(api, 'citizen-1')
          .supplierWithdrawalPriceReview('booking-1');

      expect(parsed?.itemName, 'Sound system');
      expect(parsed?.previousTotal, 15000);
      expect(parsed?.revisedTotal, 12500);
      expect(parsed?.currency, 'PHP');

      final fallback = SupplierWithdrawalPriceReview.fromJson({
        'previousTotal': 15000,
        'revisedTotal': 12500,
      });
      expect(fallback.currency, 'PHP');
      expect(fallback.itemName, 'A package item');
    },
  );

  testWidgets('shows before and after, and lets the Citizen accept', (
    tester,
  ) async {
    var reviewReads = 0;
    when(
      () => api.get(
        ApiEndpoints.bookingSupplierWithdrawalPriceReview('booking-1'),
      ),
    ).thenAnswer((_) async {
      reviewReads++;
      return reviewReads == 1 ? review() : {'success': true, 'data': null};
    });
    when(
      () => api.post(
        ApiEndpoints.bookingSupplierWithdrawalPriceReviewAccept('booking-1'),
      ),
    ).thenAnswer((_) async => {'success': true});
    when(() => api.get(ApiEndpoints.bookingsUpcoming)).thenAnswer(
      (_) async => {'success': true, 'data': <Map<String, dynamic>>[]},
    );

    await show(tester);

    expect(find.textContaining('Sound system'), findsOneWidget);
    expect(find.text('Before: ₱15,000'), findsOneWidget);
    expect(find.text('After: ₱12,500'), findsOneWidget);
    final accept = find.text('Accept updated price');
    expect(accept, findsOneWidget);
    await tester.tap(accept);
    await tester.pumpAndSettle();

    verify(
      () => api.post(
        ApiEndpoints.bookingSupplierWithdrawalPriceReviewAccept('booking-1'),
      ),
    ).called(1);
    expect(find.text('Accept updated price'), findsNothing);
    expect(find.text('Updated booking price accepted.'), findsOneWidget);
  });

  testWidgets('manual price review explains the blocker and offers no accept', (
    tester,
  ) async {
    when(
      () => api.get(
        ApiEndpoints.bookingSupplierWithdrawalPriceReview('booking-1'),
      ),
    ).thenAnswer((_) async => review(revisedTotal: null));

    await show(tester);

    expect(
      find.text(
        'The updated price needs to be checked by the host before '
        'you can continue.',
      ),
      findsOneWidget,
    );
    expect(find.text('Accept updated price'), findsNothing);
    expect(find.textContaining('Before:'), findsNothing);
    expect(find.textContaining('After:'), findsNothing);
  });
}
