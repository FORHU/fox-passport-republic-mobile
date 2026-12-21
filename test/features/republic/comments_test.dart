import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/widgets/comments_sheet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/voice/data/voice_config.dart';
import 'package:flutter_template/shared/voice/data/voice_recorder.dart';
import 'package:flutter_template/shared/voice/widgets/voice_pill.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _FakeRecorder implements VoiceRecorder {
  @override
  Future<bool> start() async => true;

  @override
  Future<VoiceClip?> stop() async =>
      VoiceClip(bytes: Uint8List.fromList([1, 2, 3]), name: 'voice.m4a');

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}

  @override
  Stream<double> get levels => const Stream.empty();
}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(id: 'me', email: 'a@b.co', name: 'Ada'),
      );
}

Map<String, dynamic> _comment(
  String id, {
  String by = 'someone',
  String name = 'Maria',
  int likes = 0,
  bool liked = false,
  String? updatedAt,
  List<Map<String, dynamic>> replies = const [],
}) =>
    {
      'id': id,
      'content': 'Comment $id',
      'createdAt': '2026-01-01T00:00:00.000Z',
      'updatedAt': updatedAt ?? '2026-01-01T00:00:00.000Z',
      'likesCount': likes,
      'isLikedByMe': liked,
      'author': {'id': by, 'name': name},
      'replies': replies,
    };

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
  });

  group('PostComment', () {
    test('reads likes, whether it was edited, and its replies', () {
      final c = PostComment.fromJson(
        _comment(
          'a',
          likes: 3,
          liked: true,
          updatedAt: '2026-01-02T00:00:00.000Z',
          replies: [_comment('b')],
        ),
      );

      expect(c.likesCount, 3);
      expect(c.isLikedByMe, isTrue);
      expect(c.edited, isTrue);
      expect(c.replies.single.edited, isFalse);
    });
  });

  group('requests', () {
    test('like, edit and delete go where the web sends them', () async {
      when(() => api.post(any(), any())).thenAnswer(
        (_) async => {
          'data': {'liked': true, 'likesCount': 4},
        },
      );
      when(() => api.patch(any(), any())).thenAnswer((_) async => {});
      when(() => api.delete(any(), any())).thenAnswer((_) async => {});
      final repo = RepublicRepository(api);

      final like = await repo.toggleCommentLike('p', 'c');
      await repo.editComment('p', 'c', ' new ');
      await repo.deleteComment('p', 'c');

      expect(like.liked, isTrue);
      expect(like.count, 4);
      verify(() => api.post(ApiEndpoints.feedCommentLike('p', 'c'))).called(1);
      verify(
        () => api.patch(ApiEndpoints.feedComment('p', 'c'), {'content': 'new'}),
      ).called(1);
      verify(() => api.delete(ApiEndpoints.feedComment('p', 'c'))).called(1);
    });
  });

  group('the sheet', () {
    late List<Map<String, dynamic>> comments;
    Map<String, int>? counts;

    Future<void> open(
      WidgetTester tester, {
      String? creatorId,
      bool voiceOn = false,
    }) async {
      when(() => api.get(ApiEndpoints.feedComments('p'))).thenAnswer(
        (_) async => {
          'data': comments,
          if (counts != null) 'counts': counts,
        },
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            republicRepositoryProvider
                .overrideWithValue(RepublicRepository(api)),
            authControllerProvider.overrideWith(_Session.new),
            voiceRequestsOnProvider.overrideWithValue(voiceOn),
            voiceRecorderProvider.overrideWithValue(_FakeRecorder.new),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showCommentsSheet(
                    context,
                    postId: 'p',
                    signedIn: true,
                    creatorId: creatorId,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    setUp(() {
      counts = null;
      comments = [
        _comment('1', replies: [_comment('2', by: 'me', name: 'Ada')]),
        _comment('3', by: 'me', name: 'Ada'),
      ];
    });

    testWidgets(
        'only your own comments have a ⋯; every one takes a reply and '
        'a like', (tester) async {
      await open(tester);

      // Two of the three are Ada's (the reply and comment 3).
      expect(find.byIcon(Icons.more_horiz_rounded), findsNWidgets(2));
      expect(find.text('Reply'), findsNWidgets(3));
      expect(find.byTooltip('Like'), findsNWidgets(3));
      expect(find.text('3 comments'), findsOneWidget);
    });

    testWidgets('All, Voice and Text filter the comments', (tester) async {
      comments = [
        {
          ..._comment('v', name: 'Bianca'),
          'content': '',
          'voice': {
            'url': 'https://x.test/v.m4a',
            'durationMs': 9000,
            'waveform': [0.2, 0.8, 0.5],
            'transcript': 'Who wants to split a table?',
          },
        },
        _comment('t', name: 'Kai'),
      ];
      counts = {'all': 86, 'voice': 31, 'text': 55};
      await open(tester);

      expect(find.text('All 86'), findsOneWidget);
      expect(find.text('Voice 31'), findsOneWidget);
      expect(find.text('Text 55'), findsOneWidget);
      expect(find.text('Comment t'), findsOneWidget);

      await tester.tap(find.text('Voice 31'));
      await tester.pumpAndSettle();
      expect(find.text('Comment t'), findsNothing);
      expect(find.text('Bianca'), findsOneWidget);

      await tester.tap(find.text('Text 55'));
      await tester.pumpAndSettle();
      expect(find.text('Comment t'), findsOneWidget);
      expect(find.text('Bianca'), findsNothing);
    });

    testWidgets('no voice comments, no filters', (tester) async {
      await open(tester);

      expect(find.textContaining('Voice '), findsNothing);
    });

    testWidgets("the post's author is marked Creator", (tester) async {
      comments = [
        _comment('1', by: 'host', name: 'Hana'),
        _comment('2'),
      ];
      await open(tester, creatorId: 'host');

      expect(find.text('Creator'), findsOneWidget);
    });

    testWidgets('shows one reply, and the rest on asking', (tester) async {
      comments = [
        _comment(
          '1',
          replies: [_comment('2'), _comment('3'), _comment('4')],
        ),
      ];
      await open(tester);

      expect(find.text('Comment 2'), findsOneWidget);
      expect(find.text('Comment 3'), findsNothing);
      await tester.tap(find.text('View 2 more replies'));
      await tester.pumpAndSettle();
      expect(find.text('Comment 3'), findsOneWidget);
      expect(find.text('Comment 4'), findsOneWidget);
      // The list scrolls; the button can sit just below the fold.
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(find.text('Hide replies'), findsOneWidget);
    });

    testWidgets('a long press opens the menu, which copies the text', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await open(tester);

      await tester.longPress(find.text('Comment 1'));
      await tester.pumpAndSettle();
      expect(find.text('SEND IN MESSAGES'), findsOneWidget);
      // Not your comment: no Edit or Delete.
      expect(find.text('Delete comment'), findsNothing);

      await tester.ensureVisible(find.text('Copy text'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy text'));
      await tester.pumpAndSettle();
      expect(copied, 'Comment 1');
      expect(find.text('Comment copied'), findsOneWidget);
    });

    testWidgets('liking shows at once and uses the count the server gives', (
      tester,
    ) async {
      when(() => api.post(any(), any())).thenAnswer(
        (_) async => {
          'data': {'liked': true, 'likesCount': 7},
        },
      );
      await open(tester);

      await tester.tap(find.byTooltip('Like').first);
      await tester.pumpAndSettle();

      expect(find.text('7'), findsOneWidget);
      verify(
        () => api.post(ApiEndpoints.feedCommentLike('p', '1')),
      ).called(1);
    });

    testWidgets('shows one drag handle, not two', (tester) async {
      await open(tester);

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints ==
                  const BoxConstraints.tightFor(width: 44, height: 5),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Reply and Share are buttons, 24px or taller', (tester) async {
      await open(tester);

      final reply = find.widgetWithText(TextButton, 'Reply');
      final share = find.widgetWithText(TextButton, 'Share');
      expect(reply, findsNWidgets(3));
      expect(share, findsNWidgets(3));
      expect(tester.getSize(reply.first).height, greaterThanOrEqualTo(24));
    });

    testWidgets('the like button says whether it is liked', (tester) async {
      when(() => api.post(any(), any())).thenAnswer(
        (_) async => {
          'data': {'liked': true, 'likesCount': 7},
        },
      );
      await open(tester);
      IconButton like() => tester.widget<IconButton>(
            find
                .ancestor(
                  of: find.byTooltip('Like').first,
                  matching: find.byType(IconButton),
                )
                .first,
          );
      expect(like().isSelected, isFalse);

      await tester.tap(find.byTooltip('Like').first);
      await tester.pumpAndSettle();

      expect(like().isSelected, isTrue);
    });

    testWidgets('names and comments use the type scale', (tester) async {
      await open(tester);

      final author = tester.widget<Text>(find.text('Maria').first).style!;
      final body = tester.widget<Text>(find.text('Comment 1')).style!;
      expect(author.fontSize, 13);
      expect(body.height, 1.45);
    });

    testWidgets('a failed load says so and offers Try again', (tester) async {
      when(() => api.get(ApiEndpoints.feedComments('p')))
          .thenThrow(Exception('offline'));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            republicRepositoryProvider
                .overrideWithValue(RepublicRepository(api)),
            authControllerProvider.overrideWith(_Session.new),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () =>
                      showCommentsSheet(context, postId: 'p', signedIn: true),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text("We couldn't load this right now."), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('a refused like is taken back', (tester) async {
      when(() => api.post(any(), any())).thenThrow(Exception('no'));
      await open(tester);

      await tester.tap(find.byTooltip('Like').first);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_rounded), findsNothing);
    });

    testWidgets('Reply says who, and sends the comment as the parent', (
      tester,
    ) async {
      when(() => api.post(any(), any())).thenAnswer((_) async => {});
      await open(tester);

      await tester.tap(find.text('Reply').first);
      await tester.pumpAndSettle();
      expect(find.text('Replying to Maria'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Thanks!');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      verify(
        () => api.post(
          ApiEndpoints.feedComments('p'),
          {'content': 'Thanks!', 'parentId': '1'},
        ),
      ).called(1);
      expect(find.text('Replying to Maria'), findsNothing);
    });

    testWidgets('Edit fills the field and saves over the comment', (
      tester,
    ) async {
      when(() => api.patch(any(), any())).thenAnswer((_) async => {});
      await open(tester);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit').last);
      await tester.pumpAndSettle();

      expect(find.text('Editing your comment'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Comment 3',
      );

      await tester.enterText(find.byType(TextField), 'Changed');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      verify(
        () => api.patch(
          ApiEndpoints.feedComment('p', '3'),
          {'content': 'Changed'},
        ),
      ).called(1);
    });

    testWidgets('Delete asks first, then removes it', (tester) async {
      when(() => api.delete(any(), any())).thenAnswer((_) async => {});
      await open(tester);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded).last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Delete comment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete comment'));
      await tester.pumpAndSettle();
      verifyNever(() => api.delete(any(), any()));

      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      verify(() => api.delete(ApiEndpoints.feedComment('p', '3'))).called(1);
    });

    testWidgets('no comments says so and invites the first one', (
      tester,
    ) async {
      comments = [];
      await open(tester);

      expect(find.text('No comments yet'), findsOneWidget);
      expect(find.text('Be the first to say something'), findsOneWidget);
    });

    testWidgets('a voice comment has no Copy text or Edit in its menu', (
      tester,
    ) async {
      comments = [
        {
          ..._comment('v', by: 'me', name: 'Ada'),
          'content': '',
          'voice': {
            'url': 'https://x.test/v.m4a',
            'durationMs': 9000,
            'waveform': [0.2, 0.8, 0.5],
          },
        },
      ];
      await open(tester);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();

      // The quote plays the note, in the row and in the menu.
      expect(find.byType(VoicePill), findsNWidgets(2));
      expect(find.text('Copy text'), findsNothing);
      expect(find.text('Edit'), findsNothing);
      await tester.ensureVisible(find.text('Delete comment'));
      expect(find.text('Delete comment'), findsOneWidget);
    });

    testWidgets('closing with a voice comment not sent asks first', (
      tester,
    ) async {
      await open(tester, voiceOn: true);

      await tester.tap(find.byIcon(Icons.mic_rounded));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      // Recording ticks, so steps are pumped rather than settled.
      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Discard voice comment?'), findsOneWidget);

      await tester.tap(find.text('Keep'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('3 comments'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Discard'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('3 comments'), findsNothing);
    });
  });
}
