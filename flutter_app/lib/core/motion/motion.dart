import 'package:flutter/material.dart';

/// One place for every duration and curve, so motion feels like one system
/// rather than eight developers' opinions.
abstract class Motion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 480);
  static const page = Duration(milliseconds: 320);

  /// Decelerating: things arriving on screen.
  static const enter = Curves.easeOutCubic;

  /// Accelerating: things leaving.
  static const exit = Curves.easeInCubic;

  /// A touch of overshoot for anything that should feel alive.
  static const spring = Curves.easeOutBack;

  /// Honours the OS "reduce motion" setting. Every animation in the app checks
  /// this — and so does the test harness, which is what keeps `pumpAndSettle()`
  /// from hanging on a looping animation.
  static bool enabled(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    if (media == null) return true;
    return !media.disableAnimations;
  }

  /// A duration that collapses to zero when motion is disabled, so widgets can
  /// pass it straight to an implicit animation without branching.
  static Duration duration(BuildContext context, Duration d) =>
      enabled(context) ? d : Duration.zero;

  /// Staggered entrance delay for item [index] in a list, capped so the tenth
  /// item does not wait half a second.
  static Duration stagger(int index) =>
      Duration(milliseconds: (index.clamp(0, 8)) * 45);
}
