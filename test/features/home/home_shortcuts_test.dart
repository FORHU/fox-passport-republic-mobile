import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/home/presentation/widgets/home_shortcuts.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget _app(
  List<String> opened, {
  List<CategorySummary> categories = const [],
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const Scaffold(body: HomeShortcuts()),
      ),
      GoRoute(
        path: RouteNames.search,
        builder: (_, state) {
          opened.add(state.uri.toString());
          return const SizedBox();
        },
      ),
      GoRoute(
        path: RouteNames.allCategories,
        builder: (_, state) {
          opened.add(state.uri.toString());
          return const SizedBox();
        },
      ),
    ],
  );
  return ProviderScope(
    overrides: [categoriesProvider.overrideWith((ref) async => categories)],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  testWidgets('offers Venues and More before categories arrive', (
    tester,
  ) async {
    await tester.pumpWidget(_app([]));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-shortcut-venues')), findsOneWidget);
    expect(find.byKey(const Key('home-shortcut-more')), findsOneWidget);
  });

  testWidgets('a Provider category opens Search on Providers, narrowed', (
    tester,
  ) async {
    final opened = <String>[];
    await tester.pumpWidget(
      _app(
        opened,
        categories: const [
          CategorySummary(
            name: 'hotel',
            count: 4,
            isEventCategory: false,
            venues: 4,
          ),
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
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Venues first, then the busiest categories.
    final keys = tester
        .widgetList(find.byWidgetPredicate((w) => w.key is ValueKey<String>))
        .map((w) => (w.key! as ValueKey<String>).value)
        .where((k) => k.startsWith('home-shortcut-'))
        .toList();
    expect(keys, [
      'home-shortcut-venues',
      'home-shortcut-photography',
      'home-shortcut-sound_system',
      'home-shortcut-more',
    ]);

    await tester.tap(find.byKey(const Key('home-shortcut-sound_system')));
    await tester.pumpAndSettle();
    expect(opened.single, '/search?kind=providers&category=sound_system');
  });

  testWidgets('More opens every category', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(_app(opened));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-shortcut-more')));
    await tester.pumpAndSettle();
    expect(opened.single, RouteNames.allCategories);
  });
}
