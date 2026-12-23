import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/shared/widgets/booked_check.dart';
import 'package:flutter_test/flutter_test.dart';

/// mobile#782: the check that ends a booking or a payment.
void main() {
  late List<String> taps;

  setUp(() {
    taps = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        taps.add('${call.arguments}');
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> show(
    WidgetTester tester, {
    bool reduceMotion = false,
    bool vibrate = true,
  }) =>
      tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: BookedCheck(
                background: Colors.green,
                tick: Colors.white,
                vibrate: vibrate,
              ),
            ),
          ),
        ),
      );

  testWidgets('grows in and draws the tick, with one light tap as it lands', (
    tester,
  ) async {
    await show(tester);
    expect(tester.hasRunningAnimations, isTrue);
    expect(taps, isEmpty);

    // Before the tick starts there is no tap yet.
    await tester.pump(
      BookedCheck.duration * (BookedCheck.tickStart * 0.5),
    );
    expect(taps, isEmpty);

    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    expect(taps, ['HapticFeedbackType.selectionClick']);
    expect(tester.getSize(find.byType(BookedCheck)), const Size(72, 72));
  });

  testWidgets('with Reduce Motion on it is shown still, and still taps once', (
    tester,
  ) async {
    await show(tester, reduceMotion: true);
    expect(tester.hasRunningAnimations, isFalse);
    expect(taps, ['HapticFeedbackType.selectionClick']);

    await tester.pump(const Duration(seconds: 2));
    expect(taps, hasLength(1));
  });

  testWidgets('a rebuild does not run it or tap again', (tester) async {
    await show(tester);
    await tester.pumpAndSettle();
    await show(tester);
    await tester.pumpAndSettle();
    expect(taps, hasLength(1));
  });

  testWidgets('right after another check it draws without a tap', (
    tester,
  ) async {
    await show(tester, vibrate: false);
    await tester.pumpAndSettle();
    expect(taps, isEmpty);
  });
}
