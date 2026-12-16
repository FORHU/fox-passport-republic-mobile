import 'package:flutter_template/features/launch/domain/launch_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LaunchClock, matching the approved canvas (mobile#684)', () {
    test('a fast load draws in 1.25 s and opens onto the screen at 2.55 s', () {
      final clock = LaunchClock()..ready(0.6);
      expect(clock.drawnAt, closeTo(1.25, 1e-9));
      expect(clock.zoomStartsAt, closeTo(1.85, 1e-9));
      expect(clock.frameAt(2.54).revealed, isFalse);
      expect(clock.frameAt(2.55).revealed, isTrue);
      expect(clock.frameAt(2.95).finished, isTrue);
    });

    test('the outline draws at normal speed, then slows while loading', () {
      final clock = LaunchClock();
      expect(clock.drawAt(0.1), 0);
      expect(LaunchTimeline.slowStart, closeTo(0.934, 0.01));
      final at2 = clock.drawAt(2);
      final at3 = clock.drawAt(3);
      final at4 = clock.drawAt(4);
      expect(at2, greaterThan(LaunchTimeline.slowFrom));
      expect(at4, lessThan(1));
      // Each second adds less than the one before: slowing, never looping.
      expect(at4 - at3, lessThan(at3 - at2));
      expect(at3, greaterThan(at2));
    });

    test('a slow load finishes 0.3 s after it is ready, then zooms', () {
      final clock = LaunchClock()..ready(5);
      expect(clock.drawAt(5), lessThan(1));
      expect(clock.drawAt(5.3), closeTo(1, 1e-9));
      expect(clock.zoomStartsAt, closeTo(5.9, 1e-9));
      expect(clock.frameAt(6.6).revealed, isTrue);
    });

    test('the zoom keeps Nightfall and the white fox', () {
      final clock = LaunchClock()..ready(0.6);
      final start = clock.frameAt(1.85);
      expect(start.fox, 1);
      expect(start.zoom, 1);
      expect(start.plug, 0, reason: 'the keyhole is open before the zoom');
      final mid = clock.frameAt(2.2);
      expect(mid.fox, 1, reason: 'the fox never fades while zooming');
      expect(mid.zoom, greaterThan(1));
      expect(mid.overlay, 1, reason: 'Nightfall never fades');
      expect(clock.frameAt(2.55).zoom, closeTo(LaunchTimeline.zoomScale, 1e-6));
    });

    test('with reduce motion the logo is drawn and simply fades', () {
      final clock = LaunchClock(reduceMotion: true);
      expect(clock.frameAt(0).draw, 1);
      expect(clock.frameAt(0).fill, 1);
      clock.ready(0.6);
      final frame = clock.frameAt(1.95);
      expect(frame.zoom, 1);
      expect(frame.overlay, inExclusiveRange(0, 1));
      expect(clock.frameAt(2.1).finished, isTrue);
    });
  });
}
