import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_template/features/republic/presentation/pages/republic_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  _Session(this.user);

  final UserEntity? user;

  @override
  AuthState build() => AuthState(user: user);
}

UserEntity _user({List<String> roles = const [], String system = 'user'}) =>
    UserEntity(
      id: 'me',
      email: 'a@b.co',
      name: 'Ada',
      roleType: roles,
      systemRole: system,
    );

void main() {
  setUpAll(() => AppConfig.instance = const AppConfig.dev());

  test('venue, provider and event Foxers, Partners and admins may post', () {
    for (final role in [
      'venueFoxer',
      'providerFoxer',
      'eventFoxer',
      'investor',
    ]) {
      expect(_user(roles: [role]).canPostOnRepublic, isTrue, reason: role);
    }
    expect(_user(system: 'admin').canPostOnRepublic, isTrue);
  });

  test('a Citizen, an organizer alone and a secretary may not', () {
    expect(_user().canPostOnRepublic, isFalse);
    expect(_user(roles: ['organizer']).canPostOnRepublic, isFalse);
    expect(_user(system: 'admin_secretary').canPostOnRepublic, isFalse);
  });

  Future<void> open(WidgetTester tester, UserEntity? user) async {
    final api = _MockApi();
    when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
      (_) async => {
        'data': [
          {
            'id': 'p1',
            'content': 'Come to the bonfire',
            'tab': 'community',
            'createdAt': DateTime.now().toUtc().toIso8601String(),
            'likesCount': 0,
            'commentsCount': 0,
            'author': {'id': 'a', 'name': 'Bea'},
          },
        ],
        'nextCursor': null,
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          republicRepositoryProvider.overrideWithValue(RepublicRepository(api)),
          authControllerProvider.overrideWith(() => _Session(user)),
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

  const composer = "What's on your mind?";

  testWidgets('a Citizen reads and shares, but is offered no way to post', (
    tester,
  ) async {
    await open(tester, _user());

    expect(find.text('Come to the bonfire'), findsOneWidget);
    expect(find.text(composer), findsNothing);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Repost'), findsNothing);
    expect(find.text('SEND IN MESSAGES'), findsOneWidget);
  });

  testWidgets('a Citizen gets no post button on Reels', (tester) async {
    await open(tester, _user());

    await tester.tap(find.text('Reels'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Post a reel'), findsNothing);
    expect(find.text('Post a reel'), findsNothing);
  });

  testWidgets('a Foxer can compose and repost', (tester) async {
    await open(tester, _user(roles: ['eventFoxer']));

    expect(find.text(composer), findsOneWidget);
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Repost'), findsOneWidget);
  });

  testWidgets('signed out, the composer is still there to ask them in', (
    tester,
  ) async {
    await open(tester, null);

    expect(find.text(composer), findsOneWidget);
  });
}
