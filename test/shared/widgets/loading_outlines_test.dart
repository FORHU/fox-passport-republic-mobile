import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/widgets/listing_hero.dart';
import 'package:flutter_template/shared/widgets/loading_outlines.dart';
import 'package:flutter_template/shared/widgets/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';

/// mobile#785: outlines instead of spinners while a page or a list loads.
void main() {
  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
    await tester.pump();
  }

  testWidgets('a page shows its listing photo at once, ready to carry over', (
    tester,
  ) async {
    await show(
      tester,
      const DetailLoading(
        item: CatalogItem(
          id: 'v1',
          kind: CatalogKind.venues,
          title: 'Hall',
          imageUrl: 'https://example.com/hall.jpg',
        ),
      ),
    );
    expect(find.byType(ListingHero), findsOneWidget);
    expect(find.byType(Hero), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SkeletonBox), findsWidgets);
  });

  testWidgets('with no photo known, the photo is an outline too', (
    tester,
  ) async {
    await show(tester, const DetailLoading());
    expect(find.byType(ListingHero), findsNothing);
    expect(find.byType(SkeletonPulse), findsNWidgets(2));
  });

  testWidgets('a page with no app bar has a way back', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorKey: navigator,
        home: const Text('before'),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: DetailLoading(showBack: true)),
      ),
    );
    // The outlines pulse until the page loads, so this never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('detail-loading-back')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('before'), findsOneWidget);
  });

  testWidgets('lists and results fit a small phone with large text', (
    tester,
  ) async {
    for (final child in const [
      ListLoading(round: true, leadingSize: 48),
      ListLoading(rows: 5, header: 140),
      CardsLoading(),
      DetailLoading(showPhoto: false),
    ]) {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(body: child),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$child');
    }
  });

  testWidgets('with Reduce Motion on, the outlines stay still', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: ListLoading()),
        ),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
