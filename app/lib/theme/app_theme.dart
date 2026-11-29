// DESIGN ENGINE V2 GENERATED — semantic palette/profile applied.
import 'package:flutter/material.dart';

import '../design/radii.dart';
import '../design/typography.dart';
import '../design/motion.dart';

// ── Colors ───────────────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  static const primary = Color(0xFFFFB0CD);
  static const secondary = Color(0xFFDDB7FF);
  static const background = Color(0xFF120D0E);
  static const surface = Color(0xFF201A1C);
  static const error = Color(0xFFFFB4AB);
  // Semantic status siblings of `error` (brightness-agnostic, Tailwind-500
  // greens/ambers that pair with the indigo primary). Used by status chips in
  // the marketplace + booking starters (order/booking states), and available to
  // any generated app for success/warning affordances.
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const onPrimary = Color(0xFF640039);
  static const onBackground = Color(0xFFEBE0E2);
  static const onSurface = Color(0xFFEBE0E2);
  static const textSecondary = Color(0xFFD5C2C7);

  // Light-mode overrides
  static const lightBackground = Color(0xFFFFF4F5);
  static const lightSurface = Color(0xFFFFFBFF);
  static const lightOnBackground = Color(0xFF201A1C);
  static const lightOnSurface = Color(0xFF201A1C);
  static const lightTextSecondary = Color(0xFF514347);

  // Semantic token used by glass + luxury variants for foreground content
  // (text, icons, borders, fill-tints) overlaid on a saturated/dark
  // background. Always neutral white because contrast vs. a coloured
  // gradient or near-black surface is what these variants are designed
  // for. Do NOT swap to onSurface / onBackground — those flip in
  // light-mode and would render unreadable on the glass-overlay.
  static const onGlass = Color(0xFFFFFFFF);

  // Darkened brand gradient stops for the glass auth backdrop (login/register/
  // forgot/reset). The raw primary→secondary gradient sits BEHIND white onGlass
  // text, so a light brand palette (e.g. a pastel teal) collapsed contrast to
  // ~1.5:1. Lerping 65% toward black keeps the brand hue while guaranteeing
  // WCAG AA for onGlass text on ANY palette (worst case — a pure-white brand
  // color — still measures ≈7:1 against full-alpha onGlass). Derived from
  // primary/secondary so a palette recolor cascades automatically. Keep the
  // glass translucency; tune luminance only.
  static final glassGradientStart = Color.lerp(primary, Colors.black, 0.65)!;
  static final glassGradientEnd = Color.lerp(secondary, Colors.black, 0.65)!;

  // Fixed accent set for hashing a name → a deterministic avatar colour (NOT
  // brand-derived — a spread so different users get visually distinct avatars).
  // Lives here (the theme source-of-truth) so screens/widgets reference a role
  // instead of holding raw colour literals.
  static const avatarPalette = <Color>[
    primary,
    secondary,
    Color(0xFF10B981),
    warning,
    error,
    Color(0xFF8B5CF6),
  ];
}

// ── Theme ────────────────────────────────────────────────────────────────────

class AppTheme {
  AppTheme._();

  /// Dark + light are built from ONE shared builder so they never drift; only
  /// the brightness-specific surface/text colours differ. The agent recolors
  /// [AppColors] in Todo 2 and BOTH themes update automatically.
  static final ThemeData dark = _build(Brightness.dark);
  static final ThemeData light = _build(Brightness.light);

  /// Resolve the Material 3 colour scheme. `ColorScheme.fromSeed` generates the
  /// full 30+ tonal role set (containers, surface tints, outline, …) from the
  /// brand primary, then `.copyWith` pins the EXACT brand colours + the
  /// template's known-good surfaces/on-colours back on top — so the app gets
  /// M3 tonal richness without losing the user's chosen palette or contrast.
  static ColorScheme _scheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: brightness);
    return base.copyWith(
      primary: isDark ? const Color(0xFFFFB0CD) : const Color(0xFFB4136D),
      onPrimary: isDark ? const Color(0xFF640039) : const Color(0xFFFFFFFF),
      primaryContainer: isDark ? const Color(0xFF8C0053) : const Color(0xFFFFD9E4),
      onPrimaryContainer: isDark ? const Color(0xFFFFD9E4) : const Color(0xFF3E0022),
      secondary: isDark ? const Color(0xFFDDB7FF) : const Color(0xFF842BD2),
      onSecondary: isDark ? const Color(0xFF490080) : const Color(0xFFFFFFFF),
      secondaryContainer: isDark ? const Color(0xFF6900B3) : const Color(0xFFF0DBFF),
      onSecondaryContainer: isDark ? const Color(0xFFF0DBFF) : const Color(0xFF2C0051),
      tertiary: isDark ? const Color(0xFFF1BC96) : const Color(0xFF7E5537),
      onTertiary: isDark ? const Color(0xFF49290E) : const Color(0xFFFFFFFF),
      tertiaryContainer: isDark ? const Color(0xFF633E22) : const Color(0xFFFFDCC4),
      onTertiaryContainer: isDark ? const Color(0xFFFFDCC4) : const Color(0xFF2F1400),
      error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      onError: isDark ? const Color(0xFF690005) : const Color(0xFFFFFFFF),
      surface: isDark ? const Color(0xFF201A1C) : const Color(0xFFFFFBFF),
      onSurface: isDark ? const Color(0xFFEBE0E2) : const Color(0xFF201A1C),
      surfaceContainerHighest: isDark ? const Color(0xFF3E3135) : const Color(0xFFF5E0E5),
      onSurfaceVariant: isDark ? const Color(0xFFD5C2C7) : const Color(0xFF514347),
      outline: isDark ? const Color(0xFF9D8C91) : const Color(0xFF837378),
    );
  }

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = _scheme(brightness);

    final scaffoldBg = isDark ? AppColors.background : AppColors.lightBackground;
    final appBarFg = isDark ? AppColors.onBackground : AppColors.lightOnBackground;
    final onSurface = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
    final textSecondary = isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;
    final surface = isDark ? AppColors.surface : AppColors.lightSurface;
    final fieldFill = isDark ? AppColors.surface : AppColors.lightBackground;
    final cardShadow = Colors.black.withValues(alpha: isDark ? 0.3 : 0.08);
    final hairline = onSurface.withValues(alpha: 0.1);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      // Full 15-role type ramp from the design system (kills per-theme drift).
      textTheme: AppTypography.buildTextTheme(onSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: appBarFg,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 2,
        shadowColor: cardShadow,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: AppRadii.lgAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.lgAll,
          borderSide: BorderSide(color: onSurface.withValues(alpha: isDark ? 0.1 : 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.lgAll,
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.lgAll,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.lgAll,
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        hintStyle: TextStyle(color: textSecondary),
        labelStyle: TextStyle(color: textSecondary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 2,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primary);
          }
          return IconThemeData(color: textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600);
          }
          return TextStyle(color: textSecondary, fontSize: 12, fontWeight: FontWeight.w500);
        }),
      ),
      dividerTheme: DividerThemeData(color: hairline, thickness: 1),
      // ── Component themes — every surface inherits the palette + radii for
      //    free so the agent never has to style chips/dialogs/sheets by hand. ──
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primary.withValues(alpha: 0.10),
        selectedColor: AppColors.primary.withValues(alpha: 0.18),
        side: BorderSide.none,
        labelStyle: TextStyle(color: onSurface, fontSize: 12, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.pill),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.xlAll),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        actionTextColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.onPrimary : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.primary : null,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.primary : null,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.onPrimary),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.primary : textSecondary,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: textSecondary,
        indicatorColor: AppColors.primary,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primary.withValues(alpha: 0.12),
        circularTrackColor: AppColors.primary.withValues(alpha: 0.12),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: AppColors.primary.withValues(alpha: 0.18),
        thumbColor: AppColors.primary,
        overlayColor: AppColors.primary.withValues(alpha: 0.12),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: onSurface,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: AppRadii.smAll,
        ),
        textStyle: TextStyle(color: scheme.onInverseSurface, fontSize: 12),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.primary.withValues(alpha: 0.16)
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? AppColors.primary : textSecondary,
          ),
        ),
      ),
      // Tasteful modern page transitions, eased with the design-system curve.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _AppPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// A soft fade-up route transition eased with [AppMotion.standardCurve] — the
/// design-system motion curve, so route changes feel consistent with the rest
/// of the app's animation language. The duration stays the route default.
class _AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const _AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: AppMotion.standardCurve);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
