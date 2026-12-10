import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/my_places_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiService {}

/// api#641: My places can delete a place. An unused place is deleted with its
/// address; a used one is only archived, and the toast says which.
void main() {
  late _MockApi api;
  late List<MyPlace> places;

  const garden = MyPlace(id: 'p1', name: 'Garden', city: 'Silang');

  setUp(() {
    api = _MockApi();
    places = [garden];
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiServiceProvider.overrideWithValue(api),
          myPlacesProvider.overrideWith((ref) async => places),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MyPlacesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> askToDelete(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('place-delete-p1')));
    await tester.pumpAndSettle();
    expect(find.text('Delete Garden?'), findsOneWidget);
  }

  testWidgets('Keep it deletes nothing', (tester) async {
    await open(tester);
    await askToDelete(tester);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    verifyNever(() => api.delete(any()));
    expect(find.text('Garden'), findsOneWidget);
  });

  testWidgets('deletes an unused place and says its address is gone', (
    tester,
  ) async {
    when(() => api.delete(ApiEndpoints.place('p1'))).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'id': 'p1', 'removed': true},
      },
    );
    await open(tester);
    await askToDelete(tester);
    places = [];
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    verify(() => api.delete('/places/p1')).called(1);
    expect(find.text('Garden was deleted, with its address.'), findsOneWidget);
    expect(find.text('You have no places yet'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('says when a used place was only archived', (tester) async {
    when(() => api.delete(any())).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'id': 'p1', 'removed': false, 'archived': true},
      },
    );
    await open(tester);
    await askToDelete(tester);
    places = [];
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Its address is kept because'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('says so when the delete fails, and keeps the place', (
    tester,
  ) async {
    when(() => api.delete(any())).thenThrow(Exception('offline'));
    await open(tester);
    await askToDelete(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.text("We couldn't delete this place. Try again."),
      findsOneWidget,
    );
    expect(find.text('Garden'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
