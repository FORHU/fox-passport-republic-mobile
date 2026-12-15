import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/spaces/data/new_foxer.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_tour.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_tour_content.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _live = SpaceListing(id: 'v1', name: 'Sky Hall', status: 'available');
const _draft = SpaceListing(id: 'v2', name: 'Old Barn', status: 'draft');

ProviderContainer _container({
  List<SpaceListing> venues = const [],
  PayoutSummary payouts = const PayoutSummary(),
  bool payoutsFail = false,
}) {
  final container = ProviderContainer(
    overrides: [
      myVenuesProvider.overrideWith((ref) async => venues),
      payoutsProvider.overrideWith(
        (ref) async => payoutsFail ? throw Exception('down') : payouts,
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('newFoxerProvider', () {
    test('is true with nothing live and nothing earned', () async {
      final c = _container(venues: const [_draft]);
      expect(await c.read(newFoxerProvider(NewFoxerSpace.venue).future), true);
    });

    test('is false once a listing is live', () async {
      final c = _container(venues: const [_live]);
      expect(await c.read(newFoxerProvider(NewFoxerSpace.venue).future), false);
    });

    test('is false once money is paid or on its way', () async {
      final c = _container(
        venues: const [_draft],
        payouts: const PayoutSummary(totals: PayoutTotals(pending: 100)),
      );
      expect(await c.read(newFoxerProvider(NewFoxerSpace.venue).future), false);
    });

    test('is false when the load fails', () async {
      final c = _container(payoutsFail: true);
      expect(await c.read(newFoxerProvider(NewFoxerSpace.venue).future), false);
    });
  });

  group('tour', () {
    Future<void> open(WidgetTester tester, NewFoxerSpace space, int tab) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSpaceTour(
                context,
                spaceTourSteps(AppLocalizations.of(context)!, space)[tab],
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('walks through the dashboard cards and closes', (
      tester,
    ) async {
      await open(tester, NewFoxerSpace.venue, 0);

      // Cards for parts that are not on screen are left out.
      expect(find.text('Welcome, Foxer'), findsOneWidget);
      expect(find.text('1 of 3'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Your shortcuts'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Needs you'), findsOneWidget);
      expect(find.text('Next'), findsNothing);

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('Needs you'), findsNothing);
    });

    testWidgets('includes an optional card once its part is on screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  tourTarget(
                    spaceTourId(NewFoxerSpace.venue, 'dash-steps'),
                    const Text('the steps card'),
                  ),
                  TextButton(
                    onPressed: () => showSpaceTour(
                      context,
                      spaceTourSteps(
                        AppLocalizations.of(context)!,
                        NewFoxerSpace.venue,
                      )[0],
                    ),
                    child: const Text('go'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      // Welcome, shortcuts, needs you and getting started.
      expect(find.text('1 of 4'), findsOneWidget);
    });

    testWidgets('offers screen readers no unlabelled button', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, NewFoxerSpace.venue, 0);

      expect(
        find.semantics.byPredicate(
          (node) =>
              node.getSemanticsData().hasAction(SemanticsAction.tap) &&
              node.label.isEmpty,
        ),
        findsNothing,
      );
      handle.dispose();
    });

    test('the spotlight ring follows a pill-shaped target', () {
      // The floating bottom bar: wide and thin, so a pill.
      expect(spotlightRadius(const Rect.fromLTWH(0, 0, 340, 74)), 37);
      // A card keeps the card radius, however wide.
      expect(spotlightRadius(const Rect.fromLTWH(0, 0, 340, 160)), 16);
      expect(spotlightRadius(const Rect.fromLTWH(0, 0, 90, 60)), 16);
    });

    testWidgets('can be skipped', (tester) async {
      await open(tester, NewFoxerSpace.venue, 0);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome, Foxer'), findsNothing);
    });

    testWidgets('a tab with one card shows only that card', (tester) async {
      await open(tester, NewFoxerSpace.venue, 3);
      expect(find.text('Earnings'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.text('Got it'), findsOneWidget);
    });

    testWidgets('every space has a card list for each of its tabs', (
      tester,
    ) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context)!;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(spaceTourSteps(l10n, NewFoxerSpace.venue), hasLength(5));
      expect(spaceTourSteps(l10n, NewFoxerSpace.gear), hasLength(5));
      expect(spaceTourSteps(l10n, NewFoxerSpace.services), hasLength(5));
      expect(spaceTourSteps(l10n, NewFoxerSpace.event), hasLength(5));
    });
  });

  // mobile#581: switching spaces keeps the old one on screen for a moment, so
  // two spaces' tour targets and tab keys must never share a GlobalKey.
  group('tour keys per space', () {
    test('the same target in two spaces has two keys', () {
      expect(
        TourKeys.of(spaceTourId(NewFoxerSpace.venue, 'dash-actions')),
        isNot(TourKeys.of(spaceTourId(NewFoxerSpace.event, 'dash-actions'))),
      );
      expect(
        TourKeys.tab(NewFoxerSpace.gear, 0),
        isNot(TourKeys.tab(NewFoxerSpace.services, 0)),
      );
      expect(
        TourKeys.tab(NewFoxerSpace.venue, 2),
        same(TourKeys.tab(NewFoxerSpace.venue, 2)),
      );
    });

    testWidgets('two spaces on screen at once build without a clash', (
      tester,
    ) async {
      Widget space(NewFoxerSpace s) => Column(
            children: [
              tourTarget(spaceTourId(s, 'dash-actions'), Text('${s.name} a')),
              tourTarget(spaceTourId(s, 'dash-needs'), Text('${s.name} n')),
              KeyedSubtree(
                key: TourKeys.tab(s, 0),
                child: Text('${s.name} tab'),
              ),
            ],
          );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [for (final s in NewFoxerSpace.values) space(s)],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('event tab'), findsOneWidget);
    });

    testWidgets('each space points its tour at its own targets', (
      tester,
    ) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context)!;
              return const SizedBox();
            },
          ),
        ),
      );
      for (final s in NewFoxerSpace.values) {
        final targets = [
          for (final tab in spaceTourSteps(l10n, s))
            for (final step in tab)
              if (step.target != null) step.target!,
        ];
        expect(targets, isNotEmpty);
        expect(targets.every((t) => t.startsWith('${s.name}:')), isTrue);
      }
    });
  });
}
