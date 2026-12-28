import 'package:flutter_template/core/config/app_config.dart';
import 'package:flutter_template/features/spaces/domain/event_detail.dart';
import 'package:flutter_template/features/spaces/domain/event_draft.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/studio_fields.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/catalog_repository.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_test/flutter_test.dart';

/// A package is priced per day (the default, as before) or once for the
/// whole event (api#858). The API prices it; the app keeps and shows the
/// choice.
void main() {
  test('a pasted price keeps its amount, or is refused', () {
    String typed(String text, {String before = ''}) => const PriceFormatter()
        .formatEditUpdate(
          TextEditingValue(text: before),
          TextEditingValue(text: text),
        )
        .text;
    expect(typed('₱45,000.50'), '45000.50');
    expect(typed('45,000'), '45000');
    expect(typed('45000.5'), '45000.5');
    expect(typed('45,50', before: '45'), '45');
    expect(typed('1.234', before: '1.23'), '1.23');
    expect(typed('12345678', before: '1234567'), '1234567');
    expect(typed(''), '');
  });

  setUpAll(() => AppConfig.instance = const AppConfig.dev());

  test('a new package is per day, and saves its choice', () {
    const draft = EventDraft();
    expect(draft.billing, 'per_day');
    expect(draft.toJson()['billing'], 'per_day');
    expect(draft.toJson().containsKey('eventPrice'), isFalse);
    final perEvent = draft.copyWith(billing: 'per_event', eventPrice: 45000);
    expect(perEvent.toJson()['billing'], 'per_event');
    expect(perEvent.toJson()['eventPrice'], 45000);
  });

  test('a per-event package needs its price, and only then', () {
    const draft = EventDraft(billing: 'per_event');
    expect(draft.eventPriceMissing, isTrue);
    expect(draft.copyWith(eventPrice: 0).eventPriceMissing, isTrue);
    expect(draft.copyWith(eventPrice: 10000000).eventPriceMissing, isTrue);
    expect(draft.copyWith(eventPrice: 0.5).eventPriceMissing, isFalse);
    expect(
      draft
          .copyWith(eventPrice: 5)
          .copyWith(clearEventPrice: true)
          .eventPriceMissing,
      isTrue,
    );
    expect(const EventDraft().eventPriceMissing, isFalse);
  });

  test("a per-event price doesn't change when an optional item is out", () {
    final pkg = EventPackage.fromJson(const {
      'id': 'ev1',
      'name': 'Garden Birthday',
      'billing': 'per_event',
      'eventPrice': '45000',
      'estimatedTotal': 45000,
      'breakdown': null,
      'templateAssets': [
        {
          'id': 'a1',
          'isOptional': true,
          'agreedPrice': 5000,
          'asset': {'name': 'Speaker'},
        },
      ],
    });
    final quote = pkg.quote({'a1'});
    expect(quote.total, 45000);
    expect(quote.breakdown, isNull);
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
    final saved = read({'billing': 'per_event', 'eventPrice': '45000.50'});
    expect(saved.draft.billing, 'per_event');
    expect(saved.draft.eventPrice, 45000.5);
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
