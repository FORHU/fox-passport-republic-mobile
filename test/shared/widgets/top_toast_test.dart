import 'package:flutter/material.dart';
import 'package:flutter_template/shared/widgets/top_toast.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app() => MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showTopToast(context, 'Saved'),
          child: const Text('go'),
        ),
      ),
    );

void main() {
  testWidgets('a toast is a live region, so a screen reader reads it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final node = tester.getSemantics(find.text('Saved'));
    expect(node.label, 'Saved');
    expect(node.flagsCollection.isLiveRegion, isTrue);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    handle.dispose();
  });
}
