import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/blocks/data/blocks_repository.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_chat_page.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_hold.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _MockStorage extends Mock implements StorageService {}

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'me@example.com', name: 'Me'),
      );
}

const _group = Conversation(
  id: 'c1',
  title: 'Rooftop crew',
  contextLabel: null,
  lastMessage: null,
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
  members: [
    ChatMember(id: 'me', name: 'Me'),
    ChatMember(id: 'u2', name: 'Rico Rival'),
    ChatMember(id: 'u3', name: 'Sam Sour'),
  ],
);

ChatMessage _message(String id, String sender, String text) => ChatMessage(
      id: id,
      senderId: sender,
      content: text,
      createdAt: DateTime.now(),
      attachmentUrls: const [],
      isSystem: false,
      isEdited: false,
    );

/// Report and block in a group chat: report someone's message, report or
/// block a member from the members list, and fold away a blocked person's
/// messages.
void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.patch(any(), any())).thenAnswer((_) async => {});
    when(() => api.patch(ApiEndpoints.conversationRead('c1')))
        .thenAnswer((_) async => {});
    when(() => api.post(any(), any())).thenAnswer((_) async => {});
  });

  Future<void> open(
    WidgetTester tester, {
    List<BlockedUser> blocked = const [],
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
          storageServiceProvider.overrideWithValue(storage),
          apiServiceProvider.overrideWithValue(api),
          realtimeServiceProvider.overrideWithValue(null),
          authControllerProvider.overrideWith(_Auth.new),
          messagesRepositoryProvider.overrideWithValue(MessagesRepository(api)),
          blockedUsersProvider.overrideWith((ref) async => blocked),
          conversationsProvider.overrideWith((ref) async => [_group]),
          chatMessagesProvider.overrideWith(
            (ref, id) async => [
              _message('m1', 'u2', 'Sound check is at 5'),
              _message('m2', 'u3', 'Something rude'),
            ],
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MessagesChatPage(conversationId: 'c1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("reports someone else's message", (tester) async {
    await open(tester);

    await tester.longPress(find.text('Something rude'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Report this message'), findsOneWidget);
    await tester.tap(find.text('Harassment or bullying'));
    await tester.pumpAndSettle();

    verify(
      () => api.post(ApiEndpoints.reports, {
        'targetType': 'message',
        'targetId': 'm2',
        'reason': 'Harassment or bullying',
      }),
    ).called(1);
  });

  testWidgets('has no Report on my own message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showMessageHold(
              context,
              message: _message('m3', 'me', 'Mine'),
              mine: true,
            ),
            child: const Text('hold'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('hold'));
    await tester.pumpAndSettle();

    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Report'), findsNothing);
  });

  testWidgets('offers Report on a voice note in a voice-only chat',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showMessageHold(
              context,
              message: _message('m4', 'u2', ''),
              mine: false,
              voiceOnly: true,
            ),
            child: const Text('hold'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('hold'));
    await tester.pumpAndSettle();

    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Reply'), findsNothing);
  });

  testWidgets('blocks a member from the members list', (tester) async {
    await open(tester);

    await tester.tap(find.text('Rooftop crew'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('More for Me'), findsNothing);
    await tester.tap(find.byTooltip('More for Rico Rival'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block Rico Rival'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();

    verify(() => api.post(ApiEndpoints.blocks, {'targetId': 'u2'})).called(1);
  });

  testWidgets('reports a member from the members list', (tester) async {
    await open(tester);

    await tester.tap(find.text('Rooftop crew'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More for Sam Sour'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam'));
    await tester.pumpAndSettle();

    verify(
      () => api.post(ApiEndpoints.reports, {
        'targetType': 'user',
        'targetId': 'u3',
        'reason': 'Spam',
      }),
    ).called(1);
  });

  testWidgets("folds away a blocked person's messages, one tap to show",
      (tester) async {
    await open(tester, blocked: const [BlockedUser(id: 'u3', name: 'Sam')]);

    expect(find.text('Sound check is at 5'), findsOneWidget);
    expect(find.text('Something rude'), findsNothing);
    expect(find.text('Message from someone you blocked'), findsOneWidget);

    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    expect(find.text('Something rude'), findsOneWidget);
    expect(find.text('Message from someone you blocked'), findsNothing);
  });
}
