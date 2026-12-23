import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/voice_shop.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/top_up_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Top up Tokens says which Tokens its balance counts, and writes big packs
/// as the Wallet writes numbers (mobile#771).
void main() {
  testWidgets('the balance is the bought Tokens, and 1,000 has its comma',
      (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          voiceShopProvider.overrideWith(
            (_) async => const VoiceShop(
              packages: [],
              remaining: 0,
              tokens: 250,
              purchases: [],
              money: true,
              tokenPacks: [
                VoiceTokenPack(id: 't1', tokens: 100, pricePhp: 99),
                VoiceTokenPack(id: 't3', tokens: 1000, pricePhp: 849),
              ],
            ),
          ),
          voiceCardInAppProvider.overrideWithValue(true),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TopUpPage(need: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bought Tokens, for voice messages'), findsOneWidget);
    expect(find.text('250 Tokens'), findsOneWidget);
    expect(find.text('1,000 Tokens'), findsOneWidget);
  });
}
