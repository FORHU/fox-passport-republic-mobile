import 'package:flutter/material.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/shared/voice/open_chat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements MessagesRepository {}

void main() {
  late _Repo repo;
  setUp(() => repo = _Repo());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () =>
                      openChatWithUser(context, repo.startWithUser, 'u1'),
                  child: const Text('go'),
                ),
              ),
            ),
            GoRoute(
              path: '/voice/card/:userId',
              builder: (_, s) => Text('card ${s.pathParameters['userId']}'),
            ),
            GoRoute(
              path: '/messages/:id',
              builder: (_, s) => Text('chat ${s.pathParameters['id']}'),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens the chat the server returns', (tester) async {
    when(() => repo.startWithUser('u1')).thenAnswer((_) async => 'c9');
    await open(tester);
    expect(find.text('chat c9'), findsOneWidget);
  });

  testWidgets('two citizens with no chat land on the Voice card',
      (tester) async {
    when(() => repo.startWithUser('u1')).thenThrow(
      const UnauthorizedException(
        'Send a voice request first.',
        statusCode: 403,
        code: 'VOICE_REQUEST_REQUIRED',
      ),
    );
    await open(tester);
    expect(find.text('card u1'), findsOneWidget);
  });
}
