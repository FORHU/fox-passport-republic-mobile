import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/payments/card_chooser.dart';
import 'package:flutter_template/shared/payments/saved_cards.dart';
import 'package:flutter_template/shared/payments/saved_cards_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

/// mobile#772: cards saved at Stripe are picked at Pay, instead of being
/// typed in every time, and can be removed from the wallet.
void main() {
  final now = DateTime(2026, 12, 22);
  const visa = SavedCard(
    id: 'pm_visa',
    brand: 'visa',
    last4: '4242',
    expMonth: 12,
    expYear: 2030,
  );
  const oldMastercard = SavedCard(
    id: 'pm_old',
    brand: 'mastercard',
    last4: '4444',
    expMonth: 11,
    expYear: 2026,
  );

  group('SavedCard', () {
    test('reads what the API sends', () {
      final card = SavedCard.fromJson(const {
        'id': 'pm_visa',
        'brand': 'visa',
        'last4': '4242',
        'expMonth': 12,
        'expYear': 2030,
      });
      expect(card, visa);
      expect(card.brandName, 'Visa');
      expect(card.expiry, '12/30');
    });

    test('works to the end of its expiry month', () {
      expect(oldMastercard.expiredAt(DateTime(2026, 11, 30)), isFalse);
      expect(oldMastercard.expiredAt(DateTime(2026, 12)), isTrue);
    });
  });

  group('SavedCardsRepository', () {
    late _MockApi api;
    setUp(() => api = _MockApi());

    test('lists the cards, and none when there are none', () async {
      when(() => api.get(ApiEndpoints.paymentCards)).thenAnswer(
        (_) async => {
          'data': [
            {
              'id': 'pm_visa',
              'brand': 'visa',
              'last4': '4242',
              'expMonth': 12,
              'expYear': 2030,
            },
          ],
        },
      );
      expect(await SavedCardsRepository(api).list(), [visa]);

      when(() => api.get(ApiEndpoints.paymentCards))
          .thenAnswer((_) async => {'data': <Object>[]});
      expect(await SavedCardsRepository(api).list(), isEmpty);
    });

    test('removes a card by its id', () async {
      when(() => api.delete(ApiEndpoints.paymentCard('pm_visa')))
          .thenAnswer((_) async => {});
      await SavedCardsRepository(api).remove(visa);
      verify(() => api.delete('/payments/cards/pm_visa')).called(1);
    });
  });

  group('CardChooser', () {
    late List<CardChoice?> heard;
    setUp(() => heard = []);

    Future<void> open(WidgetTester tester, List<SavedCard> cards) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [savedCardsProvider.overrideWith((_) async => cards)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: CardChooser(
                now: now,
                onChanged: heard.add,
                // Stripe's card field is native: a button types a whole card.
                cardField: (onComplete, {required enabled}) => TextButton(
                  key: const Key('type-card'),
                  onPressed: () => onComplete(true),
                  child: const Text('type a card'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('with no saved cards it is the card field, as before', (
      tester,
    ) async {
      await open(tester, const []);
      expect(find.byKey(const Key('type-card')), findsOneWidget);
      expect(find.text('Use another card'), findsNothing);
      expect(heard, isEmpty, reason: 'nothing to pay with yet');

      await tester.tap(find.byKey(const Key('type-card')));
      await tester.pump();
      expect(heard.last, isA<NewCard>().having((c) => c.save, 'save', false));
    });

    testWidgets('"Save this card for next time" is sent with the card', (
      tester,
    ) async {
      await open(tester, const []);
      await tester.tap(find.byKey(const Key('card-save')));
      await tester.tap(find.byKey(const Key('type-card')));
      await tester.pump();
      expect(heard.last, isA<NewCard>().having((c) => c.save, 'save', true));
    });

    testWidgets('picks the saved card, so Pay needs nothing typed', (
      tester,
    ) async {
      await open(tester, const [visa]);
      expect(find.text('Visa •••• 4242'), findsOneWidget);
      expect(find.text('Expires 12/30'), findsOneWidget);
      expect(find.byKey(const Key('type-card')), findsNothing);
      expect(
        heard.last,
        isA<UseSavedCard>().having((c) => c.card, 'card', visa),
      );
    });

    testWidgets('an expired card is shown but cannot be picked', (
      tester,
    ) async {
      await open(tester, const [oldMastercard, visa]);
      expect(find.text('Expired'), findsOneWidget);
      // The first card that still works is picked, not the expired one.
      expect(
        heard.last,
        isA<UseSavedCard>().having((c) => c.card, 'card', visa),
      );

      await tester.tap(find.byKey(const Key('saved-card-pm_old')));
      await tester.pump();
      expect(
        heard.last,
        isA<UseSavedCard>().having((c) => c.card, 'card', visa),
      );
    });

    testWidgets('"Use another card" waits for a whole card', (tester) async {
      await open(tester, const [visa]);
      await tester.tap(find.byKey(const Key('card-use-another')));
      await tester.pump();
      expect(heard.last, isNull);
      expect(find.byKey(const Key('type-card')), findsOneWidget);

      await tester.tap(find.byKey(const Key('type-card')));
      await tester.pump();
      expect(heard.last, isA<NewCard>());

      await tester.tap(find.byKey(const Key('saved-card-pm_visa')));
      await tester.pump();
      expect(heard.last, isA<UseSavedCard>());
    });
  });

  group("the wallet's Saved cards", () {
    late _MockApi api;
    late List<Map<String, Object>> stored;

    setUp(() {
      api = _MockApi();
      stored = [
        {
          'id': 'pm_visa',
          'brand': 'visa',
          'last4': '4242',
          'expMonth': 12,
          'expYear': 2030,
        },
      ];
      when(() => api.get(ApiEndpoints.paymentCards))
          .thenAnswer((_) async => {'data': List.of(stored)});
      when(() => api.delete(ApiEndpoints.paymentCard('pm_visa')))
          .thenAnswer((_) async {
        stored.clear();
        return {};
      });
    });

    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiServiceProvider.overrideWithValue(api)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ListView(children: [SavedCardsSection(now: now)]),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('is not there for someone with no saved card', (tester) async {
      stored.clear();
      await open(tester);
      expect(find.byKey(const Key('saved-cards')), findsNothing);
    });

    testWidgets('Keep removes nothing', (tester) async {
      await open(tester);
      expect(find.byKey(const Key('saved-cards')), findsOneWidget);
      await tester.tap(find.byKey(const Key('remove-card-pm_visa')));
      await tester.pumpAndSettle();
      expect(find.text('Remove Visa •••• 4242?'), findsOneWidget);

      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      verifyNever(() => api.delete(any()));
      expect(find.text('Visa •••• 4242'), findsOneWidget);
    });

    testWidgets('Remove asks, removes it, and the list updates', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('remove-card-pm_visa')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Remove').last);
      await tester.pumpAndSettle();

      verify(() => api.delete('/payments/cards/pm_visa')).called(1);
      expect(find.text('Card removed'), findsOneWidget);
      expect(find.text('Visa •••• 4242'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}
