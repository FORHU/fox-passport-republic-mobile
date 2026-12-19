import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pays from the Pay step as a person would: agrees to the terms (once),
/// taps Pay, confirms in the sheet, and closes the success dialog if the
/// payment went through.
Future<void> payThrough(WidgetTester tester) async {
  final terms = find.byKey(const ValueKey('pay-terms'));
  await tester.ensureVisible(terms);
  if (!(tester.widget<Checkbox>(terms).value ?? false)) {
    await tester.tap(terms);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.textContaining('Pay ₱'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('pay-confirm')));
  await tester.pumpAndSettle();
  final done = find.byKey(const ValueKey('pay-success-done'));
  if (done.evaluate().isNotEmpty) {
    await tester.tap(done);
    await tester.pumpAndSettle();
  }
}
