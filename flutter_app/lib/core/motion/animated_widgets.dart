import 'package:flutter/material.dart';

import 'motion.dart';

/// Fades and lifts a widget into place. Finite, so it always settles — a
/// looping entrance would hang `pumpAndSettle()` in every widget test.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 16,
  });

  @override
  Widget build(BuildContext context) {
    if (!Motion.enabled(context)) return child;

    return TweenAnimationBuilder<double>(
      key: ValueKey(index),
      tween: Tween(begin: 0, end: 1),
      duration: Motion.medium + Motion.stagger(index),
      curve: Motion.enter,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, offsetY * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Counts from the previous value to the new one. The settlement worker
/// decrements the balance from outside the app, so this is the widget that
/// turns a silent repaint into a visible event — the fare being taken.
class AnimatedCurrency extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final String Function(double) format;

  const AnimatedCurrency({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (!Motion.enabled(context)) {
      return Text(format(value), style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: value, end: value),
      duration: Motion.slow,
      curve: Motion.enter,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

/// Presses in under the finger. Used on cards and tiles that do something —
/// the tactile cue that a thing is tappable at all.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = Motion.enabled(context);

    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: (_down && enabled) ? widget.scale : 1,
        duration: Motion.fast,
        curve: Motion.enter,
        child: widget.child,
      ),
    );
  }
}

/// A slow breathing ring, for things that want to be noticed: a live SOS
/// button, an active shift.
///
/// This is the only looping animation in the app. It disposes its controller
/// and — critically — never starts when motion is disabled, which is what stops
/// `pumpAndSettle()` from spinning forever in the widget tests.
class PulseRing extends StatefulWidget {
  final Widget child;
  final Color color;
  final double maxRadius;

  const PulseRing({
    super.key,
    required this.child,
    required this.color,
    this.maxRadius = 28,
  });

  @override
  State<PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Resolved here rather than in didChangeDependencies: that runs during
    // teardown too, and an inherited-widget lookup on a deactivating element
    // throws.
    final enabled = Motion.enabled(context);

    if (!enabled) {
      if (_controller.isAnimating) _controller.stop();
      return widget.child;
    }

    // Safe from build: repeat() drives the ticker, it does not call setState.
    if (!_controller.isAnimating) _controller.repeat();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => CustomPaint(
        painter: _RingPainter(
          progress: _controller.value,
          color: widget.color,
          maxRadius: widget.maxRadius,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double maxRadius;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.maxRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2;

    // Two rings, half a cycle apart, so the pulse never fully empties.
    for (final offset in [0.0, 0.5]) {
      final t = (progress + offset) % 1.0;
      final paint = Paint()
        ..color = color.withValues(alpha: (1 - t) * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(center, base + maxRadius * t, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

/// Cross-fades between children when the value changes — for a number or label
/// that flips, rather than a whole panel swapping.
class SwapIn extends StatelessWidget {
  final Widget child;
  final Object? swapKey;

  const SwapIn({super.key, required this.child, this.swapKey});

  @override
  Widget build(BuildContext context) {
    if (!Motion.enabled(context)) return child;

    return AnimatedSwitcher(
      duration: Motion.medium,
      switchInCurve: Motion.enter,
      switchOutCurve: Motion.exit,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.18),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey(swapKey ?? child.hashCode),
        child: child,
      ),
    );
  }
}
