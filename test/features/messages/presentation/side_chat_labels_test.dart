import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_page.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Conversation _chat(
  String id,
  String title, {
  bool group = true,
  String? sideOf,
  bool closed = false,
  DateTime? at,
}) =>
    Conversation(
      id: id,
      title: title,
      contextLabel: null,
      lastMessage: 'Hello',
      lastMessageIsMine: false,
      lastMessageAt: at ?? DateTime.now().subtract(const Duration(minutes: 2)),
      unreadCount: 0,
      isGroup: group,
      isInbox: false,
      inboxType: null,
      isPinned: false,
      isMuted: false,
      status: 'accepted',
      isIncomingRequest: false,
      otherUserId: group ? null : 'u2',
      otherUserVerified: false,
      otherUserRoles: const [],
      foxerEventId: sideOf == null ? null : 'e-$sideOf',
      foxerEventName: sideOf,
      isClosed: closed,
    );

/// Side chats in the chat list: each names its event, has a filter of its
/// own for whoever is in one, and is found by its event's name.
void main() {
  Future<void> open(WidgetTester tester, List<Conversation> chats) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
          currentUserIdProvider.overrideWithValue(null),
          conversationsProvider.overrideWith((ref) async => chats),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MessagesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final eventChat = _chat('c1', 'Rooftop night');
  final sideChat = _chat('c2', 'Sound crew', sideOf: 'Rooftop night');
  final closedSide = _chat(
    'c3',
    'Old crew',
    sideOf: 'Harvest fair',
    closed: true,
    at: DateTime.now(),
  );

  testWidgets('a side chat names its event', (tester) async {
    await open(tester, [eventChat, sideChat]);

    expect(find.text('Foxers chat · Rooftop night'), findsOneWidget);
  });

  testWidgets('a closed side chat says so and sits below the open ones',
      (tester) async {
    await open(tester, [closedSide, eventChat, sideChat]);

    expect(find.text('Closed · Harvest fair'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Old crew')).dy,
      greaterThan(tester.getTopLeft(find.text('Sound crew')).dy),
    );
  });

  testWidgets('Foxers shows only side chats, and Groups leaves them out',
      (tester) async {
    await open(tester, [eventChat, sideChat]);

    await tester.tap(find.text('Foxers'));
    await tester.pumpAndSettle();
    expect(find.text('Sound crew'), findsOneWidget);
    expect(find.text('Rooftop night'), findsNothing);

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    expect(find.text('Rooftop night'), findsOneWidget);
    expect(find.text('Sound crew'), findsNothing);
  });

  testWidgets('has no Foxers filter for someone in no side chat',
      (tester) async {
    await open(tester, [eventChat, _chat('c4', 'Ana', group: false)]);

    expect(find.text('Foxers'), findsNothing);
    expect(find.text('Groups'), findsOneWidget);
  });

  testWidgets("finds a side chat by its event's name", (tester) async {
    await open(tester, [_chat('c5', 'Ana', group: false), sideChat]);

    await tester.tap(find.byTooltip('Search messages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'rooftop');
    await tester.pumpAndSettle();
    expect(find.text('Sound crew'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);
  });
}
