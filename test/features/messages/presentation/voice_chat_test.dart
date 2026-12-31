import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_chat_page.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_bubbles.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_members_sheet.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/voice_chat.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/event_chat/event_chat_card.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/domain/voice_chat_rules.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/shared/widgets/fox/fox.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockStorage extends Mock implements StorageService {}

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'me@example.com', name: 'Me'),
      );
}

class _FakeRecorder implements VoiceRecorder {
  bool allowed = true;
  int cancelled = 0;

  @override
  Future<bool> start() async => allowed;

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

const _chat = Conversation(
  id: 'c1',
  title: 'Rooftop night',
  contextLabel: null,
  lastMessage: '',
  lastMessageIsMine: false,
  lastMessageAt: null,
  unreadCount: 0,
  isGroup: true,
  isInbox: false,
  inboxType: null,
  isPinned: false,
  isMuted: false,
  status: 'accepted',
  isIncomingRequest: false,
  otherUserId: null,
  otherUserVerified: false,
  otherUserRoles: [],
  lastMessageHasAttachments: true,
  bookingId: 'b1',
);

void main() {
  late _MockApi api;
  late _FakeRecorder recorder;

  setUpAll(() => registerFallbackValue(FormData()));

  setUp(() {
    api = _MockApi();
    recorder = _FakeRecorder();
    when(() => api.patch(any(), any())).thenAnswer((_) async => {});
    when(() => api.patch(any())).thenAnswer((_) async => {});
    when(() => api.post(any(), any())).thenAnswer((_) async => {});
    when(() => api.postOnce(any(), any(), any())).thenAnswer((_) async => {});
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Conversation chat = _chat,
    String text = '',
    List<String> attachments = const ['https://x.test/voice/a.m4a'],
    VoiceNote? voice,
    bool empty = false,
    Conversation Function()? liveChat,
  }) async {
    final storage = _MockStorage();
    when(storage.readUserModel).thenReturn(null);
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          storageServiceProvider.overrideWithValue(storage),
          authControllerProvider.overrideWith(_Auth.new),
          realtimeServiceProvider.overrideWithValue(null),
          voiceRecorderProvider.overrideWithValue(() => recorder),
          conversationsProvider.overrideWith(
            (ref) async => [liveChat?.call() ?? chat],
          ),
          chatMessagesProvider.overrideWith(
            (ref, id) async => [
              if (!empty)
                ChatMessage(
                  id: 'm1',
                  senderId: 'u2',
                  content: text,
                  createdAt: DateTime.now(),
                  attachmentUrls: attachments,
                  isSystem: false,
                  isEdited: false,
                  // As ChatMessage.fromJson makes one from an .m4a attachment.
                  voice: voice ??
                      (attachments.isEmpty
                          ? null
                          : VoiceNote(
                              id: 'm1',
                              url: attachments.first,
                              duration: const Duration(seconds: 5),
                              waveform: const [],
                            )),
                ),
            ],
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The clip is read off-thread, so give it real time as well as frames.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump();
  }

  Future<void> openChat(WidgetTester tester) => pump(
        tester,
        const MessagesChatPage(conversationId: 'c1', conversation: _chat),
      );

  Future<void> recordAndStop(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byIcon(Icons.stop_rounded));
    await settle(tester);
  }

  testWidgets('an event chat records like a private voice chat',
      (tester) async {
    await openChat(tester);

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(VoiceChatBubble), findsOneWidget);
    expect(find.text('Tap to talk'), findsOneWidget);
    expect(find.text('This chat closes when the event ends.'), findsOneWidget);

    await recordAndStop(tester);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await settle(tester);
    final sent = verify(
      () => api.postOnce(
        ApiEndpoints.conversationVoice('c1'),
        any(),
        captureAny(),
      ),
    ).captured.single as FormData;
    expect(sent.files.single.key, 'file');
    expect(sent.files.single.value.filename, 'voice.m4a');
  });

  testWidgets('leaving without recording closes cleanly', (tester) async {
    await openChat(tester);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(tester.takeException(), isNull);
  });

  testWidgets('a chat between citizens records, with no reply or edit',
      (tester) async {
    final chat = Conversation.fromJson(const {
      'id': 'c1',
      'isGroup': false,
      'voiceOnly': true,
      'otherUser': {'id': 'u2', 'name': 'Ben'},
      'createdAt': '2026-12-01T00:00:00Z',
      'lastMessage': {
        'content': '',
        'hasAttachments': true,
        'isVoice': true,
      },
    });
    expect(chat.preview, isA<LastMessageVoice>());

    await pump(
      tester,
      MessagesChatPage(conversationId: 'c1', conversation: chat),
      chat: chat,
      text: 'typed before',
      attachments: const [],
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
    expect(find.text('Tap to talk'), findsOneWidget);
    expect(find.text('Private voice'), findsOneWidget);
    expect(find.textContaining('Never send money'), findsOneWidget);
    expect(find.text('This chat closes when the event ends.'), findsNothing);

    await tester.longPress(find.text('typed before'));
    await tester.pumpAndSettle();
    expect(find.text('👍'), findsOneWidget);
    expect(find.text('Reply'), findsNothing);
  });

  testWidgets('a private voice chat shows the timeline, and Block and Report',
      (tester) async {
    final chat = Conversation.fromJson(const {
      'id': 'c1',
      'isGroup': false,
      'voiceOnly': true,
      'openedByVoiceRequest': true,
      'otherUser': {'id': 'u2', 'name': 'Ben'},
      'createdAt': '2026-12-01T00:00:00Z',
    });
    await pump(
      tester,
      MessagesChatPage(conversationId: 'c1', conversation: chat),
      chat: chat,
      voice: const VoiceNote(
        id: 'm1',
        url: 'https://x.test/voice/a.m4a',
        duration: Duration(seconds: 5),
        waveform: [0.2, 0.8, 0.4],
      ),
    );

    expect(find.byType(VoiceChatBubble), findsOneWidget);
    expect(find.byType(VoicePill), findsOneWidget);
    expect(find.text('You accepted Ben\u2019s request'), findsOneWidget);
    expect(find.text('Tap to talk'), findsOneWidget);

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Block Ben'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Mute notifications'), findsOneWidget);
    expect(find.text('Pin chat'), findsOneWidget);
  });

  testWidgets('a private voice chat records by tap, and by hold', (
    tester,
  ) async {
    final chat = Conversation.fromJson(const {
      'id': 'c1',
      'isGroup': false,
      'voiceOnly': true,
      'otherUser': {'id': 'u2', 'name': 'Ben'},
      'createdAt': '2026-12-01T00:00:00Z',
    });
    await pump(
      tester,
      MessagesChatPage(conversationId: 'c1', conversation: chat),
      chat: chat,
    );

    // Tap: hands-free, Stop ends it.
    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byIcon(Icons.stop_rounded));
    await settle(tester);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);

    // Throw it away, then hold: let go ends it, into review.
    await tester.tap(find.byTooltip('Delete recording').last);
    await settle(tester);
    final hold = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.mic_rounded)),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 2));
    await hold.up();
    await settle(tester);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
  });

  testWidgets('a chat with a Foxer keeps text', (tester) async {
    final chat = Conversation.fromJson(const {
      'id': 'c1',
      'isGroup': false,
      'isInbox': true,
      'inbox': {'type': 'venue', 'id': 'v1', 'name': 'Capitol Rooftop'},
      'createdAt': '2026-12-01T00:00:00Z',
    });
    expect(chat.isVoiceOnly, isFalse);

    await pump(
      tester,
      MessagesChatPage(conversationId: 'c1', conversation: chat),
      chat: chat,
      text: 'Can we bring a cake?',
      attachments: const [],
    );
    expect(find.byType(TextField), findsOneWidget);
  });

  group('a chat with no messages yet', () {
    testWidgets('an event chat says who joins it and what to do', (
      tester,
    ) async {
      await pump(
        tester,
        const MessagesChatPage(conversationId: 'c1', conversation: _chat),
        empty: true,
      );

      expect(
        find.text(
          'Everyone going joins here as they accept or join. '
          'Send the first voice message.',
        ),
        findsOneWidget,
      );
      expect(find.text('Your conversations will show up here.'), findsNothing);
    });

    testWidgets('any other chat says there are no messages yet', (
      tester,
    ) async {
      final chat = Conversation.fromJson(const {
        'id': 'c1',
        'isGroup': false,
        'isInbox': true,
        'inbox': {'type': 'venue', 'id': 'v1', 'name': 'Capitol Rooftop'},
        'createdAt': '2026-12-01T00:00:00Z',
      });
      await pump(
        tester,
        MessagesChatPage(conversationId: 'c1', conversation: chat),
        chat: chat,
        empty: true,
      );

      expect(find.text('No messages yet.'), findsOneWidget);
      expect(find.text('Your conversations will show up here.'), findsNothing);
    });
  });

  testWidgets('a deleted recording is not sent', (tester) async {
    await openChat(tester);

    await recordAndStop(tester);
    await tester.tap(find.byTooltip('Delete recording').last);
    await settle(tester);

    verifyNever(
      () => api.postOnce(
        ApiEndpoints.conversationVoice('c1'),
        any(),
        any(),
      ),
    );
  });

  testWidgets('a refused microphone says why', (tester) async {
    recorder.allowed = false;
    await openChat(tester);

    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pump();

    expect(
      find.text('Allow microphone access to record a voice message.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('the group chat card shows only to someone in it',
      (tester) async {
    when(() => api.get(ApiEndpoints.bookingChat('b1'))).thenAnswer(
      (_) async => {
        'data': {'conversationId': 'c1'},
      },
    );
    when(() => api.get(ApiEndpoints.bookingChat('b2'))).thenThrow(
      const ServerException('Group chat not found', statusCode: 404),
    );

    await pump(
      tester,
      const Scaffold(
        body: Column(
          children: [
            EventChatCard(bookingId: 'b1'),
            EventChatCard(bookingId: 'b2'),
          ],
        ),
      ),
    );

    expect(find.text('Open group chat'), findsOneWidget);
  });

  Conversation eventChat({String role = 'member', bool adminsOnly = false}) =>
      Conversation.fromJson({
        'id': 'c1',
        'isGroup': true,
        'name': 'Rooftop night',
        'bookingId': 'b1',
        'voiceOnly': role == 'member',
        'myRole': role,
        'eventId': 'ev1',
        'adminsOnly': adminsOnly,
        'createdAt': '2026-12-01T00:00:00Z',
        'participants': [
          {
            'id': 'org',
            'name': 'Olga',
            'role': 'owner',
            'roleType': ['eventFoxer'],
          },
          {'id': 'u2', 'name': 'Ben', 'role': 'member'},
        ],
      });

  Future<void> openEventChat(WidgetTester tester, Conversation chat) => pump(
        tester,
        MessagesChatPage(conversationId: 'c1', conversation: chat),
        chat: chat,
        text: 'See you at nine',
        attachments: const [],
      );

  testWidgets("an event chat's Foxer types, with a mic", (tester) async {
    await openEventChat(tester, eventChat(role: 'admin'));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);

    // Send takes the mic's place once something is typed.
    await tester.enterText(find.byType(TextField), 'Doors at nine');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.mic_rounded), findsNothing);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
  });

  testWidgets("a Foxer's voice message is sent from the typing composer",
      (tester) async {
    await openEventChat(tester, eventChat(role: 'admin'));

    await recordAndStop(tester);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await settle(tester);

    verify(
      () => api.postOnce(
        ApiEndpoints.conversationVoice('c1'),
        any(),
        any(),
      ),
    ).called(1);
  });

  testWidgets('a Foxer can hold a voice message to pin it', (tester) async {
    final chat = eventChat(role: 'admin');
    await pump(
      tester,
      MessagesChatPage(conversationId: 'c1', conversation: chat),
      chat: chat,
    );

    expect(find.byType(VoiceChatBubble), findsOneWidget);
    await tester.longPress(find.byType(VoicePill));
    await tester.pumpAndSettle();
    expect(find.text('Pin'), findsOneWidget);
  });

  testWidgets('a muted event chat stops citizens', (tester) async {
    await openEventChat(tester, eventChat(adminsOnly: true));

    expect(
      find.text("Only the event's Foxers can send right now."),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.mic_rounded), findsNothing);
  });

  testWidgets('a muted event chat still lets its Foxers send', (tester) async {
    await openEventChat(tester, eventChat(role: 'admin', adminsOnly: true));

    expect(
      find.text("Only the event's Foxers can send right now."),
      findsNothing,
    );
    expect(find.byType(TextField), findsOneWidget);
  });

  group('only Foxers can send', () {
    const refusal = UnauthorizedException(
      'Server wording',
      statusCode: 403,
      code: 'CHAT_ADMINS_ONLY',
    );
    const notSent = 'A Foxer turned on "Only Foxers can send", '
        "so your message wasn't sent.";

    testWidgets("a refused voice note says why in the app's words",
        (tester) async {
      when(() => api.postOnce(any(), any(), any())).thenThrow(refusal);
      await openEventChat(tester, eventChat());

      await recordAndStop(tester);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await settle(tester);

      expect(find.text(notSent), findsOneWidget);
      expect(find.text('Server wording'), findsNothing);
    });

    testWidgets('turning it on mid-recording says the note was not sent',
        (tester) async {
      var chat = eventChat();
      await pump(
        tester,
        MessagesChatPage(conversationId: 'c1', conversation: chat),
        chat: chat,
        text: 'See you at nine',
        attachments: const [],
        liveChat: () => chat,
      );

      await tester.tap(find.byIcon(Icons.mic_rounded));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      chat = eventChat(adminsOnly: true);
      ProviderScope.containerOf(tester.element(find.byType(MessagesChatPage)))
          .invalidate(conversationsProvider);
      await tester.pumpAndSettle();

      expect(
        find.text("Only the event's Foxers can send right now."),
        findsOneWidget,
      );
      expect(find.text(notSent), findsOneWidget);
    });

    testWidgets('turning it on with nothing recorded only shows the bar',
        (tester) async {
      var chat = eventChat();
      await pump(
        tester,
        MessagesChatPage(conversationId: 'c1', conversation: chat),
        chat: chat,
        text: 'See you at nine',
        attachments: const [],
        liveChat: () => chat,
      );

      chat = eventChat(adminsOnly: true);
      ProviderScope.containerOf(tester.element(find.byType(MessagesChatPage)))
          .invalidate(conversationsProvider);
      await tester.pumpAndSettle();

      expect(
        find.text("Only the event's Foxers can send right now."),
        findsOneWidget,
      );
      expect(find.text(notSent), findsNothing);
    });
  });

  Future<void> holdMessage(WidgetTester tester) async {
    await tester.longPress(find.text('See you at nine').first);
    await tester.pumpAndSettle();
  }

  testWidgets("a Foxer can pin or delete someone else's message",
      (tester) async {
    await openEventChat(tester, eventChat(role: 'admin'));
    await holdMessage(tester);

    expect(find.text('Pin'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets("a citizen can't pin or delete someone else's message",
      (tester) async {
    await openEventChat(tester, eventChat());
    await holdMessage(tester);

    expect(find.text('Pin'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  group('Text the Foxers', () {
    testWidgets('a citizen in an event chat can text its Foxers',
        (tester) async {
      await openEventChat(tester, eventChat());

      expect(find.text('Text the Foxers'), findsOneWidget);
      expect(find.text("Only the event's Foxers see this."), findsOneWidget);
    });

    testWidgets('it stays while only Foxers can send', (tester) async {
      await openEventChat(tester, eventChat(adminsOnly: true));

      expect(find.text('Text the Foxers'), findsOneWidget);
      expect(
        find.text("Only the event's Foxers can send right now."),
        findsOneWidget,
      );
    });

    testWidgets("a Foxer doesn't get it", (tester) async {
      await openEventChat(tester, eventChat(role: 'admin'));

      expect(find.text('Text the Foxers'), findsNothing);
    });

    testWidgets("tapping it opens the citizen's thread with the Foxers",
        (tester) async {
      when(() => api.post(ApiEndpoints.conversationsInbox, any())).thenAnswer(
        (_) async => {
          'data': {'id': 'inbox1'},
        },
      );
      final chat = eventChat();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) =>
                MessagesChatPage(conversationId: 'c1', conversation: chat),
          ),
          GoRoute(
            path: RouteNames.chat('inbox1'),
            builder: (_, __) => const Text('inbox thread'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await pump(
        tester,
        MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
        chat: chat,
        text: 'See you at nine',
        attachments: const [],
      );

      await tester.tap(find.text('Text the Foxers'));
      await tester.pumpAndSettle();

      verify(
        () => api.post(ApiEndpoints.conversationsInbox, {'eventId': 'ev1'}),
      ).called(1);
      expect(find.text('inbox thread'), findsOneWidget);
    });
  });

  Future<void> openMembers(WidgetTester tester, Conversation chat) async {
    await openEventChat(tester, chat);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('People in this chat'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ChatMembersSheet),
        matching: find.text('Olga'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ChatMembersSheet),
        matching: find.text('Ben'),
      ),
      findsOneWidget,
    );
  }

  testWidgets("tapping the group's name shows who is in it", (tester) async {
    await openEventChat(tester, eventChat());

    await tester.tap(find.text('Rooftop night').first);
    await tester.pumpAndSettle();

    expect(find.text('People in this chat'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ChatMembersSheet),
        matching: find.text('Olga'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ChatMembersSheet),
        matching: find.text('Ben'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a group shows who sent each message, by face and name', (
    tester,
  ) async {
    await openEventChat(tester, eventChat());

    final row = find.byType(GroupSenderRow);
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text('Ben')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.byType(FoxAvatar)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('See you at nine')),
      findsOneWidget,
    );
    // One time for the run, beside the name, none under the message.
    expect(
      find.descendant(of: row, matching: find.textContaining(RegExp('[AP]M'))),
      findsOneWidget,
    );
    expect(
      tester.widget<ChatBubble>(find.byType(ChatBubble)).showTime,
      isFalse,
    );
  });

  testWidgets('later messages in a run leave out the face and name', (
    tester,
  ) async {
    await pump(
      tester,
      const Scaffold(
        body: GroupSenderRow(name: 'Ben', first: false, child: Text('again')),
      ),
    );

    expect(find.text('Ben'), findsNothing);
    expect(find.byType(FoxAvatar), findsNothing);
    expect(find.text('again'), findsOneWidget);
  });

  testWidgets('tapping someone in the list opens them', (tester) async {
    final chat = eventChat();
    ChatMember? opened;
    await pump(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showChatMembersSheet(
              context,
              conversation: chat,
              onRemove: (_) async => false,
              onOpen: (m) => opened = m,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Olga'));
    await tester.pumpAndSettle();

    expect(opened?.id, 'org');
    expect(hasFoxerRole(opened!.roles), isTrue);
    expect(find.text('People in this chat'), findsNothing);
  });

  testWidgets('a Foxer can take a citizen out of the chat', (tester) async {
    await openMembers(tester, eventChat(role: 'admin'));

    // The organizer can't be taken out; Ben can.
    expect(find.byTooltip('Take out of chat'), findsOneWidget);
  });

  testWidgets("a citizen can't take anyone out of the chat", (tester) async {
    await openMembers(tester, eventChat());

    expect(find.byTooltip('Take out of chat'), findsNothing);
  });

  test('the inbox calls an event chat photo a photo, and voice voice', () {
    // Foxers send photos too (api#888), so only isVoice makes it voice.
    expect(_chat.preview, isA<LastMessageAttachment>());
    final voice = Conversation.fromJson(const {
      'id': 'c1',
      'isGroup': true,
      'name': 'Rooftop night',
      'bookingId': 'b1',
      'createdAt': '2026-12-01T00:00:00Z',
      'lastMessage': {'content': '', 'hasAttachments': true, 'isVoice': true},
    });
    expect(voice.preview, isA<LastMessageVoice>());
  });

  testWidgets('the pinned banner shows a pin older than the loaded messages',
      (tester) async {
    when(() => api.get(ApiEndpoints.conversationPinnedMessage('c1')))
        .thenAnswer(
      (_) async => {
        'success': true,
        'data': {
          'id': 'm0',
          'senderId': 'u3',
          'content': 'Doors open at 8',
          'createdAt': '2026-12-20T10:00:00.000Z',
          'attachmentUrls': <String>[],
          'pinnedAt': '2026-12-20T10:05:00.000Z',
        },
      },
    );
    await openChat(tester);

    expect(find.text('Pinned'), findsOneWidget);
    expect(find.text('Doors open at 8'), findsOneWidget);
  });

  testWidgets('no pinned banner when the chat has no pinned message',
      (tester) async {
    when(() => api.get(ApiEndpoints.conversationPinnedMessage('c1')))
        .thenAnswer((_) async => {'success': true, 'data': null});
    await openChat(tester);

    expect(find.text('Pinned'), findsNothing);
  });
}
