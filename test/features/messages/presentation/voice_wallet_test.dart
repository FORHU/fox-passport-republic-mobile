import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_wallet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_template/shared/widgets/coins_chip.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Gateway extends Mock implements PaymentGateway {}

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

Future<_MockApi> _pump(
  WidgetTester tester, {
  required int remaining,
  int earned = 300,
  bool money = true,
  bool balanceShownBelow = false,
  bool cardInApp = false,
  PaymentGateway? gateway,
  double belowCard = 0,
  List<Map<String, dynamic>>? wallets,
}) async {
  final api = _MockApi();
  // The Wallet's answers, one per read, the last one kept; with them the
  // Tokens chip sits above the card.
  if (wallets != null) {
    var reads = 0;
    when(() => api.get(ApiEndpoints.rewardsMe)).thenAnswer(
      (_) async => {
        'success': true,
        'data': wallets[reads < wallets.length ? reads++ : wallets.length - 1],
      },
    );
  }
  when(() => api.get(ApiEndpoints.voiceShop)).thenAnswer(
    (_) async => {
      'data': {
        'money': money,
        'packages': [
          {'id': 'p25', 'messages': 25, 'priceTokens': 250, 'pricePhp': 50},
          {'id': 'p60', 'messages': 60, 'priceTokens': 500, 'pricePhp': 100},
        ],
        'tokenPacks': [
          {'id': 't250', 'tokens': 250, 'pricePhp': 50},
        ],
      },
    },
  );
  when(() => api.get(ApiEndpoints.voiceBalance)).thenAnswer(
    (_) async => {
      'data': {
        'remaining': remaining,
        'tokens': {'earned': earned, 'bought': 0},
      },
    },
  );
  when(() => api.get(ApiEndpoints.voicePurchases))
      .thenAnswer((_) async => {'data': <Object>[]});
  when(() => api.postOnce(any(), any(), any())).thenAnswer(
    (_) async => {
      'data': {'checkoutUrl': 'https://checkout.example/pay'},
    },
  );
  when(() => api.postOnce(ApiEndpoints.voicePackagePay('p25'), any()))
      .thenAnswer(
    (_) async => {
      'data': {'clientSecret': 'pi_secret_test'},
    },
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiServiceProvider.overrideWithValue(api),
        voiceCardInAppProvider.overrideWithValue(cardInApp),
        if (gateway != null) paymentGatewayProvider.overrideWithValue(gateway),
        authControllerProvider.overrideWith(_Auth.new),
      ],
      child: MaterialApp(
        // The app's theme: its full-width buttons broke this card's rows.
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          // What the chat puts under the card: the pay bar and record button.
          body: Column(
            children: [
              if (wallets != null) const CoinsChip(),
              const Expanded(child: SizedBox()),
              VoiceWallet(balanceShownBelow: balanceShownBelow),
              SizedBox(height: belowCard),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('stays one line while there is plenty, until asked', (
    tester,
  ) async {
    await _pump(tester, remaining: 20);

    expect(find.text('You have 20 voice messages left'), findsOneWidget);
    expect(find.text('25 messages'), findsNothing);
    expect(find.textContaining('top up Tokens'), findsNothing);

    await tester.tap(find.text('Show packages'));
    await tester.pumpAndSettle();
    expect(find.text('25 messages'), findsOneWidget);
    expect(find.text('250 Tokens'), findsOneWidget);
    expect(find.text('60 messages'), findsOneWidget);
    // Plenty left: no nudge to buy.
    expect(find.textContaining('Running low'), findsNothing);
    expect(find.textContaining('out of voice messages'), findsNothing);
  });

  testWidgets('leaves the balance to the pay bar until it is low', (
    tester,
  ) async {
    await _pump(tester, remaining: 20, balanceShownBelow: true);

    expect(find.textContaining('voice messages left'), findsNothing);
    expect(find.text('Show packages'), findsNothing);
  });

  testWidgets('says so when running low', (tester) async {
    await _pump(tester, remaining: voiceLowThreshold);

    expect(find.text('You have 5 voice messages left'), findsOneWidget);
    expect(find.textContaining('Running low'), findsOneWidget);
    // Low: the packages are open without asking, and can be put away.
    expect(find.text('25 messages'), findsOneWidget);

    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();
    expect(find.text('25 messages'), findsNothing);
  });

  testWidgets('says so when there are none left', (tester) async {
    await _pump(tester, remaining: 0);

    expect(find.text('You have 0 voice messages left'), findsOneWidget);
    expect(find.textContaining("You're out of voice messages"), findsOneWidget);
  });

  testWidgets('buys a package with one tap and refreshes the number', (
    tester,
  ) async {
    final api = await _pump(tester, remaining: 0);

    await tester.tap(find.text('250 Tokens'));
    await tester.pumpAndSettle();

    verify(
      () => api.postOnce(
        ApiEndpoints.voicePackageBuy('p25'),
        any(),
        {'method': 'tokens'},
      ),
    ).called(1);
    // The balance is read again after buying.
    verify(() => api.get(ApiEndpoints.voiceBalance)).called(2);
  });

  testWidgets('buying with Tokens updates the Tokens chip too', (
    tester,
  ) async {
    final api = await _pump(
      tester,
      remaining: 0,
      wallets: [
        {'coins': 300, 'purchasedCoins': 250},
        {'coins': 300, 'purchasedCoins': 0},
      ],
    );
    expect(find.text('550'), findsOneWidget);

    await tester.tap(find.text('250 Tokens'));
    await tester.pumpAndSettle();

    verify(() => api.get(ApiEndpoints.rewardsMe)).called(2);
    expect(find.text('300'), findsOneWidget);
    expect(find.text('550'), findsNothing);
  });

  testWidgets('offers to pay with money, and to top up Tokens', (tester) async {
    final api = await _pump(tester, remaining: 0, earned: 0);

    // Packages in pesos, and a Token top-up, next to the Token prices.
    expect(find.text('₱50'), findsOneWidget);
    expect(find.text('₱100'), findsOneWidget);
    expect(find.textContaining('top up Tokens'), findsOneWidget);
    expect(find.text('250 Tokens · ₱50'), findsOneWidget);

    await tester.tap(find.text('₱50').first);
    await tester.pump();
    verify(
      () => api.postOnce(
        ApiEndpoints.voicePackageBuy('p25'),
        any(),
        {'method': 'card'},
      ),
    ).called(1);
  });

  testWidgets('pays by card inside the app when the card is on',
      (tester) async {
    final gateway = _Gateway();
    when(
      () => gateway.pay(
        clientSecret: any(named: 'clientSecret'),
        amount: any(named: 'amount'),
        currency: any(named: 'currency'),
      ),
    ).thenAnswer((_) async => 'pi_test');
    final api = await _pump(
      tester,
      remaining: 0,
      earned: 0,
      cardInApp: true,
      gateway: gateway,
    );

    await tester.tap(find.text('₱50').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));

    // The payment sheet opens in the app; no payment page is asked for.
    verify(
      () => gateway.pay(
        clientSecret: 'pi_secret_test',
        amount: any(named: 'amount'),
        currency: 'PHP',
      ),
    ).called(1);
    verifyNever(
      () => api.postOnce(
        ApiEndpoints.voicePackageBuy('p25'),
        any(),
        {'method': 'card'},
      ),
    );
  });

  testWidgets('keeps the bar below in view on a small phone', (tester) async {
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    // 360 x 640, with 330 left under the card for the pay bar and record
    // button: the open card, packages and top-ups, is taller than the rest.
    await _pump(tester, remaining: 3, earned: 0, belowCard: 330);

    expect(tester.takeException(), isNull);
    // The title and Hide stay; the packages scroll inside.
    expect(find.text('Hide'), findsOneWidget);
    expect(find.text('₱50'), findsWidgets);
  });

  testWidgets('sells nothing for money until money is on', (tester) async {
    await _pump(tester, remaining: 0, money: false);

    expect(find.textContaining('₱'), findsNothing);
    expect(find.textContaining('top up Tokens'), findsNothing);
  });

  testWidgets('cannot buy without enough Tokens, and says why', (tester) async {
    final api = await _pump(tester, remaining: 0, earned: 100);

    await tester.tap(find.text('250 Tokens'), warnIfMissed: false);
    await tester.pump();

    verifyNever(() => api.postOnce(any(), any(), any()));
    expect(find.textContaining('Not enough Tokens'), findsOneWidget);
  });
}
