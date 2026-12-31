import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/match_requests/presentation/pages/match_request_detail_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/currency/currency_providers.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../shared/matches/match_request_test.dart' show requestJson;

class _MockApi extends Mock implements ApiService {}

class _MockGateway extends Mock implements PaymentGateway {}

void main() {
  late _MockApi api;
  late _MockGateway gateway;

  setUp(() {
    api = _MockApi();
    gateway = _MockGateway();
    when(() => api.post(any(), any()))
        .thenAnswer((_) async => <String, dynamic>{});
  });

  Future<void> open(WidgetTester tester, String state, String user) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => api.get(ApiEndpoints.matchRequest('mr1'))).thenAnswer(
      (_) async => {'data': requestJson(state: state, mayorId: 'mayor')},
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRequestsRepositoryProvider
              .overrideWithValue(MatchRequestsRepository(api, gateway)),
          currentUserIdProvider.overrideWithValue(user),
          displayCurrencyProvider.overrideWithValue('PHP'),
          fxRatesProvider.overrideWith((ref) async => null),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MatchRequestDetailPage(id: 'mr1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the Citizen sees the quotation and accepts it', (tester) async {
    await open(tester, 'quoted', 'citizen');

    expect(find.text('QUOTATION SENT'), findsOneWidget);
    expect(find.text("Lola's garden, Davao City"), findsOneWidget);
    expect(find.text('Host × 2'), findsOneWidget);
    expect(find.textContaining('1,620'), findsOneWidget);
    // The line's price is for both of them, never doubled.
    expect(find.textContaining('1,500'), findsNWidgets(2));
    expect(find.textContaining('3,000'), findsNothing);
    expect(find.text('Maria'), findsOneWidget, reason: 'the Event Foxer');

    await tester.tap(find.text('Accept quotation'));
    await tester.pumpAndSettle();

    verify(
      () => api.post(ApiEndpoints.matchRequestQuoteAccept('mr1'), any()),
    ).called(1);
  });

  testWidgets('the Event Foxer declines with a reason', (tester) async {
    await open(tester, 'awaiting_foxer', 'foxer');

    expect(find.text('Ana'), findsOneWidget, reason: 'who asked');
    expect(find.text('Accept quotation'), findsNothing);
    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Booked that day');
    await tester.tap(find.widgetWithText(GestureDetector, 'Decline').last);
    await tester.pumpAndSettle();

    final body = verify(
      () => api.post(
        ApiEndpoints.matchRequestFoxerResponse('mr1'),
        captureAny(),
      ),
    ).captured.single;
    expect(body, {'accept': false, 'reason': 'Booked that day'});
  });

  testWidgets('the Citizen pays an accepted request', (tester) async {
    when(() => api.post(ApiEndpoints.matchRequestPay('mr1'), any())).thenAnswer(
      (_) async => {
        'data': {'bookingId': 'b1', 'total': 1620, 'clientSecret': 'pi_9_s_x'},
      },
    );
    when(
      () => gateway.pay(
        clientSecret: any(named: 'clientSecret'),
        amount: any(named: 'amount'),
        currency: any(named: 'currency'),
      ),
    ).thenAnswer((_) async => 'pi_9');
    await open(tester, 'accepted', 'citizen');

    await tester.tap(find.text('Pay now'));
    await tester.pumpAndSettle();

    verify(() => api.post(ApiEndpoints.bookingConfirm('b1'), any())).called(1);
  });

  testWidgets('the Mayor sees no quotation actions', (tester) async {
    await open(tester, 'quoted', 'mayor');
    expect(find.text('Accept quotation'), findsNothing);
    expect(find.text('Pay now'), findsNothing);
    expect(find.text('Cancel request'), findsNothing);
  });
}
