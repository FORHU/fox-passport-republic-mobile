import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/rewards/data/rewards_repository.dart';
import 'package:flutter_template/features/rewards/domain/wallet.dart';
import 'package:flutter_template/features/rewards/presentation/widgets/wallet_entry_title.dart';
import 'package:flutter_template/l10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

Map<String, dynamic> _walletJson() => {
      'coins': 1240,
      'pendingCoins': 60,
      'totalEarnedCoins': 2000,
      'history': [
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
    };

void main() {
  group('the wallet', () {
    test('reads the balance, pending Tokens and history', () {
      final wallet = WalletSummary.fromJson(_walletJson());

      expect(wallet.coins, 1240);
      expect(wallet.pendingCoins, 60);
      expect(wallet.totalEarnedCoins, 2000);
      expect(wallet.history, hasLength(2));
      expect(wallet.history.first.isGrant, isTrue);
      expect(wallet.history.last.isGrant, isFalse);
      expect(wallet.history.last.coinsDelta, -500);
      expect(wallet.isEmpty, isFalse);
    });

    test('an empty answer is an empty wallet, not an error', () {
      final wallet = WalletSummary.fromJson(const {});

      expect(wallet.coins, 0);
      expect(wallet.history, isEmpty);
      expect(wallet.isEmpty, isTrue);
    });

    test('a server without bought Tokens means none bought', () {
      final wallet = WalletSummary.fromJson(_walletJson());

      expect(wallet.purchasedCoins, 0);
      expect(wallet.boughtHistory, isEmpty);
    });

    test('reads bought Tokens apart, and never as grants', () {
      final wallet = WalletSummary.fromJson({
        ..._walletJson(),
        'purchasedCoins': 250,
        'boughtHistory': [
          {
            'id': 'b1',
            'type': 'bought',
            'boughtFor': 'top_up',
            'coinsDelta': 250,
            'createdAt': '2026-11-06T10:00:00.000Z',
          },
          // A line missing its type is still a bought one.
          {
            'id': 'b2',
            'boughtFor': 'voice_package',
            'messages': 25,
            'coinsDelta': -60,
            'createdAt': '2026-11-04T12:00:00.000Z',
          },
        ],
      });

      expect(wallet.purchasedCoins, 250);
      expect(wallet.history, hasLength(2));
      expect(wallet.boughtHistory.map((e) => e.boughtFor), [
        'top_up',
        'voice_package',
      ]);
      expect(wallet.boughtHistory.every((e) => e.isBought), isTrue);
      expect(wallet.boughtHistory.any((e) => e.isGrant), isFalse);
      expect(wallet.boughtHistory.last.messages, 25);
      // One list for the page, newest first.
      expect(wallet.allHistory.map((e) => e.id), ['b1', 'l1', 'b2', 'g1']);
    });

    test('bought Tokens alone are not an empty wallet', () {
      final wallet = WalletSummary.fromJson(const {'purchasedCoins': 250});

      expect(wallet.isEmpty, isFalse);
    });

    test('the total is earned and bought Tokens together', () {
      final wallet = WalletSummary.fromJson(
        const {'coins': 1240, 'purchasedCoins': 250},
      );

      expect(wallet.totalCoins, 1490);
      // Rewards are still paid from earned Tokens only.
      expect(wallet.coins, 1240);
    });
  });

  group('history titles', () {
    final l10n = AppLocalizationsEn();
    WalletEntry entry({String? action, String? life, bool grant = true}) =>
        WalletEntry(
          id: 'x',
          isGrant: grant,
          action: action,
          lifecycleType: life,
          coinsDelta: 0,
          createdAt: DateTime(2026),
        );

    test('a grant is its action in words', () {
      expect(
        walletEntryTitle(l10n, entry(action: 'attendEvent')),
        'Attend event',
      );
      expect(
        walletEntryTitle(l10n, entry(action: 'leave_review')),
        'Leave review',
      );
    });

    test('a change is named by what happened', () {
      for (final (life, text) in [
        ('RELEASE', 'Tokens released'),
        ('REDEMPTION', 'Redeemed a reward'),
        ('VOUCHER_RETURN', 'Voucher expired, Tokens returned'),
        ('REVERSAL', 'Tokens reversed'),
      ]) {
        expect(
          walletEntryTitle(l10n, entry(life: life, grant: false)),
          text,
        );
      }
    });

    test('with nothing to go on it says Tokens', () {
      expect(walletEntryTitle(l10n, entry()), 'Tokens');
    });

    WalletEntry bought(String boughtFor, {int? messages, int delta = 0}) =>
        WalletEntry(
          id: 'b',
          isGrant: false,
          boughtFor: boughtFor,
          messages: messages,
          coinsDelta: delta,
          createdAt: DateTime(2026),
        );

    test('bought Tokens are named by where they came from or went', () {
      expect(walletEntryTitle(l10n, bought('top_up')), 'Topped up Tokens');
      // Its payment was refunded or disputed.
      expect(
        walletEntryTitle(l10n, bought('top_up', delta: -250)),
        'Tokens reversed',
      );
      expect(
        walletEntryTitle(l10n, bought('voice_package', messages: 25)),
        '25 voice messages',
      );
      expect(
        walletEntryTitle(l10n, bought('voice_package', messages: 1)),
        '1 voice message',
      );
      expect(walletEntryTitle(l10n, bought('voice_request')), 'Voice request');
      // Something newer than this app: still a line, not a blank.
      expect(walletEntryTitle(l10n, bought('gift')), 'Tokens');
      expect(walletEntryTitle(l10n, bought('voice_package')), 'Tokens');
    });

    test('earned Tokens spent on voice messages are named like bought ones',
        () {
      WalletEntry spent(String reason) => WalletEntry(
            id: 'l',
            isGrant: false,
            lifecycleType: 'REDEMPTION',
            reason: reason,
            coinsDelta: -190,
            createdAt: DateTime(2026),
          );

      expect(
        walletEntryTitle(l10n, spent('Bought 25 voice messages')),
        '25 voice messages',
      );
      expect(walletEntryTitle(l10n, spent('voice_request')), 'Voice request');
      expect(
        walletEntryTitle(l10n, spent('Redeemed ₱20 Booking Discount')),
        'Redeemed a reward',
      );
    });
  });

  group('the repository', () {
    late _MockApi api;
    late RewardsRepository repo;

    setUp(() {
      api = _MockApi();
      repo = RewardsRepository(api);
    });

    test('loads the wallet from /rewards/me', () async {
      when(() => api.get(ApiEndpoints.rewardsMe)).thenAnswer(
        (_) async => {'success': true, 'data': _walletJson()},
      );

      final wallet = await repo.wallet();

      expect(wallet.coins, 1240);
      verify(() => api.get('/rewards/me')).called(1);
    });

    test('a wallet answer without data is an error', () async {
      when(() => api.get(ApiEndpoints.rewardsMe))
          .thenAnswer((_) async => {'success': true});

      expect(repo.wallet(), throwsFormatException);
    });

    test('loads the catalogue and its flags from /rewards/catalog', () async {
      when(() => api.get(ApiEndpoints.rewardsCatalog)).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {
              'id': 'r1',
              'title': 'Off a booking',
              'coinCost': 100,
              'discountPhp': 20,
              'canAfford': true,
            },
            {
              'id': 'r2',
              'title': 'Priority support',
              'coinCost': 800,
              'canAfford': false,
            },
          ],
        },
      );

      final items = await repo.catalog();

      expect(items, hasLength(2));
      expect(items.first.isDiscount, isTrue);
      expect(items.first.discountPhp, 20);
      expect(items.first.canAfford, isTrue);
      expect(items.last.isDiscount, isFalse);
    });

    test('redeeming sends the reward id and returns the voucher', () async {
      when(() => api.post(ApiEndpoints.rewardsRedeem, any())).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'success': true,
            'redemptionId': 'x',
            'coinsSpent': 500,
            'remainingCoins': 740,
            'voucher': {
              'id': 'v',
              'code': 'FOX-1234',
              'discountPhp': 100,
              'discountPercentage': null,
              'expiresAt': '2026-12-05T00:00:00.000Z',
            },
          },
        },
      );

      final result = await repo.redeem('r1');

      expect(result.voucherCode, 'FOX-1234');
      expect(result.coinsSpent, 500);
      expect(result.remainingCoins, 740);
      expect(result.discountPhp, 100);
      expect(result.expiresAt, isNotNull);
      verify(() => api.post('/rewards/redeem', {'rewardId': 'r1'})).called(1);
    });
  });
}
