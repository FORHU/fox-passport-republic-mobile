import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/matches/match_request_item.dart';
import 'package:flutter_template/shared/realtime/realtime_service.dart';
import 'package:flutter_template/shared/tour/citizen_tour.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/shared/widgets/main_layout.dart';
import 'package:flutter_template/theme/tokens/fox_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Two tabs and a pushed screen inside the first, laid out as the app is.
GoRouter _router({ShellPopups? popups}) => GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              MainLayout(navigationShell: shell, popups: popups),
          branches: [
            StatefulShellBranch(
              observers: popups == null ? null : [ShellPopupObserver(popups)],
              routes: [
                GoRoute(path: '/', builder: (_, __) => const _Tab('home')),
                GoRoute(
                  path: '/notifications',
                  builder: (_, __) => const Text('NOTIFICATIONS'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/republic',
                  builder: (_, __) => const _Tab('republic'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/tickets',
                  builder: (_, __) => const _Tab('tickets'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/messages',
                  builder: (_, __) => const _Tab('messages'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/passport',
                  builder: (_, __) => const _Tab('passport'),
                ),
              ],
            ),
          ],
        ),
      ],
    );

/// A tab with a text box, so lost state shows up as lost text.
class _Tab extends StatelessWidget {
  const _Tab(this.name);

  final String name;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: TextField(key: Key('field-$name')));
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    // The first-run tour has been seen, so these tests see the bare shell.
    SharedPreferences.setMockInitialValues({'citizenTourSeen.anon': true});
    prefs = await SharedPreferences.getInstance();
  });

  Widget app(
    GoRouter router, {
    List<MatchRequestItem> requests = const [],
  }) =>
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          realtimeServiceProvider.overrideWithValue(null),
          conversationsProvider.overrideWith((ref) async => const []),
          myMatchRequestsProvider.overrideWith((ref) async => requests),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );

  testWidgets('switching tabs keeps what was typed in each one', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(app(router));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('field-home')), 'draft one');
    router.go('/republic');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-republic')), 'sky hall');

    router.go('/');
    await tester.pumpAndSettle();
    expect(find.text('draft one'), findsOneWidget);

    router.go('/republic');
    await tester.pumpAndSettle();
    expect(find.text('sky hall'), findsOneWidget);
  });

  testWidgets('a screen opened in one tab is still open when you come back', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(app(router));
    await tester.pumpAndSettle();

    unawaited(router.push('/notifications'));
    await tester.pumpAndSettle();
    expect(find.text('NOTIFICATIONS'), findsOneWidget);

    // Through the bottom bar, as a user would.
    await tester.tap(find.byTooltip('Republic'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();

    expect(find.text('NOTIFICATIONS'), findsOneWidget);
  });

  testWidgets('tapping the tab you are on returns to its first screen', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(app(router));
    await tester.pumpAndSettle();

    unawaited(router.push('/notifications'));
    await tester.pumpAndSettle();
    expect(find.text('NOTIFICATIONS'), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();

    expect(find.text('NOTIFICATIONS'), findsNothing);
    expect(find.byKey(const Key('field-home')), findsOneWidget);
  });

  testWidgets('the bar has the five destinations, Bookings among them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(_router()));
    await tester.pumpAndSettle();

    const labels = ['Home', 'Republic', 'Bookings', 'Messages', 'Passport'];
    for (final label in labels) {
      // Named for screen readers, but icons only on screen.
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      expect(find.text(label), findsNothing, reason: label);
    }
    expect(find.bySemanticsLabel('Map'), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Home')),
      matchesSemantics(
        label: 'Home',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('the open tab is drawn in primaryStrong, the rest muted', (
    tester,
  ) async {
    await tester.pumpWidget(app(_router()));
    await tester.pumpAndSettle();

    Color? colorOf(FaIconData icon) => tester
        .widget<FaIcon>(
          find.byWidgetPredicate((w) => w is FaIcon && w.icon == icon.data),
        )
        .color;
    expect(colorOf(FontAwesomeIcons.solidHouse), FoxColors.light.primaryStrong);
    expect(colorOf(FontAwesomeIcons.solidUser), FoxColors.light.muted);
  });

  testWidgets('the bar fades out and lets taps through under a tab sheet', (
    tester,
  ) async {
    final popups = ShellPopups();
    await tester.pumpWidget(app(_router(popups: popups)));
    await tester.pumpAndSettle();

    double opacity() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byType(FoxBottomNav),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(opacity(), 1);

    unawaited(
      showModalBottomSheet<void>(
        context: tester.element(find.byKey(const Key('field-home'))),
        builder: (_) => const SizedBox(height: 200, child: Text('SHEET')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('SHEET'), findsOneWidget);
    expect(opacity(), 0);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('SHEET'), findsNothing);
    expect(opacity(), 1);
  });

  testWidgets('a new shell shows the bar even if the last one had a sheet', (
    tester,
  ) async {
    // The old shell went away with a sheet still counted as open.
    final popups = ShellPopups()..open.value = 1;
    await tester.pumpWidget(app(_router(popups: popups)));
    await tester.pumpAndSettle();

    expect(popups.open.value, 0);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.byType(FoxBottomNav),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity,
      1,
    );
  });

  MatchRequestItem request({required bool accepted, num total = 0}) =>
      MatchRequestItem.tryParse({
        'id': 'b-${accepted ? 'a' : 'w'}',
        'status': 'pending',
        'totalAmount': total,
        'startAt': '2099-12-20T10:00:00.000Z',
        'payments': const <Object>[],
        'event': {
          'id': 'e',
          'name': 'Match with Garden Birthday',
          'requestStatus': accepted ? 'approved' : 'pending',
        },
      })!;

  testWidgets('Bookings badge counts what needs the person', (tester) async {
    await tester.pumpWidget(
      app(
        _router(),
        requests: [
          request(accepted: true, total: 18000),
          request(accepted: false),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // One accepted request waiting for payment; the open one does not count.
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('no badge when nothing needs the person', (tester) async {
    await tester.pumpWidget(app(_router()));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsNothing);
  });

  group('the first-run tour', () {
    Future<void> freshAccount() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    }

    testWidgets('plays once on the first sign-in, one card per tab', (
      tester,
    ) async {
      await freshAccount();
      await tester.pumpWidget(app(_router()));
      await tester.pumpAndSettle();

      expect(find.text("Find what's on"), findsOneWidget);
      expect(find.text('1 of 5'), findsOneWidget);

      for (final title in [
        'Join the conversation',
        'Your tickets live here',
        'Talk to Foxers',
        'Your progress',
      ]) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget, reason: title);
      }
      expect(find.text('5 of 5'), findsOneWidget);

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text("Find what's on"), findsNothing);
      expect(prefs.getBool('citizenTourSeen.anon'), isTrue);
    });

    testWidgets('does not come back by itself once it was seen', (
      tester,
    ) async {
      await freshAccount();
      await tester.pumpWidget(app(_router()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // A fresh start of the app, same account and device.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(_router()));
      await tester.pumpAndSettle();

      expect(find.text("Find what's on"), findsNothing);
    });

    testWidgets('skipping counts as seen', (tester) async {
      await freshAccount();
      await tester.pumpWidget(app(_router()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text("Find what's on"), findsNothing);
      expect(prefs.getBool('citizenTourSeen.anon'), isTrue);
    });

    testWidgets('asking for it again plays it even when it was seen', (
      tester,
    ) async {
      await tester.pumpWidget(app(_router()));
      await tester.pumpAndSettle();
      expect(find.text("Find what's on"), findsNothing);

      ProviderScope.containerOf(tester.element(find.byType(MainLayout)))
          .read(citizenTourRestartProvider.notifier)
          .ask();
      await tester.pumpAndSettle();

      expect(find.text("Find what's on"), findsOneWidget);
    });

    testWidgets('waits for the Home tab', (tester) async {
      await freshAccount();
      final router = _router()..go('/republic');
      await tester.pumpWidget(app(router));
      await tester.pumpAndSettle();

      expect(find.text("Find what's on"), findsNothing);
    });
  });
}
