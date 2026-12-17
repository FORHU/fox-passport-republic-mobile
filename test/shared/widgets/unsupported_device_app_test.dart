import 'package:flutter/material.dart';
import 'package:flutter_template/shared/widgets/unsupported_device_app.dart';
import 'package:flutter_test/flutter_test.dart';

const _title = "This phone can't run Fox Passport smoothly";

void main() {
  testWidgets('the headline is light on the dark background', (tester) async {
    await tester.pumpWidget(
      const UnsupportedDeviceApp(problems: ['At least 3 GB of memory.']),
    );

    final colour = tester.widget<Text>(find.text(_title)).style!.color!;
    expect(colour.computeLuminance(), greaterThan(0.5));
  });

  testWidgets('a memory shortfall does not ask to free storage',
      (tester) async {
    await tester.pumpWidget(
      const UnsupportedDeviceApp(problems: ['At least 3 GB of memory.']),
    );

    expect(find.textContaining('Free up storage'), findsNothing);
    expect(find.text('Open Fox Passport on a newer phone.'), findsOneWidget);
  });

  testWidgets('a storage shortfall does', (tester) async {
    await tester.pumpWidget(
      const UnsupportedDeviceApp(problems: ['At least 1 GB of free storage.']),
    );

    expect(find.textContaining('Free up storage'), findsOneWidget);
  });
}
