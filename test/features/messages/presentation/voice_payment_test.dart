import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_pay_bar.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_shop_sheet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

Future<void> _pump(WidgetTester tester, Widget body, {ApiService? api}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (api != null) apiServiceProvider.overrideWithValue(api),
        authControllerProvider.overrideWith(_Auth.new),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: body),
      ),
    ),
  );
}

void main() {
  group('the chat state from the server', () {
    test('is read with who pays and why nobody can send', () {
      final voice = VoiceState.fromJson(const {
        'charged': true,
        'payerIsMe': false,
        'remaining': null,
        'stopped': true,
        'canSend': false,
        'canTakeOver': true,
        'reason': 'VOICE_PAYER_STOPPED',
      })!;

      expect(voice.block, VoiceBlock.payerStopped);
      expect(voice.canSend, isFalse);
      expect(voice.canTakeOver, isTrue);
    });

    test('is absent while the chat is free', () {
      expect(VoiceState.fromJson(null), isNull);
    });
  });

  group('who pays', () {
    Future<List<Object>> bar(WidgetTester tester, VoiceState voice) async {
      final done = <Object>[];
      await _pump(
        tester,
        VoicePayBar(
          voice: voice,
          otherName: 'Ben',
          onAction: done.add,
          onShop: () => done.add('shop'),
        ),
      );
      return done;
    }

    testWidgets('the payer sees what is left and can stop', (tester) async {
      final done = await bar(
        tester,
        const VoiceState(payerIsMe: true, remaining: 3),
      );

      expect(find.text('3 voice messages left'), findsOneWidget);
      await tester.tap(find.text('Stop paying'));
      expect(done, [VoicePayerAction.stop]);
    });

    testWidgets('the other person can pay instead', (tester) async {
      final done = await bar(
        tester,
        const VoiceState(
          payerIsMe: false,
          stopped: true,
          canSend: false,
          canTakeOver: true,
          block: VoiceBlock.payerStopped,
        ),
      );

      expect(find.text('Ben stopped paying for this chat.'), findsOneWidget);
      await tester.tap(find.text('Pay instead'));
      expect(done, [VoicePayerAction.take]);
    });

    testWidgets('with nothing of their own, they get messages first',
        (tester) async {
      final done = await bar(
        tester,
        const VoiceState(
          payerIsMe: false,
          canSend: false,
          block: VoiceBlock.empty,
        ),
      );

      expect(find.text('Pay instead'), findsNothing);
      await tester.tap(find.text('Get messages'));
      expect(done, ['shop']);
    });
  });

  group('the voice shop', () {
    late _MockApi api;

    setUp(() {
      api = _MockApi();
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
            'remaining': 3,
            'tokens': {'earned': 100, 'bought': 200},
          },
        },
      );
      when(() => api.get(ApiEndpoints.voicePurchases))
          .thenAnswer((_) async => {'data': <Object>[]});
    });

    Future<void> open(WidgetTester tester) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showVoiceShopSheet(context),
            child: const Text('open'),
          ),
        ),
        api: api,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('buys a package with Tokens, and sells nothing for money',
        (tester) async {
      when(() => api.postOnce(any(), any(), any())).thenAnswer((_) async => {});
      await open(tester);

      expect(
        find.text('You have 3 voice messages and 300 Tokens.'),
        findsOneWidget,
      );
      expect(find.textContaining('₱'), findsNothing);
      await tester.tap(find.text('250 Tokens'));
      await tester.pump();

      verify(
        () => api.postOnce(
          ApiEndpoints.voicePackageBuy('p25'),
          any(),
          {'method': 'tokens'},
        ),
      ).called(1);
      expect(find.text('25 voice messages added.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('a retry after a failure uses the same key', (tester) async {
      when(() => api.postOnce(any(), any(), any()))
          .thenThrow(const NetworkException());
      await open(tester);

      await tester.tap(find.text('250 Tokens'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tester.tap(find.text('250 Tokens'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final keys =
          verify(() => api.postOnce(any(), captureAny(), any())).captured;
      expect(keys, hasLength(2));
      expect(keys.first, keys.last);
    });
  });
}
