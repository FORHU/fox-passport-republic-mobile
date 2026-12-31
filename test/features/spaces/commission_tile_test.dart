import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/commission_tile.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

void main() {
  test('reads a typed percentage', () {
    expect(parsePercent(' 12.5% '), 12.5);
    expect(parsePercent('0'), 0);
    for (final bad in ['101', '-1', '1.234', '', 'ten']) {
      expect(parsePercent(bad), isNull, reason: bad);
    }
  });

  testWidgets('says 0% earns nothing, refuses a wrong rate, saves a good one',
      (tester) async {
    final api = _MockApi();
    when(() => api.put(any(), any())).thenAnswer((_) async => {});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          spacesRepositoryProvider
              .overrideWithValue(SpacesRepository(api, 'u1')),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: CommissionTile(pct: 0)),
        ),
      ),
    );
    expect(find.textContaining('You earn nothing'), findsOneWidget);
    await tester.tap(find.byKey(const Key('commission-tile')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('commission-field')), '101');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter 0 to 100, like 10 or 12.5.'), findsOneWidget);
    verifyNever(() => api.put(any(), any()));

    await tester.enterText(find.byKey(const Key('commission-field')), '12.5');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    verify(
      () => api.put(
        '${ApiEndpoints.profile}/commission',
        {'commissionPct': 12.5},
      ),
    ).called(1);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
