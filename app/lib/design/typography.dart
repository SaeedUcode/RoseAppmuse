// DESIGN ENGINE V2 GENERATED — display family (Inter), body family (Inter).
import 'package:flutter/material.dart';

/// Typography scale built on the bundled Inter font family. Match these
/// sizes / weights to the Material 3 roles so new screens automatically
/// pick them up via `Theme.of(context).textTheme`.
///
/// Use semantic roles (`display/headline/title/body/label`) rather than
/// hard-coded `fontSize: 18`-style values.
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Inter';

  // The DISPLAY/heading family (C2). Body + labels always stay [fontFamily] (Inter)
  // for legibility; only the large display/headline/title roles use this so a variant
  // can carry brand typography (e.g. Playfair Display for luxury) without making body
  // text a hard-to-read display face. Defaults to Inter (no change). The deterministic
  // font applier (or the agent, per design-implementation.txt) patches THIS one line to
  // a bundled family ('Montserrat' | 'Poppins' | 'Playfair Display') for the chosen
  // designVariant — all bundled OFL assets (pubspec.yaml), so no FOUT / no network.
  static const String displayFontFamily = 'Inter';

  // Static TextStyle constants (color-less; apply via theme/context at use
  // site). These match the entries built by `buildTextTheme()` so prompt
  // text like `AppTypography.headlineMedium` resolves both for the agent
  // and at runtime — the prompt-template-contract test enforces this.
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 64,
    fontWeight: FontWeight.w700,
    height: 1.05,
    letterSpacing: -0.5,
  );
  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.25,
  );
  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );
  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.2,
  );
  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.4,
  );
  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.5,
  );

  /// Returns a full `TextTheme` that can be dropped into
  /// `ThemeData(textTheme: AppTypography.buildTextTheme(context))`.
  /// The base colour is inherited from the surrounding theme.
  static TextTheme buildTextTheme(Color onSurface) {
    return TextTheme(
      displayLarge: _style(64, FontWeight.w700, height: 1.05, letterSpacing: -0.5, color: onSurface, family: displayFontFamily),
      displayMedium: _style(48, FontWeight.w700, height: 1.1, letterSpacing: -0.25, color: onSurface, family: displayFontFamily),
      displaySmall: _style(36, FontWeight.w700, height: 1.15, color: onSurface, family: displayFontFamily),
      headlineLarge: _style(32, FontWeight.w700, height: 1.2, color: onSurface, family: displayFontFamily),
      headlineMedium: _style(28, FontWeight.w600, height: 1.25, color: onSurface, family: displayFontFamily),
      headlineSmall: _style(24, FontWeight.w600, height: 1.3, color: onSurface, family: displayFontFamily),
      titleLarge: _style(20, FontWeight.w600, height: 1.35, color: onSurface, family: displayFontFamily),
      titleMedium: _style(16, FontWeight.w600, height: 1.4, color: onSurface),
      titleSmall: _style(14, FontWeight.w600, height: 1.4, color: onSurface),
      bodyLarge: _style(16, FontWeight.w400, height: 1.5, color: onSurface),
      bodyMedium: _style(14, FontWeight.w400, height: 1.5, color: onSurface),
      bodySmall: _style(12, FontWeight.w400, height: 1.45, color: onSurface),
      labelLarge: _style(14, FontWeight.w600, height: 1.3, letterSpacing: 0.2, color: onSurface),
      labelMedium: _style(12, FontWeight.w600, height: 1.3, letterSpacing: 0.4, color: onSurface),
      labelSmall: _style(11, FontWeight.w600, height: 1.3, letterSpacing: 0.5, color: onSurface),
    );
  }

  static TextStyle _style(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
    Color? color,
    String? family,
  }) {
    return TextStyle(
      fontFamily: family ?? fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
