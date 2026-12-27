import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/features/spaces/domain/event_detail.dart';
import 'package:flutter_template/features/spaces/domain/event_draft.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_repository.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_test/flutter_test.dart';

/// A package is priced per day (the default, as before) or once for the
/// whole event (api#858). The API prices it; the app keeps and shows the
/// choice.
void main() {
  setUpAll(() => AppConfig.instance = const AppConfig.dev());

  test('a new package is per day, and saves its choice', () {
    const draft = EventDraft();
    expect(draft.billing, 'per_day');
    expect(draft.toJson()['billing'], 'per_day');
    expect(
      draft.copyWith(billing: 'per_event').toJson()['billing'],
      'per_event',
    );
  });

  test('a saved package reads its choice back; none is per day', () {
    EventDetail read(Map<String, dynamic> extra) => EventDetail.tryParse({
          'template': {
            'id': 't1',
            'name': 'Bonfire',
            'category': 'social',
            ...extra,
          },
        })!;
    expect(read({'billing': 'per_event'}).draft.billing, 'per_event');
    expect(read({}).draft.billing, 'per_day');
  });

  test('the package page knows how it is charged', () {
    EventPackage pkg(Map<String, dynamic> extra) => EventPackage.fromJson({
          'id': 'ev1',
          'name': 'Garden Birthday',
          'estimatedTotal': 21000,
          ...extra,
        });
    expect(pkg({'billing': 'per_event'}).billing, 'per_event');
    expect(pkg({}).billing, 'per_day');
  });

  test('a per-day package card reads as a daily price', () {
    CatalogItem? card(Map<String, dynamic> extra) => CatalogRepository.parse(
          CatalogKind.events,
          {
            'id': 'ev1',
            'name': 'Garden Birthday',
            'estimatedTotal': 500,
            ...extra,
          },
        );
    expect(card({'billing': 'per_day'})!.billingRate, 'daily');
    expect(card({'billing': 'per_event'})!.billingRate, isNull);
    expect(card({})!.billingRate, isNull);
  });
}
