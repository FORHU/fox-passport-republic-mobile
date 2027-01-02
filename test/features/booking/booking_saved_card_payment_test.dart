import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/booking/data/booking_repository.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/payments/stripe_payment_gateway.dart';
import 'package:flutter_template/shared/tickets/tickets_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() =>
      const AuthState(user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'));
}

class _Sheet implements PaymentSheetDriver {
  final calls = <String>[];
  final failures = <Exception>[];
  void _go(String c) {
    calls.add(c);
    if (failures.isNotEmpty) throw failures.removeAt(0);
  }

  @override
  Future<void> prepare({
    required String clientSecret,
    required String merchantName,
  }) async =>
      calls.add('prepare');
  @override
  Future<void> present() async => _go('present');
  @override
  Future<void> confirmCard({
    required String clientSecret,
    bool save = false,
  }) async =>
      _go('typed card');
  @override
  Future<void> confirmSavedCard({
    required String clientSecret,
    required String paymentMethodId,
  }) async =>
      _go('saved $paymentMethodId');
}

void main() {
  late _Api api;
  late _Sheet sheet;
  late List<String> posts;
  late List<bool> saveRequests;
  late List<Exception> confirmFailures;
  late bool paid;

  setUp(() {
    AppConfig.instance = const AppConfig.prod();
    api = _Api();
    sheet = _Sheet();
    posts = [];
    saveRequests = [];
    confirmFailures = [];
    paid = false;
    when(() => api.get(any(), query: any(named: 'query')))
        .thenAnswer((i) async {
      final p = i.positionalArguments.first as String;
      if (p.contains('price-preview')) {
        return {
          'data': {
            'itemsTotal': 1000,
            'platformFeeAmount': 50,
            'totalAmount': 1050,
            'periods': 1,
          },
        };
      }
      return <String, Object?>{};
    });
    when(() => api.get(any())).thenAnswer((_) async => <String, Object?>{});
    when(() => api.post(any(), any())).thenAnswer((i) async {
      final p = i.positionalArguments.first as String;
      if (p == ApiEndpoints.bookingDraft) {
        posts.add('draft');
        return {
          'data': {'id': 'b1', 'ticketCode': 'T1', 'status': 'pending'},
        };
      }
      if (p == ApiEndpoints.createPaymentIntent) {
        posts.add('intent');
        final body = i.positionalArguments[1] as Map;
        saveRequests.add(body['saveCard'] == true);
        // As the API does once Stripe says the intent succeeded.
        if (paid) {
          throw const ServerException(
            'This booking is already paid.',
            statusCode: 409,
          );
        }
        return {
          'data': {'clientSecret': 'pi_1_secret_x', 'paymentIntentId': 'pi_1'},
        };
      }
      if (p == ApiEndpoints.bookingConfirm('b1')) {
        posts.add('confirm');
        paid = true;
        if (confirmFailures.isNotEmpty) throw confirmFailures.removeAt(0);
      }
      return <String, Object?>{};
    });
  });

  Future<void> toPay(
    WidgetTester tester, {
    Future<List<SavedCard>>? later,
    List<SavedCard> cards = const [
      SavedCard(
        id: 'pm_visa',
        brand: 'visa',
        last4: '4242',
        expMonth: 12,
        expYear: 2040,
      ),
    ],
  }) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final gateway = StripePaymentGateway(merchantName: 'Fox', sheet: sheet);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookingRepositoryProvider
              .overrideWithValue(BookingRepository(api, gateway)),
          paymentGatewayProvider.overrideWithValue(gateway),
          authControllerProvider.overrideWith(_Session.new),
          upcomingTicketsProvider.overrideWith((ref) async => const []),
          venueCancellationProvider.overrideWith((ref, v) async => null),
          savedCardsProvider.overrideWith((_) => later ?? Future.value(cards)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BookingFlowPage(
            venue: CatalogItem(
              id: 'v1',
              kind: CatalogKind.venues,
              title: 'Sky Hall',
              capacity: 50,
              price: 1000,
              billingRate: 'daily',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('28').first);
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next').last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();
    final terms = find.byKey(const ValueKey('pay-terms'));
    await tester.ensureVisible(terms);
    await tester.tap(terms);
    await tester.pumpAndSettle();
  }

  Future<void> pay(WidgetTester tester) async {
    await tester.tap(find.textContaining('Pay ₱').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pay-confirm')));
    await tester.pumpAndSettle();
  }

  testWidgets('offers a saved card on the Pay screen', (tester) async {
    await toPay(tester);
    expect(find.textContaining('4242'), findsWidgets);
  });

  testWidgets('pays with a saved card without typed card details',
      (tester) async {
    await toPay(tester);
    await tester.tap(
      find.byKey(const Key('booking-saved-card-pm_visa')),
    );
    await tester.pumpAndSettle();
    await pay(tester);
    expect(sheet.calls, ['saved pm_visa']);
  });

  testWidgets(
    'Android does not charge an available saved card until it is selected',
    (tester) async {
      await toPay(tester);
      expect(
        find.byKey(const Key('booking-saved-card-pm_visa')),
        findsOneWidget,
      );
      await pay(tester);

      expect(sheet.calls, ['prepare', 'present']);
      expect(saveRequests, [false]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android booking uses the native sheet for a new card',
    (tester) async {
      await toPay(tester, cards: const []);
      await tester.tap(find.byKey(const Key('booking-save-card')));
      await pay(tester);
      expect(sheet.calls, ['prepare', 'present']);
      expect(saveRequests, [true]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android uses the card state shown when Pay was tapped',
    (tester) async {
      final later = Completer<List<SavedCard>>();
      await toPay(tester, later: later.future);
      expect(find.textContaining('4242'), findsNothing);

      await tester.tap(find.textContaining('Pay').last);
      await tester.pumpAndSettle();
      later.complete(const [
        SavedCard(
          id: 'pm_visa',
          brand: 'visa',
          last4: '4242',
          expMonth: 12,
          expYear: 2040,
        ),
      ]);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('pay-confirm')));
      await tester.pumpAndSettle();

      expect(sheet.calls, ['prepare', 'present']);
      expect(saveRequests, [false]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('cancel and decline retries keep one booking and one confirm',
      (tester) async {
    sheet.failures.addAll([
      const PaymentCancelled(),
      const ServerException('Your card was declined.'),
    ]);
    await toPay(tester);
    await pay(tester);
    expect(posts, ['draft', 'intent']);
    await tester.pump(const Duration(seconds: 6));
    await pay(tester);
    expect(find.text('Your card was declined.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await pay(tester);
    expect(posts.where((p) => p == 'draft').length, 1);
    expect(posts.where((p) => p == 'confirm').length, 1);
  });

  testWidgets('does not ask for another payment after confirmation is lost',
      (tester) async {
    confirmFailures.add(const ServerException("We couldn't reach the server."));
    await toPay(tester);
    await pay(tester);
    final before = sheet.calls.length;
    await tester.pump(const Duration(seconds: 6));
    await pay(tester);
    expect(sheet.calls.length, before, reason: 'no second charge');
    expect(posts.where((p) => p == 'draft').length, 1);
    expect(find.text('This booking is already paid.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });
}
