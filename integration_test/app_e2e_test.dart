import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/app.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/routes/app_routes.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _testEmail = String.fromEnvironment(
  'E2E_EMAIL',
  defaultValue: 'admin@example.com',
);
// No default: the account's password is given at run time and never
// committed (--dart-define=E2E_PASSWORD=...).
const _testPassword = String.fromEnvironment('E2E_PASSWORD');

/// Pumps bounded frames so screens with live animations or spinners never hang.
Future<void> _pumpFrames(
  WidgetTester tester, {
  int frames = 6,
  Duration step = const Duration(milliseconds: 250),
}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(step);
  }
}

/// Polls until [predicate] returns true or [timeout] elapses.
Future<bool> _waitUntil(
  WidgetTester tester,
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (predicate()) return true;
  }
  return predicate();
}

/// Navigates via [goRouterProvider] and asserts the screen renders cleanly
/// with zero uncaught Flutter exceptions.
Future<void> _visitRoute(
  WidgetTester tester,
  ProviderContainer container,
  String location, {
  int settleFrames = 5,
}) async {
  container.read(goRouterProvider).go(location);
  await _pumpFrames(tester, frames: settleFrames);
  final error = tester.takeException();
  expect(error, isNull, reason: 'Uncaught exception on route "$location"');
}

/// Boots [MyApp] with real SharedPreferences and returns its container.
Future<ProviderContainer> _launchApp(
  WidgetTester tester,
  SharedPreferences prefs,
) async {
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MyApp(),
    ),
  );
  await _pumpFrames(tester, frames: 8);
  return container;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;

  setUpAll(() async {
    if (_testPassword.isEmpty) {
      throw StateError(
        'Set E2E_PASSWORD with --dart-define: the test signs in for real.',
      );
    }
    await dotenv.load(fileName: '.env.prod');
    AppConfig.instance = AppConfig.fromEnvironment();
    prefs = await SharedPreferences.getInstance();
  });

  group('FoxPassport Mobile Full Feature E2E', () {
    testWidgets('01 — Unauthenticated welcome, login, register & forgot UI', (
      tester,
    ) async {
      await StorageService(prefs).clearSession();
      await prefs.remove('welcome_seen');

      final container = await _launchApp(tester, prefs);
      expect(tester.takeException(), isNull);

      // Welcome carousel renders on first launch.
      expect(
        container
            .read(goRouterProvider)
            .routerDelegate
            .currentConfiguration
            .uri
            .path,
        RouteNames.welcome,
      );

      // Mark welcome seen and visit Login, Register, Forgot Password.
      await container.read(storageServiceProvider).setWelcomeSeen();
      await _visitRoute(tester, container, RouteNames.login);
      expect(find.byType(TextFormField), findsAtLeastNWidgets(2));

      // Empty form submit stays on /login without throwing.
      final buttons = find.byType(ElevatedButton);
      if (buttons.evaluate().isNotEmpty) {
        await tester.tap(buttons.first);
        await _pumpFrames(tester, frames: 3);
      }
      expect(tester.takeException(), isNull);

      await _visitRoute(tester, container, RouteNames.register);
      await _visitRoute(tester, container, RouteNames.forgotPassword);
    });

    testWidgets('02 — Live sign-in as all-roles account ($_testEmail)', (
      tester,
    ) async {
      await StorageService(prefs).setWelcomeSeen();
      await StorageService(prefs).setOnboardingSeen();
      await StorageService(prefs).setLocationPromptSeen();

      final container = await _launchApp(tester, prefs);
      await _visitRoute(tester, container, RouteNames.login);

      final fields = find.byType(TextFormField);
      expect(fields, findsAtLeastNWidgets(2));
      await tester.enterText(fields.at(0), _testEmail);
      await tester.enterText(fields.at(1), _testPassword);
      await tester.pump(const Duration(milliseconds: 200));

      final loginSuccess = await container
          .read(authControllerProvider.notifier)
          .login(_testEmail, _testPassword);
      expect(
        loginSuccess,
        isTrue,
        reason: 'Login failed: ${container.read(authControllerProvider).error}',
      );

      final authed = await _waitUntil(
        tester,
        () => container.read(authControllerProvider).isAuthenticated,
      );
      expect(authed, isTrue);

      // Ensure onboarding/location gates are marked so all spaces are open.
      await container.read(storageServiceProvider).setOnboardingSeen();
      await container.read(storageServiceProvider).setLocationPromptSeen();
      await container
          .read(activeSpaceProvider.notifier)
          .select(AppSpace.citizen);
      await _visitRoute(tester, container, RouteNames.home, settleFrames: 8);
      expect(tester.takeException(), isNull);
    });

    testWidgets('03 — Citizen discovery, feed, bookings & messages', (
      tester,
    ) async {
      final container = await _launchApp(tester, prefs);
      final ready = await _waitUntil(
        tester,
        () => container.read(authControllerProvider).isAuthenticated,
      );
      expect(ready, isTrue);
      await container
          .read(activeSpaceProvider.notifier)
          .select(AppSpace.citizen);

      const routes = [
        RouteNames.home,
        RouteNames.search,
        RouteNames.allCategories,
        RouteNames.publicEvents,
        RouteNames.republic,
        RouteNames.republicSaved,
        RouteNames.republicCompose,
        RouteNames.tickets,
        RouteNames.ticketsRequests,
        RouteNames.ticketsCalendar,
        RouteNames.messages,
      ];
      for (final route in routes) {
        await _visitRoute(tester, container, route);
      }
    });

    testWidgets('04 — Passport, profile, gamification, rewards & settings', (
      tester,
    ) async {
      final container = await _launchApp(tester, prefs);
      final ready = await _waitUntil(
        tester,
        () => container.read(authControllerProvider).isAuthenticated,
      );
      expect(ready, isTrue);

      const routes = [
        RouteNames.passport,
        RouteNames.passportBadges,
        RouteNames.profile,
        RouteNames.profileEdit,
        RouteNames.people,
        RouteNames.identity,
        RouteNames.wallet,
        RouteNames.rewards,
        RouteNames.achievements,
        RouteNames.milestones,
        RouteNames.challenges,
        RouteNames.leaderboard,
        RouteNames.perksMine,
        RouteNames.perksOffered,
        RouteNames.howItWorks,
        RouteNames.notifications,
        RouteNames.settings,
        RouteNames.changePassword,
        RouteNames.blockedUsers,
        RouteNames.roles,
        RouteNames.publicRequests,
      ];
      for (final route in routes) {
        await _visitRoute(tester, container, route);
      }
    });

    testWidgets('05 — Venue Foxer space & Venue Studio', (tester) async {
      final container = await _launchApp(tester, prefs);
      final ready = await _waitUntil(
        tester,
        () => container.read(authControllerProvider).isAuthenticated,
      );
      expect(ready, isTrue);

      await container.read(activeSpaceProvider.notifier).select(AppSpace.venue);
      const routes = [
        RouteNames.spaceVenue,
        RouteNames.spaceVenueVenues,
        RouteNames.spaceVenueCalendar,
        RouteNames.spaceVenueEarnings,
        RouteNames.spaceVenueMore,
        RouteNames.spaceVenueStudio,
        RouteNames.spaceVenueRequests,
        RouteNames.spaceVenuePartners,
        RouteNames.spaceVenuePromotions,
        RouteNames.spaceVenueOpenPackages,
        RouteNames.spaceVenueCheckIn,
      ];
      for (final route in routes) {
        await _visitRoute(tester, container, route);
      }
    });

    testWidgets('06 — Event Foxer space & Event Studio', (tester) async {
      final container = await _launchApp(tester, prefs);
      final ready = await _waitUntil(
        tester,
        () => container.read(authControllerProvider).isAuthenticated,
      );
      expect(ready, isTrue);

      await container.read(activeSpaceProvider.notifier).select(AppSpace.event);
      const routes = [
        RouteNames.spaceEvent,
        RouteNames.spaceEventList,
        RouteNames.spaceEventCalendar,
        RouteNames.spaceEventEarnings,
        RouteNames.spaceEventMore,
        RouteNames.spaceEventStudio,
        RouteNames.spaceBidEvents,
        RouteNames.spaceEventPartners,
        RouteNames.spaceEventCheckIn,
        RouteNames.spaceTeamEvents,
        RouteNames.spaceEventMessages,
        RouteNames.spaceEventOpenPackages,
      ];
      for (final route in routes) {
        await _visitRoute(tester, container, route);
      }
    });

    testWidgets('07 — Provider spaces (Gear & Services) & Listing Studios', (
      tester,
    ) async {
      final container = await _launchApp(tester, prefs);
      final ready = await _waitUntil(
        tester,
        () => container.read(authControllerProvider).isAuthenticated,
      );
      expect(ready, isTrue);

      await container.read(activeSpaceProvider.notifier).select(AppSpace.gear);
      final gearRoutes = [
        ProviderKind.gear.root,
        ProviderKind.gear.listings,
        ProviderKind.gear.calendar,
        ProviderKind.gear.earnings,
        ProviderKind.gear.more,
        ProviderKind.gear.requests,
        ProviderKind.gear.openPackages,
        ProviderKind.gear.studio,
      ];
      for (final route in gearRoutes) {
        await _visitRoute(tester, container, route);
      }

      await container
          .read(activeSpaceProvider.notifier)
          .select(AppSpace.services);
      final serviceRoutes = [
        ProviderKind.services.root,
        ProviderKind.services.listings,
        ProviderKind.services.calendar,
        ProviderKind.services.earnings,
        ProviderKind.services.more,
        ProviderKind.services.requests,
        ProviderKind.services.slots,
        ProviderKind.services.studio,
      ];
      for (final route in serviceRoutes) {
        await _visitRoute(tester, container, route);
      }
    });

    // Event Coordinator is a Provider specialty (api#527), not a role of its
    // own: heldRolesProvider (lib/features/spaces/data/active_space.dart)
    // lists 'organizer' exactly when the API reports the person as an Event
    // Coordinator, so the Organizer space is the Coordinator space. The test
    // selects it directly; it checks the screens, not who may open them.
    testWidgets('08 — Event Coordinator space & clean sign-out', (
      tester,
    ) async {
      final container = await _launchApp(tester, prefs);
      final ready = await _waitUntil(
        tester,
        () => container.read(authControllerProvider).isAuthenticated,
      );
      expect(ready, isTrue);

      await container
          .read(activeSpaceProvider.notifier)
          .select(AppSpace.organizer);
      const routes = [
        RouteNames.spaceOrganizer,
        RouteNames.spaceOrganizerCalendar,
        RouteNames.spaceOrganizerCheckIn,
        RouteNames.spaceOrganizerMessages,
        RouteNames.spaceOrganizerMore,
        RouteNames.spaceOrganizerInvitations,
      ];
      for (final route in routes) {
        await _visitRoute(tester, container, route);
      }

      // Reset to Citizen and sign out cleanly.
      await container
          .read(activeSpaceProvider.notifier)
          .select(AppSpace.citizen);
      await container.read(authControllerProvider.notifier).logout();
      await _pumpFrames(tester);

      expect(container.read(authControllerProvider).isAuthenticated, isFalse);
      expect(tester.takeException(), isNull);
    });
  });
}
