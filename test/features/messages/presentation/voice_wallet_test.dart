import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_wallet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

Future<_MockApi> _pump(
  WidgetTester tester, {
  required int remaining,
  int earned = 300,
}) async {
  final api = _MockApi();
  when(() => api.get(ApiEndpoints.voiceShop)).thenAnswer(
    (_) async => {
      'data': {
        'money': true,
        'packages': [
          {'id': 'p25', 'messages': 25, 'priceTokens': 250},
          {'id': 'p60', 'messages': 60, 'priceTokens': 500},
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
  when(() => api.postOnce(any(), any(), any())).thenAnswer((_) async => {});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiServiceProvider.overrideWithValue(api),
        authControllerProvider.overrideWith(_Auth.new),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: VoiceWallet()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('shows what is left and the packages with their price', (
    tester,
  ) async {
    await _pump(tester, remaining: 20);

    expect(find.text('You have 20 voice messages left'), findsOneWidget);
    expect(find.text('25 messages'), findsOneWidget);
    expect(find.text('250 Tokens'), findsOneWidget);
    expect(find.text('60 messages'), findsOneWidget);
    // Plenty left: no nudge to buy.
    expect(find.textContaining('Running low'), findsNothing);
    expect(find.textContaining('out of voice messages'), findsNothing);
  });

  testWidgets('says so when running low', (tester) async {
    await _pump(tester, remaining: voiceLowThreshold);

    expect(find.text('You have 5 voice messages left'), findsOneWidget);
    expect(find.textContaining('Running low'), findsOneWidget);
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

  testWidgets('cannot buy without enough Tokens, and says why', (tester) async {
    final api = await _pump(tester, remaining: 0, earned: 100);

    await tester.tap(find.text('250 Tokens'), warnIfMissed: false);
    await tester.pump();

    verifyNever(() => api.postOnce(any(), any(), any()));
    expect(find.textContaining('Not enough Tokens'), findsOneWidget);
  });
}
