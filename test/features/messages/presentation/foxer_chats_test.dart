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
import 'package:flutter_template/features/messages/presentation/pages/foxer_chats_page.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_chat_page.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/chat_members_sheet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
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

/// A Foxers-only side chat of event ev1, as the API sends it.
Conversation sideChat({String role = 'owner', bool closed = false}) =>
    Conversation.fromJson({
      'id': 's1',
      'isGroup': true,
      'name': 'Load-in crew',
      'myRole': role,
      'voiceOnly': false,
      'foxerEvent': {'id': 'ev1', 'name': 'Rooftop night'},
      'closed': closed,
      'createdAt': '2026-12-01T00:00:00Z',
      'participants': [
        {'id': 'org', 'name': 'Olga', 'role': 'admin'},
        {'id': 'u2', 'name': 'Ben', 'role': 'member'},
        if (role != 'owner') {'id': 'ana', 'name': 'Ana', 'role': 'owner'},
      ],
    });

/// The event's group chat, as one of its Foxers or a citizen sees it.
Conversation eventChat({String role = 'admin'}) => Conversation.fromJson({
      'id': 'c1',
      'isGroup': true,
      'name': 'Rooftop night',
      'bookingId': 'b1',
      'voiceOnly': role == 'member',
      'myRole': role,
      'eventId': 'ev1',
      'createdAt': '2026-12-01T00:00:00Z',
      'participants': [
        {'id': 'org', 'name': 'Olga', 'role': 'owner'},
      ],
    });

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.post(any(), any())).thenAnswer((_) async => {});
    when(() => api.patch(any(), any())).thenAnswer((_) async => {});
    when(() => api.patch(any())).thenAnswer((_) async => {});
    when(() => api.get(ApiEndpoints.eventFoxers('ev1'))).thenAnswer(
      (_) async => {
        'data': [
          {
            'id': 'org',
            'name': 'Olga',
            'kinds': ['organizer'],
          },
          {
            'id': 'me',
            'name': 'Me',
            'kinds': ['team'],
          },
          {
            'id': 'u2',
            'name': 'Ben',
            'kinds': ['venue'],
          },
        ],
      },
    );
  });

  Future<void> pump(
    WidgetTester tester,
    Widget app, {
    required Conversation chat,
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
          conversationsProvider.overrideWith((ref) async => [chat]),
          chatMessagesProvider.overrideWith(
            (ref, id) async => [
              ChatMessage(
                id: 'm1',
                senderId: 'u2',
                content: 'Doors at six',
                createdAt: DateTime.now(),
                attachmentUrls: const [],
                isSystem: false,
                isEdited: false,
              ),
            ],
          ),
        ],
        child: app is MaterialApp
            ? app
            : MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: app,
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  MaterialApp routed(GoRouter router) => MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      );

  group('Conversation', () {
    test('reads a side chat and who can run it', () {
      final owner = sideChat();
      expect(owner.isFoxerChat, isTrue);
      expect(owner.foxerEventId, 'ev1');
      expect(owner.foxerEventName, 'Rooftop night');
      expect(owner.canManageFoxerChat, isTrue);
      expect(owner.isVoiceOnly, isFalse);
      expect(sideChat(role: 'member').canManageFoxerChat, isFalse);
      expect(sideChat(closed: true).canManageFoxerChat, isFalse);
      expect(eventChat().isFoxerChat, isFalse);
    });
  });

  group('the side chat', () {
    Future<void> open(WidgetTester tester, Conversation chat) => pump(
          tester,
          MessagesChatPage(conversationId: 's1', conversation: chat),
          chat: chat,
        );

    testWidgets('is typed and names its event', (tester) async {
      await open(tester, sideChat(role: 'member'));

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Rooftop night'), findsOneWidget);
    });

    testWidgets('is read-only once the event is over', (tester) async {
      await open(tester, sideChat(closed: true));

      expect(find.byType(TextField), findsNothing);
      expect(
        find.text('The event is over. This chat is read-only.'),
        findsOneWidget,
      );
    });

    testWidgets('lets its starter add Foxers and take out all but them',
        (tester) async {
      await open(tester, sideChat());
      await tester.tap(find.text('Load-in crew').first);
      await tester.pumpAndSettle();

      final sheet = find.byType(ChatMembersSheet);
      expect(
        find.descendant(of: sheet, matching: find.byTooltip('Add Foxers')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: sheet,
          matching: find.byTooltip('Take out of chat'),
        ),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: sheet, matching: find.text('Organizer')),
        findsOneWidget,
      );
    });

    testWidgets("a member can't change who is in it", (tester) async {
      await open(tester, sideChat(role: 'member'));
      await tester.tap(find.text('Load-in crew').first);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Add Foxers'), findsNothing);
      expect(find.byTooltip('Take out of chat'), findsNothing);
      expect(find.text('Started this chat'), findsOneWidget);
    });
  });

  group("the event chat's menu", () {
    Future<void> openMenu(WidgetTester tester, Conversation chat) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) =>
                MessagesChatPage(conversationId: 'c1', conversation: chat),
          ),
          GoRoute(
            path: RouteNames.foxerChatsPattern,
            builder: (_, state) =>
                Text('side chats of ${state.pathParameters['eventId']}'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await pump(tester, routed(router), chat: chat);
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
    }

    testWidgets("opens the event's Foxers chats for its Foxers",
        (tester) async {
      await openMenu(tester, eventChat());

      await tester.tap(find.text('Foxers chats'));
      await tester.pumpAndSettle();

      expect(find.text('side chats of ev1'), findsOneWidget);
    });

    testWidgets("doesn't offer them to a citizen", (tester) async {
      await openMenu(tester, eventChat(role: 'member'));

      expect(find.text('Foxers chats'), findsNothing);
    });
  });

  group('the Foxers chats page', () {
    testWidgets('lists the side chats, with closed ones marked',
        (tester) async {
      when(() => api.get(ApiEndpoints.eventFoxerChats('ev1'))).thenAnswer(
        (_) async => {
          'data': [
            {
              'id': 's1',
              'isGroup': true,
              'name': 'Load-in crew',
              'foxerEvent': {'id': 'ev1', 'name': 'Rooftop night'},
              'closed': true,
              'createdAt': '2026-12-01T00:00:00Z',
            },
          ],
        },
      );
      await pump(
        tester,
        const FoxerChatsPage(eventId: 'ev1'),
        chat: sideChat(),
      );

      expect(find.text('Load-in crew'), findsOneWidget);
      expect(find.text('Closed'), findsOneWidget);
    });

    testWidgets('starts one with a name and the Foxers picked', (tester) async {
      when(() => api.get(ApiEndpoints.eventFoxerChats('ev1')))
          .thenAnswer((_) async => {'data': <Object>[]});
      when(() => api.post(ApiEndpoints.eventFoxerChats('ev1'), any()))
          .thenAnswer(
        (_) async => {
          'data': {'id': 'new1'},
        },
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const FoxerChatsPage(eventId: 'ev1'),
          ),
          GoRoute(
            path: RouteNames.chat('new1'),
            builder: (_, __) => const Text('the new chat'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await pump(tester, routed(router), chat: sideChat());

      expect(
        find.text('No Foxers chats yet. Start one for part of the team.'),
        findsOneWidget,
      );
      await tester.tap(find.text('New Foxers chat'));
      await tester.pumpAndSettle();

      // I'm not offered to myself; the others show what they are.
      expect(find.byKey(const ValueKey('foxer-me')), findsNothing);
      expect(find.text('Organizer'), findsOneWidget);
      expect(find.text('Venue'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('foxer-chat-name')),
        'Load-in crew',
      );
      await tester.tap(find.byKey(const ValueKey('foxer-u2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start chat'));
      await tester.pumpAndSettle();

      verify(
        () => api.post(ApiEndpoints.eventFoxerChats('ev1'), {
          'name': 'Load-in crew',
          'memberIds': ['u2'],
        }),
      ).called(1);
      expect(find.text('the new chat'), findsOneWidget);
    });
  });
}
