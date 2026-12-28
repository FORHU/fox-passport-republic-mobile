import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/messages/domain/entities/chat_message.dart';
import 'package:flutter_template/features/messages/presentation/widgets/chat/voice_chat.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/voice/domain/voice_note.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

ChatMessage _message({bool read = false}) => ChatMessage(
      id: 'm1',
      senderId: 'u',
      content: '',
      attachmentUrls: const [],
      isSystem: false,
      isEdited: false,
      createdAt: DateTime(2026, 12, 18, 14, 42),
      isRead: read,
      voice: const VoiceNote(
        id: 'v1',
        url: 'https://example.com/v.m4a',
        duration: Duration(seconds: 8),
        waveform: [0.2, 0.6, 0.9, 0.4, 0.7, 0.3],
      ),
    );

Future<void> _pump(WidgetTester tester, Widget bubble) => tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Center(child: bubble)),
        ),
      ),
    );

Finder get _dot => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle,
    );

void main() {
  testWidgets('the bubble is 220 by 44 with the tail on the sender side', (
    tester,
  ) async {
    await _pump(tester, VoiceChatBubble(message: _message(), isMine: true));
    final pill =
        tester.widgetList<Container>(find.byType(Container)).firstWhere(
              (c) => c.constraints?.maxWidth == 220,
            );
    expect(pill.constraints?.maxHeight, 44);
    final mine =
        (pill.decoration! as BoxDecoration).borderRadius! as BorderRadius;
    expect(mine.bottomRight, const Radius.circular(6));
    expect(mine.bottomLeft, const Radius.circular(22));

    await _pump(tester, VoiceChatBubble(message: _message(), isMine: false));
    final theirs = tester
        .widgetList<Container>(find.byType(Container))
        .firstWhere((c) => c.constraints?.maxWidth == 220);
    final radius =
        (theirs.decoration! as BoxDecoration).borderRadius! as BorderRadius;
    expect(radius.bottomLeft, const Radius.circular(6));
  });

  testWidgets('my note says Sent, then Heard once they played it', (
    tester,
  ) async {
    await _pump(tester, VoiceChatBubble(message: _message(), isMine: true));
    expect(find.textContaining('Sent', findRichText: true), findsOneWidget);
    expect(find.textContaining('Heard', findRichText: true), findsNothing);

    await _pump(
      tester,
      VoiceChatBubble(message: _message(read: true), isMine: true),
    );
    expect(find.textContaining('Heard', findRichText: true), findsOneWidget);
    expect(find.textContaining('Sent', findRichText: true), findsNothing);
  });

  testWidgets('a new note from them has a red dot until it is played', (
    tester,
  ) async {
    await _pump(
      tester,
      VoiceChatBubble(message: _message(), isMine: false, unheard: true),
    );
    expect(_dot, findsOneWidget);

    await _pump(tester, VoiceChatBubble(message: _message(), isMine: false));
    expect(_dot, findsNothing);
  });

  testWidgets('no speed chip until the note plays', (tester) async {
    await _pump(tester, VoiceChatBubble(message: _message(), isMine: false));
    expect(find.text('1x'), findsNothing);
  });
}
