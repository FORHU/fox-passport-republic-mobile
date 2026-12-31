import 'package:flutter/material.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';

/// The red dot while recording: it slowly fades in and out, because the
/// recording is live. Still where animations are turned off.
class LiveDot extends StatefulWidget {
  const LiveDot({required this.still, super.key});

  final bool still;

  @override
  State<LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<LiveDot> with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    lowerBound: 0.35,
  );

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(LiveDot old) {
    super.didUpdateWidget(old);
    if (old.still != widget.still) _follow();
  }

  void _follow() {
    if (widget.still) {
      _blink.value = 1;
    } else {
      _blink.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: CurvedAnimation(parent: _blink, curve: Curves.easeInOut),
        child: Icon(Icons.circle, size: 10, color: context.fox.primaryStrong),
      );
}
