import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/passport/data/passport_repository.dart';
import 'package:flutter_template/features/passport/domain/entities/passport_summary.dart';
import 'package:flutter_template/features/passport/presentation/pages/passport_page.dart';
import 'package:flutter_template/features/profile/presentation/pages/citizen_profile_page.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/citizens/citizen_profile.dart';
import 'package:flutter_template/shared/citizens/citizen_repository.dart';
import 'package:flutter_template/shared/follow/follow_repository.dart';
import 'package:flutter_template/shared/follow/follow_status.dart';
import 'package:flutter_template/shared/matches/match_request_item.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements StorageService {}

class _MockApi extends Mock implements ApiService {}

class _Session extends AuthController {
  @override
  AuthState build() => const AuthState(
        user: UserEntity(
          id: 'u1',
          email: 'fox@example.com',
          name: 'Fox Partner',
          username: 'fox_partner',
          roleType: ['eventFoxer', 'investor'],
        ),
      );
}

class _Follows extends FollowRepository {
  _Follows() : super(_MockApi());

  @override
  Future<FollowStatus> status(String userId) async => const FollowStatus();
}

/// The same pieces the route puts under the Passport's top bar.
Widget _profile(BuildContext context, PassportSummary? summary) =>
    CitizenProfileView(
      userId: 'u1',
      overrides: summary == null
          ? null
          : CitizenOverrides(
              stamps: summary.stamps.length,
              badges: summary.badges.where((b) => b.earned).length,
            ),
      extraTabs: [
        CitizenExtraTab(
          label: 'Saved',
          locked: true,
          builder: (_) => const PassportSavedTab(),
        ),
      ],
    );

Future<GoRouter> _open(
  WidgetTester tester, {
  Size size = const Size(360, 800),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final storage = _MockStorage();
  when(storage.readUserModel).thenReturn(null);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const PassportPage(bodyBuilder: _profile),
      ),
      GoRoute(
        path: RouteNames.republicSaved,
        builder: (_, __) => const Scaffold(body: Text('SAVED SCREEN')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, __) => null,
      overrides: [
        availableSpacesProvider.overrideWithValue(const [AppSpace.citizen]),
        storageServiceProvider.overrideWithValue(storage),
        authControllerProvider.overrideWith(_Session.new),
        followRepositoryProvider.overrideWithValue(_Follows()),
        passportProvider.overrideWith((ref) async => PassportSummary.sample()),
        myMatchRequestsProvider
            .overrideWith((ref) async => <MatchRequestItem>[]),
        citizenProfileProvider.overrideWith(
          (ref, id) async => CitizenProfile.tryParse({
            'id': 'u1',
            'name': 'Fox Partner',
            'username': 'fox_partner',
            'roleType': ['eventFoxer', 'investor'],
          })!,
        ),
        citizenCountsProvider.overrideWith((ref, id) async => null),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('the Passport is your profile under your handle', (
    tester,
  ) async {
    await _open(tester);

    // The top bar: your handle in the middle and the ☰ menu.
    expect(find.text('@fox_partner'), findsOneWidget);
    expect(find.byTooltip('Passport menu'), findsOneWidget);
    // The card others see, with no level or XP.
    expect(find.text('Fox Partner'), findsOneWidget);
    expect(find.textContaining('Level'), findsNothing);
    expect(find.textContaining('XP'), findsNothing);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Share profile'), findsOneWidget);
    // Yours leads with your stamps, counted from your Passport.
    expect(find.text('Stamps 2'), findsOneWidget);
    expect(find.textContaining('Badges '), findsOneWidget);
    // The old pill row and the Matches and Earn tabs are gone.
    expect(find.text('Progress'), findsNothing);
    expect(find.text('Matches'), findsNothing);
    expect(find.text('Earn'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the ☰ menu holds your tools', (tester) async {
    await _open(tester);

    await tester.tap(find.byTooltip('Passport menu'));
    await tester.pumpAndSettle();

    // Who you are, with your QR code a tap away.
    expect(find.text('@fox_partner · Citizen'), findsOneWidget);
    expect(find.byTooltip('My QR code'), findsOneWidget);
    for (final label in [
      'YOURS ONLY',
      'Wallet',
      'Rewards',
      'My places',
      'Match requests',
      'GROW',
      'Become a Foxer',
      'Host, list a venue, gear or talent',
      'ACCOUNT',
      'Settings and privacy',
      'Help',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Saved is a locked tab that says only you see it', (
    tester,
  ) async {
    await _open(tester);

    // Not a top bar button.
    expect(find.byTooltip('Saved'), findsNothing);
    final saved = find.text('\u{1F512} Saved');
    await tester.ensureVisible(saved);
    await tester.tap(saved);
    await tester.pumpAndSettle();

    expect(find.text('Only you can see what you saved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a narrow phone and scrolls to the end', (tester) async {
    await _open(tester, size: const Size(320, 640));

    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
