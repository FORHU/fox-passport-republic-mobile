import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/theme/tokens/radius.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// One step of a role's getting-started list.
class FirstStep {
  const FirstStep({required this.label, required this.done, this.onTap});

  final String label;
  final bool done;

  /// Where the step is done; null for a step with nowhere to go.
  final VoidCallback? onTap;
}

/// What a newly approved Foxer does first, with a ring showing how far along
/// they are. Each step ticks itself off from real data, and the whole card
/// disappears once every step is done.
class FirstStepsCard extends StatelessWidget {
  const FirstStepsCard({
    required this.steps,
    this.collapseWhenStarted = false,
    super.key,
  });

  final List<FirstStep> steps;

  /// Shrinks to one line, with the next step, once any step is done.
  final bool collapseWhenStarted;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final done = steps.where((s) => s.done).length;
    if (steps.isEmpty || done == steps.length) return const SizedBox.shrink();
    final l10n = context.l10n;
    final next = steps.indexWhere((s) => !s.done);

    if (collapseWhenStarted && done > 0) {
      return _OneLine(
        done: done,
        total: steps.length,
        next: steps[next],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: fox.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: fox.line),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ProgressRing(value: done / steps.length),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.firstStepsTitle,
                        style: AppTypography.display(size: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.firstStepsDone(done, steps.length),
                        style: AppTypography.body(size: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < steps.length; i++) ...[
            Divider(height: 1, color: fox.line),
            _StepRow(
              number: i + 1,
              step: steps[i],
              isNext: i == next,
            ),
          ],
        ],
      ),
    );
  }
}

/// The getting-started card once it is under way: how far along, and the
/// next step, which opens when tapped.
class _OneLine extends StatelessWidget {
  const _OneLine({
    required this.done,
    required this.total,
    required this.next,
  });

  final int done;
  final int total;
  final FirstStep next;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final l10n = context.l10n;
    return Material(
      color: fox.surface,
      borderRadius: AppRadius.brCard,
      child: InkWell(
        borderRadius: AppRadius.brCard,
        onTap: next.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brCard,
            border: Border.all(color: fox.line),
          ),
          child: Row(
            children: [
              ProgressRing(value: done / total, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.firstStepsDone(done, total),
                      style: AppTypography.body(size: 13),
                    ),
                    Text(
                      l10n.firstStepsNext(next.label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(size: 15),
                    ),
                  ],
                ),
              ),
              if (next.onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  color: fox.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.step,
    required this.isNext,
  });

  final int number;
  final FirstStep step;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final fox = context.fox;
    final tappable = !step.done && step.onTap != null;
    return InkWell(
      onTap: tappable ? step.onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step.done ? fox.primaryStrong : Colors.transparent,
                  border: Border.all(
                    color: step.done ? fox.primaryStrong : fox.lineStrong,
                    width: 1.5,
                  ),
                ),
                child: step.done
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: fox.onPrimary,
                      )
                    : Text(
                        '$number',
                        style: AppTypography.label(),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  step.label,
                  style: AppTypography.body(
                    color: step.done
                        ? fox.muted
                        : isNext
                            ? fox.ink
                            : fox.muted,
                  ),
                ),
              ),
              if (tappable)
                Icon(
                  Icons.chevron_right_rounded,
                  color: fox.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A ring that fills to [value] (0 to 1) once when it appears, with the
/// percentage counting up in the middle. With reduced motion on it shows the
/// final state straight away.
class ProgressRing extends StatefulWidget {
  const ProgressRing({required this.value, this.size = 64, super.key});

  final double value;
  final double size;

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _eased = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.value.clamp(0.0, 1.0);
    return Semantics(
      label: '${(target * 100).round()}%',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _eased,
            builder: (context, _) {
              final shown = target * _eased.value;
              return CustomPaint(
                painter: _RingPainter(
                  shown,
                  track: context.fox.sunken,
                  fill: context.fox.primaryStrong,
                ),
                child: Center(
                  child: Text(
                    '${(shown * 100).round()}%',
                    style: AppTypography.display(size: widget.size * 0.24),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, {required this.track, required this.fill});

  final double value;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = fill;
    canvas
      ..drawArc(arc, 0, 2 * math.pi, false, trackPaint)
      ..drawArc(arc, -math.pi / 2, 2 * math.pi * value, false, fillPaint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.track != track || old.fill != fill;
}
