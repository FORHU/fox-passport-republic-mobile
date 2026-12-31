import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/booking/presentation/widgets/cancellation_line.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/policies/cancellation_terms.dart';
import 'package:flutter_template/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // mobile#829: gear and service Review show the policy Pay asks to agree to.
  Future<void> show(
    WidgetTester tester,
    AsyncValue<CancellationTerms?> terms, {
    VoidCallback? onRetry,
  }) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CancellationLine(terms: terms, onRetry: onRetry ?? () {}),
          ),
        ),
      );

  testWidgets("shows the listing's own terms", (tester) async {
    await show(
      tester,
      const AsyncData(
        CancellationTerms.flexible(refundPercent: 75, hoursBefore: 48),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('75% refund if cancelled at least 2 days before the booking.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('item-cancellation-retry')), findsNothing);
  });

  testWidgets('says a full refund before the start with no policy', (
    tester,
  ) async {
    await show(tester, const AsyncData(null));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'No cancellation policy: you get a full refund if you cancel before '
        'the booking starts.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('says it could not be loaded, and asks again', (tester) async {
    var retried = 0;
    await show(
      tester,
      AsyncError<CancellationTerms?>(Exception('offline'), StackTrace.empty),
      onRetry: () => retried++,
    );
    await tester.pumpAndSettle();
    expect(
      find.text("We couldn't load the cancellation policy."),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('item-cancellation-retry')));
    expect(retried, 1);
  });
}
