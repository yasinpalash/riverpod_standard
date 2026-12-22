import 'package:material_ui/material_ui.dart';

/// Motion tokens from the handoff ("Motion & interaction").
class AppMotion {
  AppMotion._();

  /// Standard easing: cubic-bezier(.2, .8, .2, 1).
  static const Curve easeStandard = Cubic(0.2, 0.8, 0.2, 1);

  static const Duration press = Duration(milliseconds: 120);
  static const Duration push = Duration(milliseconds: 300);
  static const Duration tabChange = Duration(milliseconds: 250);
  static const Duration sheet = Duration(milliseconds: 380);
  static const Duration entrance = Duration(milliseconds: 420);
  static const Duration stagger = Duration(milliseconds: 40);
  static const Duration countUp = Duration(milliseconds: 600);
  static const Duration shimmer = Duration(milliseconds: 1200);

  /// Everything becomes a plain fade of this length when the OS asks for
  /// reduced motion.
  static const Duration reduced = Duration(milliseconds: 150);

  /// Button release spring (stiffness 400, damping 28).
  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 400,
    damping: 28,
  );

  /// Scale of a pressed button.
  static const double pressedScale = 0.97;

  /// Only the first items of a list animate in; the rest appear at once.
  static const int staggerLimit = 6;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [d], or [reduced] when the OS reduce-motion setting is on.
  static Duration of(BuildContext context, Duration d) =>
      reduceMotion(context) ? reduced : d;

  /// Entrance delay of list item [index] (zero after [staggerLimit]).
  static Duration staggerDelay(int index) =>
      index >= staggerLimit ? Duration.zero : stagger * index;

  // Home-screen search icon animation (kept from the starter).
  static Duration tabStaggerDuration(int index) {
    const base = 220;
    const step = 24;
    return Duration(milliseconds: base + (index * step));
  }

  static Curve get tabCurve => Curves.easeOutBack;
  static Curve get tabScaleCurve => Curves.elasticOut;
  static double selectedScale(bool selected) => selected ? 1.08 : 1.0;
}
