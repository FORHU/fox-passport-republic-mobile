import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_chat_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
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

Conversation _group({bool readOnly = true}) => Conversation(
      id: 'c1',
      title: 'Old crew',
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
      otherUserRoles: const [],
      isReadOnly: readOnly,
      members: const [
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

/// A group made before groups were for Foxers only, that I'm in as a
/// citizen: I read it and can leave it, but there is no message box.
void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.patch(any(), any())).thenAnswer((_) async => {});
    when(() => api.patch(ApiEndpoints.conversationRead('c1')))
        .thenAnswer((_) async => {});
    when(() => api.delete(any())).thenAnswer((_) async => {});
  });

  Future<void> open(WidgetTester tester, Conversation chat) async {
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
          conversationsProvider.overrideWith((ref) async => [chat]),
          chatMessagesProvider.overrideWith(
            (ref, id) async => [_message('m1', 'u2', 'See you Saturday')],
          ),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/chat',
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => const Text('inbox'),
                routes: [
                  GoRoute(
                    path: 'chat',
                    builder: (_, __) =>
                        const MessagesChatPage(conversationId: 'c1'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the messages and why there is no message box',
      (tester) async {
    await open(tester, _group());

    expect(find.text('See you Saturday'), findsOneWidget);
    expect(
      find.text(
        'Group chats are for Foxers now. You can still read this chat or '
        'leave it.',
      ),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('leaves the group from the menu', (tester) async {
    await open(tester, _group());

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave group'));
    await tester.pumpAndSettle();
    expect(
      find.text("Leave this group? You won't see its messages again."),
      findsOneWidget,
    );
    await tester.tap(find.text('Leave group').last);
    await tester.pumpAndSettle();

    verify(
      () => api.delete(ApiEndpoints.conversationParticipant('c1', 'me')),
    ).called(1);
    expect(find.text('inbox'), findsOneWidget);
  });

  testWidgets('keeps the message box and no Leave for a Foxer', (tester) async {
    await open(tester, _group(readOnly: false));

    expect(find.byType(TextField), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Leave group'), findsNothing);
  });
}
