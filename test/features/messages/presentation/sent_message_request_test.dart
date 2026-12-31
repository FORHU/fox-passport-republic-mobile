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

Conversation _conversation() => const Conversation(
      id: 'c1',
      title: 'Rico Rival',
      contextLabel: null,
      lastMessage: null,
      lastMessageIsMine: false,
      lastMessageAt: null,
      unreadCount: 0,
      isGroup: false,
      isInbox: false,
      inboxType: null,
      isPinned: false,
      isMuted: false,
      status: 'pending',
      isIncomingRequest: false,
      otherUserId: 'u2',
      otherUserVerified: true,
      otherUserRoles: [],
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

/// A Foxer's message request to a Citizen: after its one message, the
/// composer waits for the Citizen to accept or reply.
void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.patch(any(), any())).thenAnswer((_) async => {});
    when(() => api.patch(ApiEndpoints.conversationRead('c1')))
        .thenAnswer((_) async => {});
  });

  Future<void> open(WidgetTester tester, List<ChatMessage> messages) async {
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
          realtimeServiceProvider.overrideWithValue(null),
          authControllerProvider.overrideWith(_Auth.new),
          messagesRepositoryProvider.overrideWithValue(MessagesRepository(api)),
          conversationsProvider.overrideWith((ref) async => [_conversation()]),
          chatMessagesProvider.overrideWith((ref, id) async => messages),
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

  TextField field(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField));

  testWidgets('lets me write the first message of my request', (tester) async {
    await open(tester, const []);

    expect(find.textContaining('Waiting for Rico Rival'), findsNothing);
    expect(field(tester).enabled, isTrue);
  });

  testWidgets('waits for them once my message is in', (tester) async {
    await open(tester, [_message('m1', 'me', 'Hi! Want our New Year lineup?')]);

    expect(
      find.text(
        'Waiting for Rico Rival to accept your message request. '
        'You can send more once they do.',
      ),
      findsOneWidget,
    );
    expect(field(tester).enabled, isFalse);
  });

  testWidgets('tells me when the server says the request still waits',
      (tester) async {
    when(() => api.post(ApiEndpoints.conversationMessages('c1'), any()))
        .thenThrow(
      const UnauthorizedException(
        'Wait for them to accept your message request.',
        code: 'REQUEST_PENDING',
      ),
    );
    await open(tester, const []);

    await tester.enterText(find.byType(TextField), 'Hello?');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(
      find.text("They haven't accepted your message request yet."),
      findsOneWidget,
    );
  });
}
