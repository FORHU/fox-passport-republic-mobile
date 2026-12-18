import 'dart:typed_data';

import 'package:flutter/gestures.dart';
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
import 'package:flutter_template/features/messages/presentation/private_voice/record_request_sheet.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_card_sheet.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_request_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_people.dart';
import 'package:flutter_template/shared/voice/domain/voice_request.dart';
import 'package:flutter_template/shared/voice/domain/voice_request_repository.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _FakeRecorder implements VoiceRecorder {
  int cancelled = 0;

  @override
  Future<bool> start() async => true;

  @override
  Future<VoiceClip?> stop() async =>
      VoiceClip(bytes: Uint8List.fromList([1, 2, 3]), name: 'voice.m4a');

  @override
  Future<void> cancel() async => cancelled++;

  @override
  Future<void> dispose() async {}

  @override
  Stream<double> get levels => const Stream.empty();
}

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
  bool sendFails = false;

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
  }) async {
    calls.add('send $toId');
    if (sendFails) return left(const ServerFailure('Could not send'));
    return right(
      VoiceRequest(
        id: 'vr-new',
        fromId: voiceDemoMe,
        toId: toId,
        sentAt: DateTime(2026, 12, 18),
        heldTokens: demo.holdPrice,
      ),
    );
  }

  @override
  Future<Either<Failure, List<IncomingVoiceRequest>>> incoming() async =>
      right(const []);

  @override
  Future<Either<Failure, List<OutgoingVoiceRequest>>> outgoing() async =>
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
  late _FakeRecorder recorder;

  setUp(() {
    repo = _Repo();
    recorder = _FakeRecorder();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    int tokens = 20,
    bool routed = false,
    bool verified = true,
    bool still = true,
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
          voiceRecorderProvider.overrideWithValue(() => recorder),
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
                // No looping dot, so frames settle between steps.
                builder: (context, child) => MediaQuery(
                  data:
                      MediaQuery.of(context).copyWith(disableAnimations: true),
                  child: child!,
                ),
                home: Scaffold(body: page),
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The clip is written to a temporary file for playback: real file work
  /// in a few steps, each needing real time, then a pump to carry on.
  Future<void> settleClip(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump();
  }

  /// Tap to record, wait, Stop: lands in review.
  Future<void> record(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.mic_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byIcon(Icons.stop_rounded));
    await settleClip(tester);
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

    testWidgets('the sheet shows Free for now and no top-up', (tester) async {
      await pump(
        tester,
        const RecordRequestSheet(userId: 'bianca'),
        tokens: 0,
      );
      await record(tester);

      expect(find.text('Free for now'), findsOneWidget);
      expect(find.text('Send request'), findsOneWidget);
      expect(find.text('Top up and send'), findsNothing);
      expect(find.text('Your balance'), findsNothing);
    });
  });

  group('the request sheet', () {
    testWidgets('idle: headline, hints, and Tap to record', (tester) async {
      await pump(tester, const RecordRequestSheet(userId: 'bianca'));

      expect(find.text('Ask Bianca to talk'), findsOneWidget);
      expect(find.text('Say hi in your own voice'), findsOneWidget);
      expect(find.text('Where you saw them'), findsOneWidget);
      expect(find.text("Why you'd like to talk"), findsOneWidget);
      expect(find.text('Tap to record'), findsOneWidget);
      expect(find.text('or hold, and let go to stop'), findsOneWidget);
    });

    testWidgets('tap records, Stop goes to review with Redo and Send',
        (tester) async {
      await pump(
        tester,
        const RecordRequestSheet(userId: 'bianca'),
        tokens: 80,
      );
      await tester.tap(find.byIcon(Icons.mic_rounded).first);
      await tester.pump();

      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('/ 0:30'), findsOneWidget);
      expect(find.byIcon(Icons.stop_rounded), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await settleClip(tester);

      expect(find.byType(VoicePill), findsOneWidget);
      expect(find.text('Redo'), findsOneWidget);
      expect(find.text('Send request'), findsOneWidget);
      expect(repo.calls, isEmpty);
    });

    testWidgets('a tap that stops under 0.6 s is dropped', (tester) async {
      await pump(tester, const RecordRequestSheet(userId: 'bianca'));
      await tester.tap(find.byIcon(Icons.mic_rounded).first);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await settleClip(tester);

      expect(recorder.cancelled, 1);
      expect(find.text('Tap to record'), findsOneWidget);
    });

    testWidgets('recording stops by itself at 30 s, into review',
        (tester) async {
      await pump(
        tester,
        const RecordRequestSheet(userId: 'bianca'),
        tokens: 80,
      );
      await tester.tap(find.byIcon(Icons.mic_rounded).first);
      await tester.pump();
      for (var i = 0; i < 151; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await settleClip(tester);

      expect(find.byType(VoicePill), findsOneWidget);
      expect(find.text('Send request'), findsOneWidget);
    });

    testWidgets('hold and let go goes to review', (tester) async {
      await pump(tester, const RecordRequestSheet(userId: 'bianca'));
      final hold = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.mic_rounded).first),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Slide left to cancel'), findsOneWidget);

      await hold.up();
      await settleClip(tester);

      expect(find.byType(VoicePill), findsOneWidget);
    });

    testWidgets('Redo and Delete go back to the start', (tester) async {
      await pump(tester, const RecordRequestSheet(userId: 'bianca'));
      await record(tester);

      await tester.tap(find.text('Redo'));
      await tester.pumpAndSettle();
      expect(find.text('Tap to record'), findsOneWidget);

      await record(tester);
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Tap to record'), findsOneWidget);
    });

    testWidgets('Send request ends on the Sent step', (tester) async {
      await pump(
        tester,
        const RecordRequestSheet(userId: 'bianca'),
        tokens: 80,
      );
      await record(tester);
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();

      expect(repo.calls, ['send bianca']);
      expect(find.text('Request sent'), findsWidgets);
      expect(find.text('See it in Messages'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('a failed send stays in review with the recording',
        (tester) async {
      repo.sendFails = true;
      await pump(
        tester,
        const RecordRequestSheet(userId: 'bianca'),
        tokens: 80,
      );
      await record(tester);
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();

      expect(find.text('Send request'), findsOneWidget);
      expect(find.byType(VoicePill), findsOneWidget);
    });

    testWidgets('with animations on, steps change without layout errors',
        (tester) async {
      await pump(
        tester,
        const RecordRequestSheet(userId: 'bianca'),
        tokens: 80,
        still: false,
      );
      final top = tester.getTopLeft(find.text('Ask Bianca to talk')).dy;

      await tester.tap(find.byIcon(Icons.mic_rounded).first);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.getTopLeft(find.text('Ask Bianca to talk')).dy, top);
      final mic = tester.getCenter(find.byIcon(Icons.stop_rounded));

      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byIcon(Icons.stop_rounded));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
      }
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Send request'), findsOneWidget);
      // The header never moves, whatever step it is.
      expect(tester.getTopLeft(find.text('Ask Bianca to talk')).dy, top);
      expect(mic.dy, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing with a recording asks first', (tester) async {
      await pump(tester, const RecordRequestSheet(userId: 'bianca'));
      await record(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      expect(find.text('Discard your hello?'), findsOneWidget);
    });
  });

  testWidgets('a short balance says how many more and offers Top up and send',
      (tester) async {
    await pump(tester, const RecordRequestSheet(userId: 'bianca'));
    await record(tester);

    expect(find.text('20 Tokens · need 30 more'), findsOneWidget);
    expect(find.text('Top up and send'), findsOneWidget);
    expect(find.text('Send request'), findsNothing);
  });

  testWidgets('enough Tokens: Send request', (tester) async {
    await pump(tester, const RecordRequestSheet(userId: 'bianca'), tokens: 80);
    await record(tester);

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
