import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/roles/role_request.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Session extends AuthController {
  _Session(this.roles);

  final List<String> roles;

  @override
  AuthState build() => AuthState(
        user: UserEntity(
          id: 'u1',
          email: 'a@b.co',
          name: 'Ada',
          roleType: roles.where((role) => role != 'eventCoordinator').toList(),
          isEventCoordinator: roles.contains('eventCoordinator'),
        ),
      );
}

void main() {
  late GoRouter router;
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    required List<String> roles,
    List<RoleRequestSummary> requests = const [],
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SafeArea(child: SpaceSwitchButton()),
            ),
          ),
        ),
        GoRoute(
          path: '/space/venue',
          builder: (_, __) => const Scaffold(body: Text('Venue shell')),
        ),
        GoRoute(
          path: '/space/organizer',
          builder: (_, __) => const Scaffold(body: Text('Organizer shell')),
        ),
        GoRoute(
          path: '/roles',
          builder: (_, __) => const Scaffold(body: Text('Become a Foxer')),
        ),
      ],
    );
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(() => _Session(roles)),
        myRoleRequestsProvider.overrideWith((ref) async => requests),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MediaQuery(
          // No fade, so a switch lands at once.
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byType(SpaceSwitchButton));
    await tester.pumpAndSettle();
  }

  testWidgets('the pill draws nothing for a Citizen with no role', (
    tester,
  ) async {
    await pump(tester, roles: const []);

    expect(find.text('Citizen'), findsNothing);
  });

  testWidgets('the sheet lists Citizen and each held space, current marked', (
    tester,
  ) async {
    await pump(tester, roles: const ['venueFoxer', 'eventFoxer']);
    await openSheet(tester);

    expect(find.text('Switch space'), findsOneWidget);
    expect(
      find.text('Your profile, tabs and tools change with the space.'),
      findsOneWidget,
    );
    expect(find.text('Venue'), findsOneWidget);
    expect(find.text('Event'), findsOneWidget);
    // Citizen is where they are: the pill and its row both say so, with a tick.
    expect(find.text('Citizen'), findsNWidgets(2));
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Apply for another role'), findsOneWidget);
  });

  testWidgets('choosing a space switches the whole shell', (tester) async {
    await pump(tester, roles: const ['venueFoxer']);
    await openSheet(tester);

    await tester.tap(find.text('Venue'));
    await tester.pumpAndSettle();

    expect(container.read(activeSpaceProvider), AppSpace.venue);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/space/venue');
    expect(find.text('Venue shell'), findsOneWidget);
  });

  testWidgets('a role waiting for approval is listed and cannot be chosen', (
    tester,
  ) async {
    await pump(
      tester,
      roles: const ['venueFoxer'],
      requests: const [
        RoleRequestSummary(id: 'r1', roleType: 'eventFoxer', status: 'pending'),
        RoleRequestSummary(id: 'r2', roleType: 'eventFoxer', status: 'pending'),
        RoleRequestSummary(
          id: 'r3',
          roleType: 'eventCoordinator',
          status: 'pending',
        ),
      ],
    );
    await openSheet(tester);

    // One row per role: the duplicate Event request folds into one, and a
    // waiting Coordinator request is listed too.
    expect(find.text('Pending'), findsNWidgets(2));
    expect(find.text('Waiting for admin approval'), findsNWidgets(2));

    await tester.tap(find.text('Waiting for admin approval').first);
    await tester.pumpAndSettle();

    expect(container.read(activeSpaceProvider), AppSpace.citizen);
    expect(find.text('Switch space'), findsOneWidget);
  });

  testWidgets('a Coordinator sits under Not a space and opens its shell', (
    tester,
  ) async {
    await pump(tester, roles: const ['venueFoxer', 'eventCoordinator']);
    await openSheet(tester);

    expect(find.text('NOT A SPACE'), findsOneWidget);

    await tester.tap(find.text('Organizer'));
    await tester.pumpAndSettle();

    expect(container.read(activeSpaceProvider), AppSpace.organizer);
    expect(find.text('Organizer shell'), findsOneWidget);
  });

  testWidgets('Apply for another role opens Become a Foxer', (tester) async {
    await pump(tester, roles: const ['venueFoxer']);
    await openSheet(tester);

    await tester.tap(find.text('Apply for another role'));
    await tester.pumpAndSettle();

    expect(find.text('Become a Foxer'), findsOneWidget);
  });
}
