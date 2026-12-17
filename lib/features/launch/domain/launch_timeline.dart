import 'dart:math' as math;

/// Timing of the launch animation (mobile#684), in seconds from the moment
/// it starts. The numbers are the ones in the approved design: the
/// "Keyhole reveal (picked)" page of the FoxPassport loading animation canvas.
///
/// 1. The fox outline draws itself, in four groups (outline, ears, cheeks,
///    keyhole), at normal speed.
/// 2. Still loading past about 80%: the drawing slows down more and more and
///    never finishes or loops until the app is ready.
/// 3. Ready: the outline finishes, the fox fills white, the keyhole opens
///    (first peek) and the view zooms into the keyhole, the white fox
///    staying in full until it has grown past the screen's edges, until the
///    next screen fills the view.
class LaunchTimeline {
  const LaunchTimeline._();

  /// The outline starts drawing after this.
  static const drawDelay = 0.15;

  /// Length of a full draw at normal speed.
  static const drawLength = 1.1;

  /// Past this much of the drawing, a load that is not done yet slows it.
  static const slowFrom = 0.8;

  /// How quickly the slowed drawing creeps on: smaller is faster.
  static const slowTau = 1.1;

  /// Once ready, a slowed drawing finishes in this long.
  static const finishLength = 0.3;

  /// The white fill, from the end of the drawing.
  static const fillLength = 0.25;

  /// The keyhole opens this long after the fill ends …
  static const openDelay = 0.05;

  /// … and takes this long.
  static const openLength = 0.2;

  /// The zoom starts this long after the keyhole is open …
  static const zoomDelay = 0.1;

  /// … and takes this long.
  static const zoomLength = 0.7;

  /// How far the keyhole grows: enough for it to cover any phone screen.
  static const zoomScale = 60.0;

  /// With reduce motion, the whole launch fades away over this long.
  static const foxFadeLength = 0.22;

  /// The keyhole's white rim fades out over this long, ending with the zoom.
  static const rimFadeLength = 0.15;

  /// The screen behind settles from [nextStartScale] to 1 by this long after
  /// the zoom ends.
  static const nextSettleAfterZoom = 0.35;
  static const nextStartScale = 1.12;

  /// "Still getting things ready" fades in from here …
  static const captionAt = 2.5;
  static const captionFadeIn = 0.3;
  static const captionFadeOut = 0.15;
  static const captionOpacity = 0.9;

  /// … and with no answer by here, "Can't reach FoxPassport" and Try again.
  static const timeout = 10.0;
  static const errorFadeIn = 0.35;
  static const errorRise = 12.0;

  /// The four outline groups and the share of the drawing each one spans.
  static const groupSpans = [
    (0.0, 0.6),
    (0.35, 0.75),
    (0.55, 0.9),
    (0.75, 1.0),
  ];

  static double smoothstep(double x) {
    final c = x.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }

  /// Drawing progress (0 to 1) at normal speed.
  static double fastProgress(double t) =>
      smoothstep((t - drawDelay) / drawLength);

  /// When normal-speed drawing reaches [slowFrom].
  static final double slowStart = () {
    // Invert the smoothstep by bisection; it is monotonic on [0, 1].
    var lo = 0.0;
    var hi = 1.0;
    for (var i = 0; i < 40; i++) {
      final mid = (lo + hi) / 2;
      if (smoothstep(mid) < slowFrom) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return drawDelay + drawLength * (lo + hi) / 2;
  }();

  /// Drawing progress while still loading after [slowStart].
  static double slowProgress(double t) =>
      1 - (1 - slowFrom) * math.exp(-(t - slowStart) / slowTau);

  /// How much of one outline group is drawn, from the overall [progress].
  static double groupProgress(int group, double progress) {
    final (a, b) = groupSpans[group];
    return ((progress - a) / (b - a)).clamp(0.0, 1.0);
  }
}

/// One frame of the launch animation.
class LaunchFrame {
  const LaunchFrame({
    required this.draw,
    required this.fill,
    required this.plug,
    required this.fox,
    required this.rim,
    required this.zoom,
    required this.nextScale,
    required this.overlay,
    required this.revealed,
    required this.finished,
  });

  /// Outline drawn, 0 to 1.
  final double draw;

  /// Opacity of the white fill.
  final double fill;

  /// Opacity of the Nightfall that closes the keyhole before it opens.
  final double plug;

  /// Opacity of the white fox (outline and fill): whole through the zoom.
  final double fox;

  /// Opacity of the keyhole's thin white rim.
  final double rim;

  /// Scale of the zoom into the keyhole, 1 to [LaunchTimeline.zoomScale].
  final double zoom;

  /// Scale of the screen behind the keyhole.
  final double nextScale;

  /// Opacity of the whole overlay: below 1 only with reduce motion.
  final double overlay;

  /// The keyhole has opened onto the whole screen.
  final bool revealed;

  /// Nothing left to animate.
  final bool finished;
}

/// The launch animation's state over time: when the app became ready, and
/// so when each step happens. Pure, so it can be tested without a widget.
class LaunchClock {
  LaunchClock({this.reduceMotion = false});

  final bool reduceMotion;

  double? _readyAt;
  late double _drawAtReady;

  /// The time the app became ready, if it has.
  double? get readyAt => _readyAt;

  /// Marks the app ready at [t]. Only the first call counts.
  void ready(double t) {
    if (_readyAt != null) return;
    _readyAt = t;
    _drawAtReady = _waitingProgress(t);
  }

  double _waitingProgress(double t) => t < LaunchTimeline.slowStart
      ? LaunchTimeline.fastProgress(t)
      : LaunchTimeline.slowProgress(t);

  /// When the outline is fully drawn, once the app is ready.
  double? get drawnAt {
    final r = _readyAt;
    if (r == null) return null;
    if (r <= LaunchTimeline.slowStart) {
      return LaunchTimeline.drawDelay + LaunchTimeline.drawLength;
    }
    return r + LaunchTimeline.finishLength;
  }

  /// When the zoom into the keyhole starts, once the app is ready.
  double? get zoomStartsAt {
    final d = drawnAt;
    if (d == null) return null;
    return d +
        LaunchTimeline.fillLength +
        LaunchTimeline.openDelay +
        LaunchTimeline.openLength +
        LaunchTimeline.zoomDelay;
  }

  /// The drawing progress at [t].
  double drawAt(double t) {
    if (reduceMotion) return 1;
    final r = _readyAt;
    if (r == null) return _waitingProgress(t);
    if (r <= LaunchTimeline.slowStart) return LaunchTimeline.fastProgress(t);
    final from = _drawAtReady;
    return from +
        (1 - from) *
            LaunchTimeline.smoothstep((t - r) / LaunchTimeline.finishLength);
  }

  static double _ramp(double t, double start, double length) =>
      ((t - start) / length).clamp(0.0, 1.0);

  LaunchFrame frameAt(double t) {
    final drawn = drawnAt;
    final zs = zoomStartsAt;
    if (drawn == null || zs == null) {
      return LaunchFrame(
        draw: drawAt(t),
        fill: reduceMotion ? 1 : 0,
        plug: 1,
        fox: 1,
        rim: 0,
        zoom: 1,
        nextScale: reduceMotion ? 1 : LaunchTimeline.nextStartScale,
        overlay: 1,
        revealed: false,
        finished: false,
      );
    }
    final ze = zs + LaunchTimeline.zoomLength;

    if (reduceMotion) {
      // Drawn from the start, then the whole overlay fades: no zoom.
      final fade = _ramp(t, zs, LaunchTimeline.foxFadeLength);
      return LaunchFrame(
        draw: 1,
        fill: 1,
        plug: 1,
        fox: 1,
        rim: 0,
        zoom: 1,
        nextScale: 1,
        overlay: 1 - fade,
        revealed: fade >= 1,
        finished: fade >= 1,
      );
    }

    final fillEnd = drawn + LaunchTimeline.fillLength;
    final openStart = fillEnd + LaunchTimeline.openDelay;
    final open = _ramp(t, openStart, LaunchTimeline.openLength);
    final rimOut = _ramp(
      t,
      ze - LaunchTimeline.rimFadeLength,
      LaunchTimeline.rimFadeLength,
    );
    final x = _ramp(t, zs, LaunchTimeline.zoomLength);
    final settle = _ramp(
      t,
      zs,
      ze + LaunchTimeline.nextSettleAfterZoom - zs,
    );
    return LaunchFrame(
      draw: drawAt(t),
      fill: _ramp(t, drawn, LaunchTimeline.fillLength),
      plug: 1 - open,
      // The fox stays whole through the zoom: it grows past the screen's
      // edges around the keyhole instead of fading.
      fox: 1,
      rim: open * (1 - rimOut),
      zoom: 1 + (LaunchTimeline.zoomScale - 1) * x * x * x,
      nextScale: LaunchTimeline.nextStartScale -
          (LaunchTimeline.nextStartScale - 1) * settle,
      overlay: 1,
      revealed: t >= ze,
      finished: t >= ze + LaunchTimeline.nextSettleAfterZoom,
    );
  }
}
