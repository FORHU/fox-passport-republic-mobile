import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/rewards/data/rewards_repository.dart';
import 'package:flutter_template/features/rewards/presentation/pages/rewards_page.dart';
import 'package:flutter_template/features/rewards/presentation/pages/wallet_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/widgets/coins_chip.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

Map<String, dynamic> _wallet({
  int coins = 1240,
  int pending = 0,
  int bought = 0,
  List<Map<String, dynamic>> history = const [],
  List<Map<String, dynamic>> boughtHistory = const [],
}) =>
    {
      'success': true,
      'data': {
        'coins': coins,
        'purchasedCoins': bought,
        'pendingCoins': pending,
        'totalEarnedCoins': coins,
        'history': history,
        'boughtHistory': boughtHistory,
      },
    };

/// Stands in for Top up Tokens: pops with true once "paid".
class _FakeTopUp extends StatelessWidget {
  const _FakeTopUp();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(
          children: [
            TextButton(
              onPressed: () => context.pop(true),
              child: const Text('Pay'),
            ),
            TextButton(
              onPressed: () => context.pop(false),
              child: const Text('Leave'),
            ),
          ],
        ),
      );
}

Map<String, dynamic> _reward(
  String id,
  String title,
  int cost, {
  double? php,
  bool afford = false,
}) =>
    {
      'id': id,
      'title': title,
      'description': 'About $title',
      'coinCost': cost,
      'discountPhp': php,
      'canAfford': afford,
    };

void main() {
  late _MockApi api;

  setUp(() => api = _MockApi());

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(900, 2000),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rewardsRepositoryProvider.overrideWithValue(RewardsRepository(api)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The Wallet in a router, for what it opens. Returns where Top up Tokens
  /// was opened at, once it has been.
  Future<Uri? Function()> showRouted(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(900, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Uri? topUpAt;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const WalletPage()),
        GoRoute(
          path: RouteNames.voiceTopUpPattern,
          builder: (_, state) {
            topUpAt = state.uri;
            return const _FakeTopUp();
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rewardsRepositoryProvider.overrideWithValue(RewardsRepository(api)),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return () => topUpAt;
  }

  group('the Wallet', () {
    testWidgets('shows the balance, pending Coins and the history', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe)).thenAnswer(
        (_) async => _wallet(
          pending: 60,
          history: [
            {
              'id': 'g1',
              'type': 'grant',
              'action': 'attendEvent',
              'coinsDelta': 40,
              'createdAt': '2026-11-04T10:00:00.000Z',
            },
            {
              'id': 'l1',
              'type': 'lifecycle',
              'lifecycleType': 'REDEMPTION',
              'coinsDelta': -500,
              'createdAt': '2026-11-05T10:00:00.000Z',
            },
          ],
        ),
      );

      await show(tester, const WalletPage());

      expect(find.text('1,240'), findsOneWidget);
      // Nothing bought: the balance needs no split.
      expect(find.textContaining('bought, for voice messages'), findsNothing);
      expect(find.text('60 pending'), findsOneWidget);
      expect(find.text('Attend event'), findsOneWidget);
      expect(find.text('+40'), findsOneWidget);
      expect(find.text('Redeemed a reward'), findsOneWidget);
      expect(find.text('−500'), findsOneWidget);
      expect(find.text('Redeem rewards'), findsOneWidget);
    });

    testWidgets('a new person sees what Coins are and where to start', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet(coins: 0));

      await show(tester, const WalletPage());

      expect(find.text('No Tokens yet'), findsOneWidget);
      expect(find.text('Find an event'), findsOneWidget);
    });

    testWidgets('Tokens with no rows yet are not "No Tokens yet"', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet(coins: 0, bought: 250));

      await show(tester, const WalletPage());

      expect(find.text('250'), findsWidgets);
      expect(find.text('No Tokens yet'), findsNothing);
    });

    testWidgets('a failed load says so and can be tried again', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenThrow(const NetworkException());

      await show(tester, const WalletPage());
      expect(find.text('Try again'), findsOneWidget);

      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet());
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('1,240'), findsOneWidget);
    });

    testWidgets(
        'shows bought Tokens apart from earned ones, and where they went', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe)).thenAnswer(
        (_) async => _wallet(
          bought: 250,
          history: [
            {
              'id': 'l1',
              'type': 'lifecycle',
              'lifecycleType': 'REDEMPTION',
              'coinsDelta': -190,
              'reason': 'Bought 25 voice messages',
              'createdAt': '2026-12-20T10:00:00.000Z',
            },
            {
              'id': 'l2',
              'type': 'lifecycle',
              'lifecycleType': 'REDEMPTION',
              'coinsDelta': -15,
              'reason': 'voice_request',
              'createdAt': '2026-12-18T10:00:00.000Z',
            },
          ],
          boughtHistory: [
            {
              'id': 'b1',
              'type': 'bought',
              'boughtFor': 'top_up',
              'coinsDelta': 250,
              'createdAt': '2026-12-22T10:00:00.000Z',
            },
            {
              'id': 'b2',
              'type': 'bought',
              'boughtFor': 'voice_package',
              'messages': 25,
              'coinsDelta': -60,
              'createdAt': '2026-12-20T10:00:00.000Z',
            },
            {
              'id': 'b3',
              'type': 'bought',
              'boughtFor': 'voice_request',
              'coinsDelta': -40,
              'createdAt': '2026-12-19T10:00:00.000Z',
            },
          ],
        ),
      );

      await show(tester, const WalletPage());

      // The big number is every Token held; the line under it splits it.
      expect(find.text('1,490'), findsOneWidget);
      expect(find.text('1,240'), findsNothing);
      expect(
        find.text('250 bought, for voice messages · 1,240 earned, for rewards'),
        findsOneWidget,
      );
      expect(find.text('Topped up Tokens'), findsOneWidget);
      expect(find.text('+250'), findsOneWidget);
      // A package paid with both kinds: two lines, named alike.
      expect(find.text('25 voice messages'), findsNWidgets(2));
      expect(find.text('−60'), findsOneWidget);
      expect(find.text('−190'), findsOneWidget);
      expect(find.text('Voice request'), findsNWidgets(2));
      expect(find.text('Redeemed a reward'), findsNothing);
      // Only the bought lines say so.
      expect(find.textContaining('Bought Tokens · '), findsNWidgets(3));
      // Newest first, across both lists.
      expect(
        tester.getTopLeft(find.text('Topped up Tokens')).dy,
        lessThan(tester.getTopLeft(find.text('Voice request').last).dy),
      );
    });

    testWidgets(
        'Top up Tokens opens the top-up page, then shows the bought Tokens '
        'once the payment counts', (tester) async {
      // Stripe tells the server a moment after the sheet closes: the first
      // read after paying still has none.
      final answers = [_wallet(), _wallet(), _wallet(bought: 250)];
      var reads = 0;
      when(() => api.get(ApiEndpoints.rewardsMe)).thenAnswer((_) async {
        final answer = answers[reads < answers.length ? reads : 2];
        reads++;
        return answer;
      });
      final topUpAt = await showRouted(tester);

      await tester.tap(find.text('Top up Tokens'));
      await tester.pumpAndSettle();
      expect(topUpAt()?.path, RouteNames.voiceTopUpPattern);
      expect(topUpAt()?.queryParameters['need'], '0');

      await tester.tap(find.text('Pay'));
      await tester.pumpAndSettle();
      expect(reads, 2);
      expect(find.text('1,240'), findsOneWidget);
      expect(find.textContaining('bought, for voice messages'), findsNothing);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(reads, 3);
      expect(find.text('1,490'), findsOneWidget);
      expect(
        find.text('250 bought, for voice messages · 1,240 earned, for rewards'),
        findsOneWidget,
      );
    });

    testWidgets('leaving Top up Tokens without paying reads nothing again', (
      tester,
    ) async {
      var reads = 0;
      when(() => api.get(ApiEndpoints.rewardsMe)).thenAnswer((_) async {
        reads++;
        return _wallet();
      });
      await showRouted(tester);

      await tester.tap(find.text('Top up Tokens'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();

      expect(reads, 1);
      expect(find.text('Top up Tokens'), findsOneWidget);
    });

    testWidgets('Top up and Redeem sit side by side when they fit', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet());

      await show(tester, const WalletPage());

      expect(
        tester.getCenter(find.text('Top up Tokens')).dy,
        tester.getCenter(find.text('Redeem rewards')).dy,
      );
    });

    testWidgets('side by side on a phone, with shorter labels', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet(bought: 250, pending: 60));

      await show(tester, const WalletPage(), size: const Size(393, 1400));

      expect(tester.takeException(), isNull);
      final topUp = find.byKey(const Key('wallet-top-up'));
      final redeem = find.byKey(const Key('wallet-redeem'));
      expect(tester.getCenter(topUp).dy, tester.getCenter(redeem).dy);
      expect(
        tester.getTopRight(topUp).dx,
        lessThan(tester.getTopLeft(redeem).dx),
      );
      expect(
        find.descendant(of: topUp, matching: find.text('Top up')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: redeem, matching: find.text('Redeem')),
        findsOneWidget,
      );
    });

    testWidgets('and one above the other on a small phone with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet(bought: 250, pending: 60));

      await show(tester, const WalletPage(), size: const Size(320, 1400));

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('Redeem rewards')).dy,
        greaterThan(tester.getBottomLeft(find.text('Top up Tokens')).dy),
      );
    });
  });

  group('the Rewards page', () {
    setUp(() {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet(coins: 300));
      when(() => api.get(ApiEndpoints.rewardsCatalog)).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            _reward('r1', 'Small', 100, php: 20, afford: true),
            _reward('r2', 'Medium', 500, php: 100),
            _reward('r3', 'Big', 2500, php: 500),
            _reward('r4', 'Priority support', 800),
          ],
        },
      );
    });

    testWidgets('the balance card shows earned Tokens only, and says so', (
      tester,
    ) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet(coins: 300, bought: 250));

      await show(tester, const RewardsPage());

      expect(find.text('Earned, for rewards'), findsOneWidget);
      expect(find.text('300 Tokens'), findsOneWidget);
      expect(find.text('550 Tokens'), findsNothing);
    });

    testWidgets('an affordable reward can be redeemed', (tester) async {
      await show(tester, const RewardsPage());

      expect(find.text('₱20 off'), findsOneWidget);
      expect(find.text('Redeem'), findsOneWidget);
    });

    testWidgets('Open wallet sits at the end of the balance card', (
      tester,
    ) async {
      await show(tester, const RewardsPage());

      final screen =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(
        tester.getRect(find.text('Open wallet')).right,
        greaterThan(screen - 64),
      );
    });

    testWidgets('one that is not affordable yet shows how far away', (
      tester,
    ) async {
      await show(tester, const RewardsPage());

      // 500 cost, 300 balance.
      expect(find.text('200 Tokens to go'), findsOneWidget);
    });

    testWidgets('the filters split discounts from perks', (tester) async {
      await show(tester, const RewardsPage());

      await tester.tap(find.text('Perks'));
      await tester.pumpAndSettle();
      expect(find.text('Priority support'), findsOneWidget);
      expect(find.text('₱20 off'), findsNothing);

      await tester.tap(find.text('Discounts'));
      await tester.pumpAndSettle();
      expect(find.text('Priority support'), findsNothing);
      expect(find.text('₱20 off'), findsOneWidget);
    });

    testWidgets('redeeming shows the balance after, then the voucher', (
      tester,
    ) async {
      when(() => api.post(ApiEndpoints.rewardsRedeem, any())).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'success': true,
            'redemptionId': 'x',
            'coinsSpent': 100,
            'remainingCoins': 200,
            'voucher': {
              'id': 'v',
              'code': 'FOX-1234',
              'discountPhp': 20,
              'discountPercentage': null,
              'expiresAt': '2026-12-05T00:00:00.000Z',
            },
          },
        },
      );
      await show(tester, const RewardsPage());

      await tester.tap(find.text('Redeem'));
      await tester.pumpAndSettle();

      // 300 now, 100 for the reward, 200 after.
      expect(find.text('REDEEM REWARD'), findsOneWidget);
      // The sheet draws its own handle, so the theme's is off.
      expect(
        tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
        isFalse,
      );
      expect(find.text('200'), findsOneWidget);
      expect(find.text('Redeem for 100 Tokens'), findsOneWidget);

      await tester.tap(find.text('Redeem for 100 Tokens'));
      await tester.pumpAndSettle();

      verify(() => api.post('/rewards/redeem', {'rewardId': 'r1'})).called(1);
      expect(find.text('Your voucher is ready'), findsOneWidget);
      expect(find.text('FOX-1234'), findsOneWidget);
      expect(find.text('Copy code'), findsOneWidget);
    });

    testWidgets('when the server refuses, the sheet stays and says why', (
      tester,
    ) async {
      when(() => api.post(ApiEndpoints.rewardsRedeem, any())).thenThrow(
        const ServerException('Not enough Coins', statusCode: 400),
      );
      await show(tester, const RewardsPage());

      await tester.tap(find.text('Redeem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Redeem for 100 Tokens'));
      await tester.pumpAndSettle();

      expect(find.text('Not enough Coins'), findsOneWidget);
      expect(find.text('Redeem for 100 Tokens'), findsOneWidget);
      expect(find.text('Your voucher is ready'), findsNothing);
    });
  });

  group('the Coins chip and Wallet row', () {
    testWidgets('show the balance once it is known', (tester) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet());

      await show(
        tester,
        const Scaffold(body: Column(children: [CoinsChip(), WalletRow()])),
      );

      expect(find.text('1,240'), findsOneWidget);
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('1,240 Tokens'), findsOneWidget);
      expect(find.textContaining('Level'), findsNothing);
    });

    testWidgets('count bought Tokens too', (tester) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet(bought: 250));

      await show(
        tester,
        const Scaffold(body: Column(children: [CoinsChip(), WalletRow()])),
      );

      expect(find.text('1,490'), findsOneWidget);
      expect(find.text('1,490 Tokens'), findsOneWidget);
    });

    testWidgets('can hold their room while the balance loads', (tester) async {
      final pending = Completer<dynamic>();
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) => pending.future);

      await show(
        tester,
        const Scaffold(
          body: Column(
            children: [
              CoinsChip(holdSpaceWhileLoading: true, key: Key('held')),
              CoinsChip(key: Key('plain')),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byKey(const Key('held'))), const Size(64, 36));
      expect(tester.getSize(find.byKey(const Key('plain'))), Size.zero);
    });

    testWidgets('take no room when the balance cannot be had', (tester) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenThrow(const UnauthorizedException('Sign in', statusCode: 401));

      await show(
        tester,
        const Scaffold(body: Column(children: [CoinsChip(), WalletRow()])),
      );

      expect(find.text('Wallet'), findsNothing);
      expect(tester.getSize(find.byType(CoinsChip)), Size.zero);
      expect(tester.getSize(find.byType(WalletRow)), Size.zero);
    });
  });

  group('no rank or level', () {
    testWidgets('the Wallet card shows only Tokens', (tester) async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => _wallet());

      await show(tester, const WalletPage());

      expect(find.textContaining('Level'), findsNothing);
      expect(find.textContaining('Rank'), findsNothing);
      expect(find.text('1,240'), findsOneWidget);
    });
  });
}
