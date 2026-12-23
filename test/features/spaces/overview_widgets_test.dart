import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/rewards/data/rewards_repository.dart';
import 'package:flutter_template/features/rewards/domain/wallet.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/first_steps_card.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/overview_header.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_home_widgets.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

class _Session extends AuthController {
  _Session(this.roles, this.name);

  final List<String> roles;
  final String name;

  @override
  AuthState build() => AuthState(
        user: UserEntity(
          id: 'u1',
          email: 'u1@example.com',
          name: name,
          roleType: roles,
        ),
      );
}

Widget _app(
  Widget child, {
  List<String> roles = const ['venueFoxer'],
  String name = '',
  WalletSummary? wallet,
}) {
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _Session(roles, name)),
      // No wallet unless a test gives one, so nothing reaches the network.
      walletProvider.overrideWith((ref) async {
        if (wallet == null) throw Exception('no wallet');
        return wallet;
      }),
    ],
    child: MaterialApp(
      theme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('FirstStepsCard', () {
    testWidgets('counts the steps done and opens the next one', (
      tester,
    ) async {
      var opened = '';
      await tester.pumpWidget(
        _app(
          FirstStepsCard(
            steps: [
              const FirstStep(label: 'List a venue', done: true),
              FirstStep(
                label: 'Connect payouts',
                done: false,
                onTap: () => opened = 'payouts',
              ),
              FirstStep(
                label: 'Approve a partner',
                done: false,
                onTap: () => opened = 'partner',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Getting started'), findsOneWidget);
      expect(find.text('1 of 3 steps done'), findsOneWidget);
      // One third, shown in the ring once it has settled.
      expect(find.text('33%'), findsOneWidget);

      await tester.tap(find.text('Connect payouts'));
      expect(opened, 'payouts');
    });

    testWidgets('does not show once every step is done', (tester) async {
      await tester.pumpWidget(
        _app(
          const FirstStepsCard(
            steps: [FirstStep(label: 'List a venue', done: true)],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Getting started'), findsNothing);
    });

    testWidgets('a step already done is not tappable', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          FirstStepsCard(
            steps: [
              FirstStep(label: 'Done step', done: true, onTap: () => taps++),
              const FirstStep(label: 'Next step', done: false),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Done step'));
      expect(taps, 0);
    });
  });

  group('ProgressRing', () {
    testWidgets('counts up from zero while it fills', (tester) async {
      await tester.pumpWidget(_app(const ProgressRing(value: 0.5)));
      expect(find.text('0%'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 600));
      final midway = find.text('0%');
      expect(midway, findsNothing);

      await tester.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
    });

    testWidgets('shows the final value at once with reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _app(const ProgressRing(value: 0.5)),
        ),
      );

      expect(find.text('50%'), findsOneWidget);
    });
  });

  group('OverviewGreeting', () {
    testWidgets('greets by first name and shows no role chip', (tester) async {
      await tester.pumpWidget(
        _app(
          const OverviewGreeting(),
          roles: const ['venueFoxer', 'eventFoxer'],
          name: 'Ada Lovelace',
        ),
      );
      await tester.pump();

      // The greeting uses the first name only (morning, afternoon or evening).
      expect(find.textContaining(', Ada'), findsOneWidget);
      expect(find.textContaining('Lovelace'), findsNothing);
      expect(find.text('Venue Foxer'), findsNothing);
      expect(find.textContaining('+'), findsNothing);
    });

    test('says morning before noon, afternoon before 5 pm, then evening', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(overviewGreeting(l10n, 'Ada', 0), 'Good morning, Ada');
      expect(overviewGreeting(l10n, 'Ada', 11), 'Good morning, Ada');
      expect(overviewGreeting(l10n, 'Ada', 12), 'Good afternoon, Ada');
      expect(overviewGreeting(l10n, 'Ada', 16), 'Good afternoon, Ada');
      expect(overviewGreeting(l10n, 'Ada', 17), 'Good evening, Ada');
      expect(overviewGreeting(l10n, '', 9), 'Welcome back');
    });

    testWidgets('has nothing to name when there is no name', (tester) async {
      await tester.pumpWidget(_app(const OverviewGreeting()));
      await tester.pump();

      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('shows no rank, level or Tokens', (
      tester,
    ) async {
      const wallet = WalletSummary(
        coins: 1240,
        pendingCoins: 0,
        totalEarnedCoins: 1240,
        history: [],
      );
      await tester.pumpWidget(
        _app(
          const OverviewGreeting(),
          name: 'Ada',
          wallet: wallet,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Veteran · Level 12'), findsNothing);
      expect(find.text('1,240'), findsNothing);
    });

    testWidgets('shows nothing about progress when there is no wallet', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const OverviewGreeting(), name: 'Ada'),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Level'), findsNothing);
      expect(find.textContaining(', Ada'), findsOneWidget);
    });
  });

  group('NeedsYouCard', () {
    testWidgets('shows what waits, its eyebrow and one main button', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        _app(
          NeedsYouCard(
            title: '2 requests need an answer',
            text: 'Answer in 3 days or they expire.',
            action: 'Review requests',
            onAction: () => opened++,
          ),
        ),
      );
      expect(find.text('2 requests need an answer'), findsOneWidget);
      expect(find.text('NEEDS YOU'), findsOneWidget);
      await tester.tap(find.text('Review requests'));
      expect(opened, 1);
    });
  });

  group('DateTileRow', () {
    testWidgets('shows the day, what it is and its status, and taps', (
      tester,
    ) async {
      var tapped = 0;
      await tester.pumpWidget(
        _app(
          DateTileRow(
            weekday: 'SAT',
            day: '26',
            title: 'Golden Hour Rooftop',
            subtitle: 'Capitol Rooftop · 6 PM',
            status: const Text('Confirmed'),
            today: true,
            onTap: () => tapped++,
          ),
        ),
      );
      expect(find.text('SAT'), findsOneWidget);
      expect(find.text('26'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      await tester.tap(find.text('Golden Hour Rooftop'));
      expect(tapped, 1);
    });
  });
}
