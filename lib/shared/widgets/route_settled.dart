import 'package:flutter/material.dart';

/// Shows [placeholder] while the route it is on slides in, then fades to
/// [child]. A sheet that builds its content, or changes size, while it is
/// still moving drops frames; this keeps the slide to one cheap layer and does
/// the real work once it has stopped. Without a route animation, or with
/// animations turned off, [child] shows at once.
class RouteSettled extends StatefulWidget {
  const RouteSettled({
    required this.child,
    required this.placeholder,
    super.key,
  });

  final Widget child;

  /// Drawn at the size of [child], so the sheet is its final height at once.
  final Widget placeholder;

  @override
  State<RouteSettled> createState() => _RouteSettledState();
}

class _RouteSettledState extends State<RouteSettled> {
  Animation<double>? _animation;
  bool _settled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (animation == _animation) return;
    _animation?.removeStatusListener(_onStatus);
    _animation = animation;
    animation?.addStatusListener(_onStatus);
    // At first build a route's animation can still read as complete, before
    // it is wired to its controller: so look again after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !_settled &&
          (animation == null || animation.isCompleted)) {
        setState(() => _settled = true);
      }
    });
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_settled && mounted) {
      setState(() => _settled = true);
    }
  }

  @override
  void dispose() {
    _animation?.removeStatusListener(_onStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 150),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      child: _settled
          ? KeyedSubtree(key: const ValueKey('content'), child: widget.child)
          : KeyedSubtree(
              key: const ValueKey('placeholder'),
              child: widget.placeholder,
            ),
    );
  }
}
