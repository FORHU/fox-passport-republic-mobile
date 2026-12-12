import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/gamification/data/achievements_repository.dart';
import 'package:flutter_template/features/gamification/data/milestones_repository.dart';
import 'package:flutter_template/features/gamification/domain/achievements.dart';
import 'package:flutter_template/features/gamification/domain/milestones.dart';
import 'package:flutter_template/features/gamification/presentation/widgets/rewards_progress.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

MilestonesSummary _summary() => MilestonesSummary.fromJson(const {
      'milestones': [
        {
          'key': 'booked_events',
          'name': 'Booked events',
          'counter': 'booked_events',
          'unit': 'count',
          'currentCount': 3,
          'currentTier': 1,
          'nextTier': 2,
          'progressPercentage': 50,
          'isCompleted': false,
          'tiers': [
            {'tier': 1, 'target': 1, 'tokens': 10, 'isReached': true},
            {'tier': 2, 'target': 5, 'tokens': 25, 'isReached': false},
          ],
        },
      ],
      'challenges': [
        {
          'key': 'weekend',
          'name': 'Weekend out',
          'description': 'Book two events this week',
          'period': 'week',
          'target': 2,
          'tokens': 80,
          'currentCount': 1,
        },
        {
          'key': 'done',
          'name': 'Already done',
          'period': 'day',
          'target': 1,
          'tokens': 5,
          'currentCount': 1,
        },
      ],
    });

Future<void> _pump(WidgetTester tester) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const Scaffold(
          body: SingleChildScrollView(child: RewardsProgress()),
        ),
      ),
      GoRoute(
        path: RouteNames.milestones,
        builder: (_, __) => const Text('milestones screen'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        milestonesProvider.overrideWith((ref) async => _summary()),
        achievementsProvider.overrideWith(
          (ref) async => const AchievementsSummary(
            citizen: [],
            foxer: [],
            earnedTiers: 0,
          ),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the next reward, the four tiles and running challenges', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('NEXT REWARD'), findsOneWidget);
    expect(find.textContaining('to Booked events'), findsOneWidget);
    expect(find.text('+25 Tokens'), findsOneWidget);
    for (final tile in ['Leaderboard', 'Milestones', 'Challenges']) {
      expect(find.text(tile), findsOneWidget, reason: tile);
    }
    expect(find.text('1 of 2 reached'), findsOneWidget);
    expect(find.text('1 active'), findsOneWidget);
    // Only the challenge still running, with its Tokens and progress.
    expect(find.text('Weekend out'), findsOneWidget);
    expect(find.text('Already done'), findsNothing);
    expect(find.text('+80'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tile opens its page', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Milestones'));
    await tester.pumpAndSettle();

    expect(find.text('milestones screen'), findsOneWidget);
  });
}
