import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_shortcuts.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(
  List<String?> chosen, {
  String? selected,
  List<CategorySummary> categories = const [],
}) =>
    ProviderScope(
      overrides: [categoriesProvider.overrideWith((ref) async => categories)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: HomeShortcuts(selected: selected, onSelect: chosen.add),
        ),
      ),
    );

List<String> _keys(WidgetTester tester) => tester
    .widgetList(find.byWidgetPredicate((w) => w.key is ValueKey<String>))
    .map((w) => (w.key! as ValueKey<String>).value)
    .where((k) => k.startsWith('home-shortcut-'))
    .toList();

const _categories = [
  CategorySummary(name: 'hotel', count: 4, isEventCategory: false, venues: 4),
  CategorySummary(
    name: 'photography',
    count: 3,
    isEventCategory: false,
    services: 3,
  ),
  CategorySummary(
    name: 'sound_system',
    count: 2,
    isEventCategory: false,
    assets: 2,
  ),
  CategorySummary(name: 'dj', count: 1, isEventCategory: false, services: 1),
  CategorySummary(
    name: 'catering',
    count: 1,
    isEventCategory: false,
    services: 1,
  ),
  CategorySummary(
    name: 'lighting',
    count: 1,
    isEventCategory: false,
    assets: 1,
  ),
  CategorySummary(name: 'tents', count: 1, isEventCategory: false, assets: 1),
  CategorySummary(name: 'wedding', count: 9, isEventCategory: true, events: 9),
];

void main() {
  testWidgets('offers Venues before categories arrive', (tester) async {
    await tester.pumpWidget(_app([]));
    await tester.pumpAndSettle();

    expect(_keys(tester), ['home-shortcut-venues']);
  });

  testWidgets('Venues, then every Provider category, busiest first', (
    tester,
  ) async {
    await tester.pumpWidget(_app([], categories: _categories));
    await tester.pumpAndSettle();

    // Not only the top few, and no More. Occasions and venue-only
    // categories stay out: Venues covers every venue.
    expect(_keys(tester), [
      'home-shortcut-venues',
      'home-shortcut-photography',
      'home-shortcut-sound_system',
      'home-shortcut-catering',
      'home-shortcut-dj',
      'home-shortcut-lighting',
      'home-shortcut-tents',
    ]);
  });

  testWidgets('a category is chosen, and chosen again clears it', (
    tester,
  ) async {
    final chosen = <String?>[];
    await tester.pumpWidget(
      _app(chosen, selected: 'photography', categories: _categories),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-sound_system')));
    await tester.tap(find.byKey(const Key('home-shortcut-photography')));
    expect(chosen, ['sound_system', null]);
  });

  testWidgets('a chosen category that has gone still shows, to clear it', (
    tester,
  ) async {
    await tester.pumpWidget(_app([], selected: 'drones'));
    await tester.pumpAndSettle();

    expect(_keys(tester), ['home-shortcut-venues', 'home-shortcut-drones']);
  });
}
