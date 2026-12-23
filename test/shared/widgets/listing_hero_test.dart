import 'package:flutter/material.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/widgets/listing_hero.dart';
import 'package:flutter_test/flutter_test.dart';

const _hall = CatalogItem(id: 'v1', kind: CatalogKind.venues, title: 'Hall');
const _dj = CatalogItem(id: 'g1', kind: CatalogKind.gear, title: 'DJ set');

Widget _photo(CatalogItem item, {Key? key}) => ListingHero(
      key: key,
      item: item,
      child: const SizedBox(width: 80, height: 60),
    );

/// mobile#785: a listing's photo carries over from its card to its page.
void main() {
  test('one tag per listing, whatever list it is in', () {
    expect(listingPhotoTag(_hall), 'listing-photo:venues:v1');
    expect(listingPhotoTag(_dj), isNot(listingPhotoTag(_hall)));
  });

  testWidgets('two listings on a screen both carry over', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Column(children: [_photo(_hall), _photo(_dj)])),
    );
    expect(find.byType(Hero), findsNWidgets(2));
  });

  testWidgets('the same listing twice on a screen carries over once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            _photo(_hall, key: const Key('first')),
            _photo(_hall, key: const Key('second')),
          ],
        ),
      ),
    );
    expect(find.byType(Hero), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('first')),
        matching: find.byType(Hero),
      ),
      findsOneWidget,
    );
  });

  testWidgets('opening the page flies the photo, even with a duplicate card', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: Column(children: [_photo(_hall), _photo(_hall), _photo(_dj)]),
      ),
    );

    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(
          body: ListingHero(
            item: _hall,
            child: SizedBox(width: 390, height: 260),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // Mid-flight the photo is drawn above both screens.
    expect(
      find.descendant(
        of: find.byType(Overlay),
        matching: find.byWidgetPredicate(
          (w) => w is SizedBox && w.height == 260,
        ),
      ),
      findsWidgets,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('once the first copy goes, a new copy can carry over', (
    tester,
  ) async {
    Widget screen({required bool first}) => MaterialApp(
          home: Column(
            children: [
              if (first) _photo(_hall, key: const Key('first')),
              _photo(_dj),
            ],
          ),
        );
    await tester.pumpWidget(screen(first: true));
    await tester.pumpWidget(screen(first: false));
    await tester.pumpWidget(
      MaterialApp(home: Column(children: [_photo(_dj), _photo(_hall)])),
    );
    expect(find.byType(Hero), findsNWidgets(2));
  });
}
