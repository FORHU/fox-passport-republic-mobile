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
import 'package:flutter_template/features/messages/presentation/pages/messages_page.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// A time of day today. Tests that expect the "TODAY" separator must not
/// depend on the calendar date they happen to run on.
DateTime _todayAt(int hour, [int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day, hour, minute);
}

class _MockApiService extends Mock implements ApiService {}

class _MockStorageService extends Mock implements StorageService {}

class _TestAuthController extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'user-1', email: 'test@example.com', name: 'Test'),
      );
}

Conversation _conversation({
  String id = 'conversation-1',
  bool group = false,
  bool request = false,
  bool noPreview = false,
  bool sentPost = false,
  bool pinned = false,
  String title = 'Rico Rival',
}) =>
    Conversation(
      id: id,
      title: group ? 'Planning group' : title,
      contextLabel: 'Sky Hall · Sat 17 Oct',
      lastMessage: sentPost
          ? ''
          : noPreview
              ? null
              : 'Sound check is at 5, see you there',
      lastMessageIsMine: sentPost,
      lastMessageHasPost: sentPost,
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 2)),
      unreadCount: 2,
      isGroup: group,
      isInbox: false,
      inboxType: null,
      isPinned: pinned,
      isMuted: false,
      status: request ? 'pending' : 'accepted',
      isIncomingRequest: request,
      otherUserId: 'user-2',
      otherUserVerified: true,
      otherUserRoles: const ['eventFoxer'],
      otherUserOnline: true,
    );

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void main() {
  testWidgets('shows API conversation context, preview, and unread count', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith(
            (ref) async => [_conversation()],
          ),
        ],
        child: _app(const MessagesPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Rico Rival'), findsOneWidget);
    expect(find.text('Sky Hall · Sat 17 Oct'), findsOneWidget);
    expect(find.text('Sound check is at 5, see you there'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every row ends its time at the same edge', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith(
            (ref) async => [
              _conversation(title: 'Al'),
              _conversation(id: 'conversation-2', title: 'Rico Rival Junior'),
            ],
          ),
        ],
        child: _app(const MessagesPage()),
      ),
    );
    await tester.pumpAndSettle();

    final times = find.text('2m');
    expect(times, findsNWidgets(2));
    expect(
      tester.getTopRight(times.first).dx,
      tester.getTopRight(times.last).dx,
    );
  });

  testWidgets('a pending request with no preview says who wants to message', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith(
            (ref) async => [_conversation(request: true, noPreview: true)],
          ),
        ],
        child: _app(const MessagesPage()),
      ),
    );
    await tester.pumpAndSettle();

    // On All, requests wait in one row at the top.
    expect(find.text('1 message request'), findsOneWidget);
    expect(find.text('Rico Rival'), findsOneWidget);
    expect(find.text('Wants to message you'), findsNothing);

    await tester.tap(find.byKey(const Key('inbox-requests-row')));
    await tester.pumpAndSettle();

    expect(find.textContaining("won't know you've seen"), findsOneWidget);
    expect(find.text('Rico Rival'), findsOneWidget);
    expect(find.text('Wants to message you'), findsOneWidget);
    expect(find.text('Message request'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pinned chats sit under PINNED, the rest under ALL CHATS', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith(
            (ref) async => [
              _conversation(id: 'a', title: 'Ana Pin', pinned: true),
              _conversation(id: 'b', title: 'Ben Rest'),
            ],
          ),
        ],
        child: _app(const MessagesPage()),
      ),
    );
    await tester.pumpAndSettle();

    final pinned = tester.getTopLeft(find.text('PINNED')).dy;
    final all = tester.getTopLeft(find.text('ALL CHATS')).dy;
    final ana = tester.getTopLeft(find.text('Ana Pin')).dy;
    expect(ana, inInclusiveRange(pinned, all));
    expect(tester.getTopLeft(find.text('Ben Rest')).dy, greaterThan(all));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a search with no match says so', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith(
            (ref) async => [_conversation()],
          ),
        ],
        child: _app(const MessagesPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search messages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('No conversations match.'), findsOneWidget);
  });

  testWidgets('a post sent without text reads "Sent a post" (api#514)', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith(
            (ref) async => [_conversation(sentPost: true)],
          ),
        ],
        child: _app(const MessagesPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('You: Sent a post'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters group conversations', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith(
            (ref) async => [_conversation(), _conversation(group: true)],
          ),
        ],
        child: _app(const MessagesPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();

    expect(find.text('Planning group'), findsOneWidget);
    expect(find.text('Rico Rival'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders chat messages and sends text through the API', (
    tester,
  ) async {
    final api = _MockApiService();
    final storage = _MockStorageService();
    when(storage.readUserModel).thenReturn(null);
    when(
      () => api.patch(ApiEndpoints.conversationRead('conversation-1')),
    ).thenAnswer((_) async => {'success': true});
    when(
      () => api.post(
        ApiEndpoints.conversationMessages('conversation-1'),
        {'content': 'Perfect, thanks'},
      ),
    ).thenAnswer((_) async => {'success': true});
    final messageRepository = MessagesRepository(api);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          storageServiceProvider.overrideWithValue(storage),
          realtimeServiceProvider.overrideWithValue(null),
          authControllerProvider.overrideWith(_TestAuthController.new),
          messagesRepositoryProvider.overrideWithValue(messageRepository),
          conversationsProvider.overrideWith((ref) async => [_conversation()]),
          chatMessagesProvider.overrideWith(
            (ref, id) async => [
              ChatMessage(
                id: 'message-1',
                senderId: 'user-2',
                content: 'Hi, I am coordinating your night at Sky Hall.',
                createdAt: _todayAt(14),
                attachmentUrls: const [],
                isSystem: false,
                isEdited: false,
                replyToContent: 'Can we add a photographer?',
                reactions: const [
                  MessageReaction(emoji: '👍', count: 1),
                ],
              ),
              ChatMessage(
                id: 'message-2',
                senderId: 'user-1',
                content: 'Perfect, thanks',
                createdAt: _todayAt(14, 2),
                attachmentUrls: const [],
                isSystem: false,
                isEdited: false,
                isRead: true,
              ),
            ],
          ),
        ],
        child: _app(
          MessagesChatPage(
            conversationId: 'conversation-1',
            conversation: _conversation(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Hi, I am coordinating your night at Sky Hall.'),
      findsOneWidget,
    );
    expect(find.text('Event Foxer · Online'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('Can we add a photographer?'), findsOneWidget);
    expect(find.text('👍 1'), findsOneWidget);
    expect(find.text('Seen'), findsOneWidget);
    // Icon-only buttons say what they do.
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.byTooltip('Attach a photo'), findsOneWidget);
    expect(find.byTooltip('Send message'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Perfect, thanks');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    verify(
      () => api.post(
        ApiEndpoints.conversationMessages('conversation-1'),
        {'content': 'Perfect, thanks'},
      ),
    ).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('accepts an incoming request before showing the composer', (
    tester,
  ) async {
    final api = _MockApiService();
    final storage = _MockStorageService();
    when(storage.readUserModel).thenReturn(null);
    when(
      () => api.patch(ApiEndpoints.conversationRead('conversation-1')),
    ).thenAnswer((_) async => {'success': true});
    when(
      () => api.post(ApiEndpoints.conversationAccept('conversation-1')),
    ).thenAnswer((_) async => {'success': true});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          storageServiceProvider.overrideWithValue(storage),
          realtimeServiceProvider.overrideWithValue(null),
          messagesRepositoryProvider.overrideWithValue(MessagesRepository(api)),
          conversationsProvider.overrideWith(
            (ref) async => [
              _conversation(request: true),
            ],
          ),
          chatMessagesProvider.overrideWith((ref, id) async => const []),
        ],
        child: _app(
          MessagesChatPage(
            conversationId: 'conversation-1',
            conversation: _conversation(request: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accept'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(
      find.text(
        "Rico Rival wants to message you. They won't know you've seen this "
        'until you accept.',
      ),
      findsOneWidget,
    );
    expect(find.text('Decline'), findsOneWidget);
    expect(find.text('View profile'), findsOneWidget);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    verify(
      () => api.post(ApiEndpoints.conversationAccept('conversation-1')),
    ).called(1);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
