import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/domain/post.dart';
import 'package:flutter_template/features/republic/presentation/pages/republic_page.dart';
import 'package:flutter_template/features/republic/presentation/widgets/post_card.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: 'me',
          email: 'a@b.co',
          name: 'Ada',
          roleType: ['venueFoxer'],
        ),
      );
}

Map<String, dynamic> _post(String id, [String content = 'Post']) => {
      'id': id,
      'content': '$content $id',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'author': {'id': 'u', 'name': 'Maria'},
    };

void main() {
  late _MockApi api;
  late ProviderContainer container;

  setUp(() {
    api = _MockApi();
    container = ProviderContainer(
      overrides: [
        republicRepositoryProvider.overrideWithValue(RepublicRepository(api)),
      ],
    );
    addTearDown(container.dispose);
    when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
      (_) async => {
        'data': [_post('1')],
        'nextCursor': null,
      },
    );
  });

  Map<String, dynamic> lastQuery() {
    final calls = verify(
      () => api.get(any(), query: captureAny(named: 'query')),
    ).captured;
    return (calls.last as Map).cast<String, dynamic>();
  }

  group('the request', () {
    test('Partners asks for its tab; no search by default', () async {
      await RepublicRepository(api).feed(tab: 'partners');

      final q = lastQuery();
      expect(q['tab'], 'partners');
      expect(q.containsKey('search'), isFalse);
    });

    test('a search is sent along', () async {
      await RepublicRepository(api).feed(search: '#bonfire');

      expect(lastQuery()['search'], '#bonfire');
    });

    test('an empty search is not sent', () async {
      await RepublicRepository(api).feed(search: '');

      expect(lastQuery().containsKey('search'), isFalse);
    });
  });

  group('the list', () {
    test('a search reloads it, and the next page keeps the search', () async {
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'data': [_post('1')],
          'nextCursor': 'c2',
        },
      );
      final sub = container.listen(feedControllerProvider(null), (_, __) {});
      addTearDown(sub.close);
      await container.read(feedControllerProvider(null).future);

      container.read(feedSearchProvider.notifier).set('  bonfire ');
      await container.read(feedControllerProvider(null).future);
      clearInteractions(api);
      await container.read(feedControllerProvider(null).notifier).loadMore();

      final q = lastQuery();
      expect(q['search'], 'bonfire');
      expect(q['cursor'], 'c2');
    });

    test('Saved is not searched', () async {
      container.read(feedSearchProvider.notifier).set('x');
      const tab = RepublicRepository.savedTab;
      final sub = container.listen(feedControllerProvider(tab), (_, __) {});
      addTearDown(sub.close);

      await container.read(feedControllerProvider(tab).future);

      expect(lastQuery().containsKey('search'), isFalse);
    });
  });

  group('screens', () {
    Future<void> pumpPage(WidgetTester tester) async {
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
            home: const RepublicPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the sections are an always-visible chip row', (tester) async {
      await pumpPage(tester);

      for (final label in ['All', 'Community', 'Marketplace', 'Partners']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      // The old menus are gone (HANDOFF Phase 5).
      expect(find.byTooltip('Filter by section'), findsNothing);
      expect(find.byTooltip('Sort posts'), findsNothing);
    });

    // app#308: For you (the default) or Recent, like the web.
    testWidgets('the sort chip toggles For you and Recent', (tester) async {
      await pumpPage(tester);
      expect(find.text('For you'), findsOneWidget);

      await tester.tap(find.text('For you'));
      await tester.pumpAndSettle();
      expect(find.text('Recent'), findsOneWidget);
      final queries = verify(
        () => api.get(ApiEndpoints.feed, query: captureAny(named: 'query')),
      ).captured.cast<Map<String, dynamic>>();
      expect(queries.first['mode'], 'foryou');
      expect(queries.last['mode'], 'recent');
    });

    testWidgets('the header is title, search and no Saved', (tester) async {
      await pumpPage(tester);

      expect(find.text('Republic'), findsOneWidget);
      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsNothing);
      expect(find.text('Saved'), findsNothing);
      // No Posts | Reels switch: videos are watched from Home.
      expect(find.text('Reels'), findsNothing);
      expect(find.text("What's on your mind?"), findsOneWidget);
    });

    for (final width in [320.0, 360.0, 412.0]) {
      testWidgets('the header and chips fit at $width wide', (tester) async {
        tester.view
          ..physicalSize = Size(width, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpPage(tester);

        final search = tester.getRect(find.byTooltip('Search the Republic'));
        expect(search.right, lessThanOrEqualTo(width));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('choosing a section opens it, and All clears it', (
      tester,
    ) async {
      await pumpPage(tester);
      clearInteractions(api);

      await tester.tap(find.text('Partners'));
      await tester.pumpAndSettle();
      expect(lastQuery()['tab'], 'partners');

      clearInteractions(api);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(lastQuery().containsKey('tab'), isFalse);
    });

    testWidgets('the search icon stays a magnifier while the field shows', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();

      // The field has its own clear button; the header does not add a
      // second, crossed-out icon.
      expect(find.byIcon(Icons.search_off_rounded), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.byIcon(Icons.search_rounded), findsWidgets);
    });

    testWidgets('searching asks for the words, and an empty answer says so', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {'data': <Object>[], 'nextCursor': null},
      );
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(lastQuery()['search'], 'zzz');
      expect(find.text('No posts match “zzz”.'), findsOneWidget);

      await tester.tap(find.text('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('No posts match “zzz”.'), findsNothing);
    });

    testWidgets('search results are compact rows with related tags', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'data': [
            {
              'id': 'p1',
              'content': 'Sunset drinks #rooftop #sunset',
              'author': {'id': 'a1', 'name': 'Ada'},
              'reactionCounts': [
                {'type': 'love', 'count': 3},
              ],
            },
          ],
          'nextCursor': null,
        },
      );
      await tester.enterText(find.byType(TextField), '#rooftop');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('1 post tagged #rooftop'), findsOneWidget);
      expect(find.text('Ada'), findsOneWidget);
      expect(find.textContaining('3 reactions'), findsOneWidget);
      // Follow tag is not offered: there is no API for it.
      expect(find.textContaining('Follow'), findsNothing);
      expect(find.text('RELATED TAGS'), findsOneWidget);
      expect(find.text('#sunset'), findsOneWidget);
      // While searching, the header is back and the field.
      expect(find.byTooltip('Close search'), findsOneWidget);
    });

    testWidgets('a tapped hashtag is handed back with its #', (tester) async {
      String? tapped;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PostCard(
              post: Post.fromJson(_post('1', 'Join the #bonfire tonight')),
              onLike: () {},
              onComments: () {},
              onHashtag: (t) => tapped = t,
            ),
          ),
        ),
      );

      final text = tester.widget<RichText>(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('#bonfire'),
        ),
      );
      TextSpan? tag;
      text.text.visitChildren((span) {
        if (span is TextSpan && span.text == '#bonfire') tag = span;
        return true;
      });
      (tag!.recognizer! as TapGestureRecognizer).onTap!();

      expect(tapped, '#bonfire');
    });
  });
}
