import 'package:flutter/animation.dart';

/// Standard motion durations + curves. Keep animations consistent across
/// the app by using these constants instead of ad-hoc values.
///
/// Guideline:
///  - `micro` — small interactions (ripple, tap feedback, enter hover).
///  - `quick` — default transition (page fades, sheet slide-ins).
///  - `standard` — complex transitions (route changes, list reorder).
///  - `slow` — splash/celebration sequences.
class AppMotion {
  AppMotion._();

  static const Duration micro = Duration(milliseconds: 120);
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration standard = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 520);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutExpo;
  static const Curve decelerate = Curves.decelerate;
  static const Curve bouncy = Curves.easeOutBack;
}
