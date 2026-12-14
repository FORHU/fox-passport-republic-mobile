import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/presentation/widgets/voice_shop_sheet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/payments/payments_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

/// A payment sheet that does what it is told.
class _Gateway implements PaymentGateway {
  _Gateway({this.cancels = false});

  final bool cancels;
  final secrets = <String?>[];

  @override
  Future<String> pay({
    required String? clientSecret,
    required num amount,
    required String currency,
  }) async {
    secrets.add(clientSecret);
    if (cancels) throw const PaymentCancelled();
    return 'pi_1';
  }
}

/// The voice shop for card payments in the app (mobile#611, test builds).
void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.get(ApiEndpoints.voiceShop)).thenAnswer(
      (_) async => {
        'data': {
          'money': true,
          'packages': [
            {
              'id': 'p25',
              'messages': 25,
              'priceTokens': 250,
              'pricePhp': 50,
            },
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
          'remaining': 3,
          'tokens': {'earned': 0, 'bought': 0},
        },
      },
    );
    when(() => api.get(ApiEndpoints.voicePurchases))
        .thenAnswer((_) async => {'data': <Object>[]});
    when(() => api.postOnce(any(), any(), any())).thenAnswer(
      (_) async => {
        'data': {'id': 'w1', 'clientSecret': 'pi_1_secret_x'},
      },
    );
  });

  Future<void> open(
    WidgetTester tester, {
    required bool cardInApp,
    bool cancels = false,
  }) async {
    final gateway = _Gateway(cancels: cancels);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(_Auth.new),
          paymentGatewayProvider.overrideWithValue(gateway),
          voiceCardInAppProvider.overrideWithValue(cardInApp),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showVoiceShopSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a normal build offers no card payment', (tester) async {
    await open(tester, cardInApp: false);

    expect(find.textContaining('₱'), findsNothing);
    expect(find.text('Top up Tokens'), findsNothing);
  });

  testWidgets('a test build lists prices and a Token top-up', (tester) async {
    await open(tester, cardInApp: true);

    expect(find.textContaining('Test build'), findsOneWidget);
    expect(find.text('Top up Tokens'), findsOneWidget);
    expect(find.textContaining('₱50'), findsNWidgets(2));
  });

  testWidgets('pays for a package: the API makes it, the sheet takes it', (
    tester,
  ) async {
    await open(tester, cardInApp: true);

    await tester.tap(find.textContaining('₱50').first);
    await tester.pump();
    await tester.pump();

    verify(
      () => api.postOnce(ApiEndpoints.voicePackagePay('p25'), any(), any()),
    ).called(1);
    expect(
      find.text('Payment received. Your balance updates in a moment.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('pays for a Token top-up', (tester) async {
    await open(tester, cardInApp: true);

    await tester.tap(find.textContaining('₱50').last);
    await tester.pump();
    await tester.pump();

    verify(
      () => api.postOnce(ApiEndpoints.voiceTokenPackPay('t250'), any(), any()),
    ).called(1);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('closing the sheet is not an error, and a retry keeps the key', (
    tester,
  ) async {
    await open(tester, cardInApp: true, cancels: true);

    await tester.tap(find.textContaining('₱50').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('went wrong'), findsNothing);
    await tester.tap(find.textContaining('₱50').first);
    await tester.pumpAndSettle();

    final keys =
        verify(() => api.postOnce(any(), captureAny(), any())).captured;
    expect(keys, hasLength(2));
    expect(keys.first, keys.last);
  });
}
