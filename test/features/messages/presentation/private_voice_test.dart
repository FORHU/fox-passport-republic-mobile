import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/failure.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/mock/voice_demo_seed.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/voice_request_repository.dart';
import 'package:flutter_template/features/messages/data/voice_shop_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/domain/entities/voice_shop.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/record_request_page.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_card_sheet.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_request_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_template/shared/voice/domain/voice_request_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Me extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: voiceDemoMe,
          email: voiceDemoEmail,
          name: 'Paul Santos',
          isIdentityVerified: true,
        ),
      );
}

class _UnverifiedMe extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: voiceDemoMe,
          email: voiceDemoEmail,
          name: 'Paul Santos',
        ),
      );
}

/// Answers from the demo seed, and remembers Accept and Decline.
class _Repo implements VoiceRequestRepository {
  final demo = VoiceDemoBackend(conversations: [], messages: []);
  final calls = <String>[];

  Map<String, dynamic> _get(String path) =>
      (demo.answer('GET', path, null)!['data'] as Map).cast();

  @override
  Future<Either<Failure, VoiceCard>> card(String userId) async =>
      right(VoiceCard.fromJson(_get('/users/$userId/voice-card')));

  @override
  Future<Either<Failure, List<DateTime>>> sentToday() async => right(const []);

  @override
  Future<Either<Failure, VoiceRequest>> send({
    required String toId,
    required VoiceRecording hello,
    String? contextPostId,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<IncomingVoiceRequest>>> incoming() async =>
      right(const []);

  @override
  Future<Either<Failure, IncomingVoiceRequest>> incomingOne(String id) async =>
      right(IncomingVoiceRequest.fromJson(_get('/voice-requests/$id')));

  @override
  Future<Either<Failure, String>> accept(String id) async {
    calls.add('accept $id');
    return right('pv-rina');
  }

  @override
  Future<Either<Failure, Unit>> decline(String id) async {
    calls.add('decline $id');
    return right(unit);
  }

  @override
  Future<Either<Failure, VoiceRequestAudience>> audience() async =>
      right(VoiceRequestAudience.everyone);

  @override
  Future<Either<Failure, Unit>> setAudience(VoiceRequestAudience a) async =>
      right(unit);
}

void main() {
  late _Repo repo;

  setUp(() => repo = _Repo());

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    int tokens = 20,
    bool routed = false,
    bool verified = true,
  }) async {
    final api = _MockApi();
    when(() => api.get(any())).thenAnswer((_) async => <String, dynamic>{});
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          authControllerProvider
              .overrideWith(verified ? _Me.new : _UnverifiedMe.new),
          voiceRequestRepositoryProvider.overrideWithValue(repo),
          voiceRequestsOnProvider.overrideWithValue(true),
          voiceShopProvider.overrideWith(
            (ref) async => VoiceShop(
              packages: const [],
              remaining: 0,
              tokens: tokens,
              purchases: const [],
            ),
          ),
        ],
        child: routed
            ? MaterialApp.router(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                // The page sits on top of a home it can go back to; any
                // other place it goes shows "elsewhere".
                routerConfig: GoRouter(
                  initialLocation: '/page',
                  errorBuilder: (_, state) => Text('elsewhere ${state.uri}'),
                  routes: [
                    GoRoute(
                      path: '/',
                      builder: (_, __) => const Text('home'),
                      routes: [
                        GoRoute(path: 'page', builder: (_, __) => page),
                      ],
                    ),
                  ],
                ),
              )
            : MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(body: page),
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Voice card', () {
    testWidgets('with an intro, Private voice shows its price', (tester) async {
      await pump(tester, const VoiceCardSheet(userId: 'bianca'));

      expect(find.text('Bianca'), findsOneWidget);
      expect(find.text('No voice intro yet'), findsNothing);
      expect(find.text('Private voice · 50'), findsOneWidget);
    });

    testWidgets('without an intro it shows no intro section', (tester) async {
      await pump(tester, const VoiceCardSheet(userId: 'jules'));

      expect(find.text('Jules'), findsOneWidget);
      expect(find.text('VOICE INTRO'), findsNothing);
    });

    testWidgets('an unverified viewer gets the reason and a way to verify',
        (tester) async {
      await pump(
        tester,
        const VoiceCardSheet(userId: 'bianca'),
        verified: false,
      );

      expect(find.textContaining('verified age'), findsOneWidget);
      expect(find.text('Verify your identity'), findsOneWidget);
      expect(find.text('Private voice · 50'), findsNothing);
      expect(find.text('Follow'), findsOneWidget);
    });

    testWidgets('Follow and the request share the row half and half',
        (tester) async {
      await pump(tester, const VoiceCardSheet(userId: 'bianca'));

      final follow = tester.getRect(find.widgetWithText(TextButton, 'Follow'));
      final request =
          tester.getRect(find.widgetWithText(TextButton, 'Private voice · 50'));
      expect(follow.width, request.width);
      expect(follow.height, request.height);
      expect(follow.top, request.top);
    });

    testWidgets('fits a 320 px wide screen with no overflow', (tester) async {
      await pump(tester, const VoiceCardSheet(userId: 'bianca'));
      tester.view.physicalSize = const Size(320, 1800);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Too narrow to share a row: the request first, Follow under it.
      final follow = tester.getRect(find.widgetWithText(TextButton, 'Follow'));
      final request =
          tester.getRect(find.widgetWithText(TextButton, 'Private voice · 50'));
      expect(request.top, lessThan(follow.top));
    });

    testWidgets('the ⋯ menu holds Passport, Block and Report', (tester) async {
      await pump(tester, const VoiceCardSheet(userId: 'bianca'));

      expect(find.text('Block Bianca'), findsNothing);
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();

      expect(find.text('View Passport'), findsOneWidget);
      expect(find.text('Block Bianca'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);
    });

    testWidgets('the menu stays on screen when the card is at the bottom',
        (tester) async {
      await pump(
        tester,
        const Align(
          alignment: Alignment.bottomCenter,
          child: VoiceCardSheet(userId: 'bianca'),
        ),
      );
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();

      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final report = tester.getBottomLeft(find.text('Report'));
      expect(report.dy, lessThan(screen.height));
    });

    testWidgets('a Foxer gets no Private voice button', (tester) async {
      await pump(tester, const VoiceCardSheet(userId: 'pasig-after-dark'));

      expect(find.text('Private voice · 50'), findsNothing);
    });
  });

  group('free requests', () {
    setUp(() => repo.demo.holdPrice = 0);

    testWidgets('the card offers Send voice request with no price',
        (tester) async {
      await pump(tester, const VoiceCardSheet(userId: 'bianca'));

      expect(find.text('Send voice request'), findsOneWidget);
      expect(find.textContaining('Private voice'), findsNothing);
    });

    testWidgets('an existing chat is opened instead of a new request',
        (tester) async {
      repo.demo.chats['bianca'] = 'pv-bianca';
      await pump(tester, const VoiceCardSheet(userId: 'bianca'));

      expect(find.text('Open chat'), findsOneWidget);
      expect(find.text('Send voice request'), findsNothing);
    });

    testWidgets('the record screen shows no Tokens or top-up', (tester) async {
      await pump(
        tester,
        const RecordRequestPage(userId: 'bianca'),
        tokens: 0,
      );

      expect(find.text('Send request'), findsOneWidget);
      expect(find.text('Top up and send'), findsNothing);
      expect(find.text('Your balance'), findsNothing);
      expect(find.textContaining('free for now'), findsOneWidget);
    });
  });

  testWidgets('a short balance says how many more and offers Top up and send',
      (tester) async {
    await pump(tester, const RecordRequestPage(userId: 'bianca'));

    expect(find.text('20 Tokens · need 30 more'), findsOneWidget);
    expect(find.text('Top up and send'), findsOneWidget);
    expect(find.text('Send request'), findsNothing);
  });

  testWidgets('enough Tokens: Send request', (tester) async {
    await pump(tester, const RecordRequestPage(userId: 'bianca'), tokens: 80);

    expect(find.text('Send request'), findsOneWidget);
  });

  group('the request she gets', () {
    testWidgets('Decline tells the server', (tester) async {
      await pump(
        tester,
        const VoiceRequestPage(requestId: 'vr-rina'),
        routed: true,
      );
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();

      expect(repo.calls, ['decline vr-rina']);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('Accept tells the server', (tester) async {
      await pump(
        tester,
        const VoiceRequestPage(requestId: 'vr-rina'),
        routed: true,
      );
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(repo.calls, ['accept vr-rina']);
      expect(
        find.text('elsewhere /messages/pv-rina'),
        findsOneWidget,
      );
    });
  });

  test('the private voice chat is voice only; the venue inbox is not', () {
    final demo = VoiceDemoBackend(conversations: [], messages: []);
    Conversation byId(String id) => Conversation.fromJson(
          demo.conversations.firstWhere((c) => c['id'] == id),
        );

    expect(byId('pv-bianca').isVoiceOnly, isTrue);
    expect(byId('capitol-rooftop-inbox').isVoiceOnly, isFalse);
  });
}
