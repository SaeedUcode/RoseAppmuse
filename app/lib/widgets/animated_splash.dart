import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';
import '../design/spacing.dart';

/// Animated launch screen shown during cold-start auth check.
///
/// Gradient background using the primary + secondary brand colors, logo
/// monogram (or optional real logo asset) that scales+fades in, then
/// tagline slides up with a staggered delay.
///
/// `title` should be the app's name — it is picked up from `MaterialApp.
/// title` by the router splash, so any AI-driven rename propagates
/// automatically. `tagline` is optional and should be written in
/// `appLocale`'s language.
class AnimatedSplash extends StatelessWidget {
  const AnimatedSplash({
    super.key,
    required this.title,
    this.tagline,
    this.logoAsset,
  });

  final String title;
  final String? tagline;

  /// Optional logo asset path (e.g. `'assets/brand/logo.png'`). Falls back
  /// to a monogram built from the first 1-2 letters of `title`.
  final String? logoAsset;

  String get _monogram {
    final words = title.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primary, scheme.primary.withValues(alpha: 0.85), scheme.secondary],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.32), width: 1.5),
                  ),
                  child: logoAsset != null
                      ? Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Image.asset(logoAsset!, fit: BoxFit.contain),
                        )
                      : Text(
                          _monogram,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 44,
                            letterSpacing: -1,
                          ),
                        ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1, 1),
                      duration: 520.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 360.ms),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 180.ms, duration: 360.ms)
                    .slideY(begin: 0.1, end: 0, delay: 180.ms, duration: 420.ms, curve: Curves.easeOutCubic),
                if (tagline != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    tagline!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                        ),
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(delay: 340.ms, duration: 360.ms)
                      .slideY(begin: 0.1, end: 0, delay: 340.ms, duration: 420.ms, curve: Curves.easeOutCubic),
                ],
                const SizedBox(height: AppSpacing.xxl),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ).animate().fadeIn(delay: 600.ms, duration: 280.ms),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: AppColors.primary,
    );
  }
}
