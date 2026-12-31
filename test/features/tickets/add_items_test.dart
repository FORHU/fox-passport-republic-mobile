import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/tickets/presentation/widgets/add_items_sheet.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/tickets/booking_items_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

void main() {
  late _MockApi api;

  setUp(() {
    api = _MockApi();
    when(() => api.get(ApiEndpoints.assetsBrowse)).thenAnswer(
      (_) async => {
        'data': [
          {
            'id': 'a1',
            'name': 'PA system',
            'price': '3000',
            'currency': 'PHP',
            'owner': {'name': 'Ana'},
          },
        ],
      },
    );
    when(() => api.get(ApiEndpoints.servicesBrowse)).thenAnswer(
      (_) async => {
        'data': [
          {'id': 's1', 'name': 'Photographer', 'price': 8000},
        ],
      },
    );
    when(() => api.postOnce(any(), any(), any())).thenAnswer((_) async => {});
    when(
      () => api.get(
        ApiEndpoints.bookingItemPrices('b1'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((call) async {
      final query = call.namedArguments[#query] as Map<String, dynamic>;
      return {
        'data': {
          'items': [
            if (query['kind'] == 'asset')
              {'itemId': 'a1', 'currency': 'PHP', 'amount': 3540},
          ],
        },
      };
    });
  });

  test('lists what can be added and adds it once, with a key', () async {
    final repo = BookingItemsRepository(api);
    final gear = await repo.browse('asset');
    expect(gear.single.name, 'PA system');
    expect(gear.single.ownerName, 'Ana');
    expect((await repo.browse('service')).single.id, 's1');

    await repo.add('b1', 'service', 's1');
    final call = verify(
      () => api.postOnce(
        ApiEndpoints.bookingItems('b1'),
        captureAny(),
        captureAny(),
      ),
    )..called(1);
    expect(call.captured[0], isA<String>().having((k) => k, 'key', isNotEmpty));
    expect(call.captured[1], {'kind': 'service', 'itemId': 's1'});
  });

  testWidgets('the sheet lists every Provider listing and adds by its kind',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, __) => null,
        overrides: [
          bookingItemsRepositoryProvider
              .overrideWithValue(BookingItemsRepository(api)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAddItemsSheet(context, 'b1'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Services and gear in one list, no Gear / Service switch.
    expect(find.text('Photographer'), findsOneWidget);
    expect(find.text('PA system'), findsOneWidget);
    expect(find.text('Gear'), findsNothing);
    // The full price first; no adding what the API didn't price.
    expect(find.textContaining('3,540'), findsOneWidget);
    expect(find.textContaining('before fees'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(
            find.descendant(
              of: find.byKey(const Key('add-item-s1')),
              matching: find.byType(TextButton),
            ),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('add-item-a1')),
        matching: find.text('Add'),
      ),
    );
    await tester.pumpAndSettle();
    verify(
      () => api.postOnce(ApiEndpoints.bookingItems('b1'), any(), {
        'kind': 'asset',
        'itemId': 'a1',
      }),
    ).called(1);
    expect(
      find.descendant(
        of: find.byKey(const Key('add-item-a1')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
  });
}
