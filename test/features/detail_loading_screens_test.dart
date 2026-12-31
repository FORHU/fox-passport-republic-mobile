import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/features/event/data/event_repository.dart';
import 'package:flutter_template/features/event/presentation/pages/event_detail_page.dart';
import 'package:flutter_template/features/venue/data/venue_repository.dart';
import 'package:flutter_template/features/venue/domain/venue_detail.dart';
import 'package:flutter_template/features/venue/presentation/pages/venue_detail_page.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/widgets/listing_hero.dart';
import 'package:flutter_test/flutter_test.dart';

const _venue = CatalogItem(
  id: 'v1',
  kind: CatalogKind.venues,
  title: 'Skyline Hall',
  imageUrl: 'https://example.com/hall.jpg',
);

const _event = CatalogItem(
  id: 'e1',
  kind: CatalogKind.events,
  title: 'Golden Hour',
  imageUrl: 'https://example.com/rooftop.jpg',
);

/// mobile#785: while a venue or event page loads it shows the listing's photo
/// (where one carried over from a card lands) and outlines, not a spinner.
void main() {
  // Sample saves, so the page needs no signed-in favourites.
  setUpAll(() => AppConfig.instance = const AppConfig.dev(useMock: true));

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          venueDetailProvider
              .overrideWith((ref, item) => Completer<VenueDetail>().future),
          eventPackageProvider
              .overrideWith((ref, item) => Completer<EventPackage>().future),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    );
    await tester.pump();
  }

  for (final (name, page, item) in [
    ('venue', const VenueDetailPage(item: _venue), _venue),
    ('event', const EventDetailPage(item: _event), _event),
  ]) {
    testWidgets('a loading $name page shows its photo and outlines', (
      tester,
    ) async {
      await open(tester, page);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('detail-loading')), findsOneWidget);
      expect(find.byKey(const Key('detail-loading-back')), findsOneWidget);
      final hero = tester.widget<Hero>(find.byType(Hero));
      expect(hero.tag, listingPhotoTag(item));
    });
  }
}
