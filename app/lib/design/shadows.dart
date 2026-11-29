import 'package:flutter/widgets.dart';

/// Elevation ramp for cards, sheets, and modals. Instead of passing
/// `elevation:` numbers to widgets, reach for a named level here and
/// spread its `boxShadow` list on your container.
class AppShadows {
  AppShadows._();

  /// Subtle edge — use on cards laid on surface to hint depth.
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Default card / button resting state.
  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// Hover / focus / active interactive element.
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x29000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Modal / dialog / overlay elevation.
  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 40,
      offset: Offset(0, 16),
    ),
  ];
}
