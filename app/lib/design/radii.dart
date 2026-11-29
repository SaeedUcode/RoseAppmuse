import 'package:flutter/widgets.dart';

/// Corner radius scale. Pair these with `BorderRadius.circular(...)` or
/// `Radius.circular(...)` — see the convenience helpers below.
class AppRadii {
  AppRadii._();

  static const double sm = 6;
  static const double md = 10;
  static const double lg = 16;
  static const double xl = 24;

  /// "Pill" / fully rounded shape for chips, avatars, status badges.
  static const double full = 999;

  static BorderRadius circular(double value) => BorderRadius.circular(value);
  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get pill => BorderRadius.circular(full);
}
