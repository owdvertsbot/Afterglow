import 'package:material_ui/material_ui.dart';

/// Motion Timing, Curves & Reduced-Motion Fidelity Rules.
///
/// Zero click sounds, zero artificial delays, zero overshoot bounce.
abstract final class AfterglowMotion {
  static const Duration durationPress = Duration(milliseconds: 90);
  static const Duration durationFast = Duration(milliseconds: 180);
  static const Duration durationStandard = Duration(milliseconds: 220);
  static const Duration durationReducedFade = Duration(milliseconds: 120);

  static const double pressScale = 0.98;

  /// Fast-out, gentle decelerate without overshoot.
  static const Curve curveStandard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve curveExit = Cubic(0.3, 0.0, 0.8, 0.15);

  /// Returns `true` when the operating system requests reduced motion.
  static bool isReducedMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  /// Resolves transition durations cleanly under OS Reduced Motion settings.
  static Duration resolveDuration(
    BuildContext context,
    Duration normal, {
    Duration reduced = durationReducedFade,
  }) {
    return isReducedMotion(context) ? reduced : normal;
  }

  /// Suppresses spatial scale deformations when Reduced Motion is active.
  static double resolvePressScale(
    BuildContext context, {
    required bool pressed,
  }) {
    if (!pressed || isReducedMotion(context)) {
      return 1.0;
    }
    return pressScale;
  }
}
