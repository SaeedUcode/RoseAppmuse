/// Spacing scale — use these constants for padding, margin, gap, and
/// SizedBox sizes. Never hard-code numbers like `16.0`; if a value is
/// missing, extend the scale below rather than introducing magic numbers.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Typical tap-target minimum (Material 3 + a11y baseline).
  static const double minTapTarget = 48;
}
