import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a screen reader can press PrimaryButton', (tester) async {
    final handle = tester.ensureSemantics();
    var pressed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: 'Create', onPressed: () => pressed++),
        ),
      ),
    );

    final node = tester.getSemantics(find.byType(PrimaryButton));
    expect(
      node,
      matchesSemantics(
        label: 'Create',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    node.owner!.performAction(node.id, SemanticsAction.tap);
    expect(pressed, 1);
    handle.dispose();
  });
}
