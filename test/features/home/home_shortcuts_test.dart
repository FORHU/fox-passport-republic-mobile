import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/home/domain/home_categories.dart';
import 'package:flutter_template/features/home/presentation/controllers/home_filter.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_shortcuts.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_test/flutter_test.dart';

/// mobile#748: Home's row is All, what an event needs most, and More. It
/// narrows Home in place and never opens Search.

late ProviderContainer _container;

Widget _app({List<CategorySummary> categories = const []}) {
  _container = ProviderContainer(
    overrides: [categoriesProvider.overrideWith((ref) async => categories)],
  );
  addTearDown(_container.dispose);
  return UncontrolledProviderScope(
    container: _container,
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: HomeShortcuts()),
    ),
  );
}

List<String> _keys(WidgetTester tester) => tester
    .widgetList(find.byWidgetPredicate((w) => w.key is ValueKey<String>))
    .map((w) => (w.key! as ValueKey<String>).value)
    .where((k) => k.startsWith('home-shortcut-'))
    .toList();

CategorySummary _c(String name, {int services = 0, int assets = 0}) =>
    CategorySummary(
      name: name,
      count: services + assets,
      isEventCategory: false,
      services: services,
      assets: assets,
    );

final List<CategorySummary> _categories = [
  _c('photography', services: 3),
  _c('catering', services: 2),
  _c('flowers', services: 2),
  _c('tents', assets: 1),
  _c('lighting', assets: 4),
  const CategorySummary(name: 'wedding', count: 9, isEventCategory: true),
];

void main() {
  testWidgets('All, the event row, then More, with All chosen', (
    tester,
  ) async {
    await tester.pumpWidget(_app(categories: _categories));
    await tester.pumpAndSettle();

    expect(_keys(tester), [
      'home-shortcut-all',
      'home-shortcut-events',
      'home-shortcut-venues',
      'home-shortcut-catering',
      'home-shortcut-photo_video',
      'home-shortcut-sound',
      'home-shortcut-lights',
      'home-shortcut-host_dj',
      'home-shortcut-decor',
      'home-shortcut-more',
    ]);
    expect(_container.read(homeCategoryProvider), isNull);
    expect(find.text('Photo & video'), findsOneWidget);
    expect(find.text('Host & DJ'), findsOneWidget);
  });

  testWidgets('a category is chosen for Home, and All clears it', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-host_dj')));
    await tester.pump();
    expect(_container.read(homeCategoryProvider), 'host_dj');
    expect(homeApiNames('host_dj'), ['mc', 'dj']);

    await tester.tap(find.byKey(const Key('home-shortcut-all')));
    await tester.pump();
    expect(_container.read(homeCategoryProvider), isNull);
  });

  testWidgets('More lists every other category; one picked joins the row', (
    tester,
  ) async {
    await tester.pumpWidget(_app(categories: _categories));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-more')));
    await tester.pumpAndSettle();

    expect(find.text('More categories'), findsOneWidget);
    // Not the ones the row covers, nor occasions.
    expect(find.byKey(const Key('home-more-flowers')), findsOneWidget);
    expect(find.byKey(const Key('home-more-tents')), findsOneWidget);
    expect(find.byKey(const Key('home-more-photography')), findsNothing);
    expect(find.byKey(const Key('home-more-lighting')), findsNothing);
    expect(find.byKey(const Key('home-more-wedding')), findsNothing);

    await tester.tap(find.byKey(const Key('home-more-tents')));
    await tester.pumpAndSettle();

    expect(find.text('More categories'), findsNothing);
    expect(_container.read(homeCategoryProvider), 'tents');
    expect(homeApiNames('tents'), ['tents']);
    expect(_keys(tester), contains('home-shortcut-tents'));
  });

  testWidgets('More shows every category under headings, listed or not', (
    tester,
  ) async {
    // Nothing listed anywhere yet: the sheet still has them all.
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-more')));
    await tester.pumpAndSettle();

    for (final heading in ['FOOD', 'LOOK', 'STAGE & GEAR', 'TALENT']) {
      expect(find.text(heading), findsOneWidget, reason: heading);
    }
    expect(find.text('Cakes & desserts'), findsOneWidget);
    expect(find.text('Bar & drinks'), findsOneWidget);
    expect(find.text('Hair & makeup'), findsOneWidget);
    expect(find.text('LED screens'), findsOneWidget);
    expect(find.byKey(const Key('home-more-group-other')), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const Key('home-more-guest_shuttles')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('EVENT TEAM'), findsOneWidget);
    expect(find.text('Guest shuttles'), findsOneWidget);
  });

  testWidgets('the close button shuts More', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-more-close')));
    await tester.pumpAndSettle();
    expect(find.text('More categories'), findsNothing);
  });

  testWidgets('a listed category no heading names goes under Other', (
    tester,
  ) async {
    await tester.pumpWidget(_app(categories: [_c('fireworks', services: 1)]));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-more')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('home-more-fireworks')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('OTHER'), findsOneWidget);
    expect(find.text('Fireworks'), findsOneWidget);
  });

  test('each More category shows once, and none the row already has', () {
    final row = {for (final c in homeCategories) ...c.apiNames};
    final more = [for (final g in homeMoreGroups) ...g.categories];
    expect(more.toSet(), hasLength(more.length));
    expect(more.where(row.contains), isEmpty);
    expect(more, isNot(contains('entertainment')));
    expect(more, isNot(contains('other')));
  });
}
