import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/formatters.dart';
import 'optimized_image.dart';
import '../design/spacing.dart';
import '../design/radii.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds regenerate them as catalog lookups.
const String _chromeProfile = 'Profile';

/// Gradient header for dashboard / home screens. Renders a time-aware
/// greeting ("Good morning", "God morgon", "Buenos días" — picks the right
/// one from `appLocale`), the user's name, optional subtitle, and a
/// tappable avatar.
///
/// Default height ≈ 180px incl. SafeArea top. Sits above stat cards / lists.
/// Don't wrap in a Container or Card — it paints its own gradient + padding.
///
/// ```dart
/// GreetingHeader(
///   userName: user.name,
///   subtitle: 'Ready to plan your day?',
///   avatarUrl: user.avatar,
///   onAvatarTap: () => context.push('/profile'),
/// )
/// ```
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({
    super.key,
    required this.userName,
    this.subtitle,
    this.avatarUrl,
    this.onAvatarTap,
    this.trailing,
  });

  final String userName;
  final String? subtitle;
  final String? avatarUrl;
  final VoidCallback? onAvatarTap;

  /// Optional trailing widget rendered to the right of the avatar — e.g.
  /// a notification bell or a filter chip. Omit for the cleanest look.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.primary.withValues(alpha: 0.82), scheme.secondary],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${timeAwareGreeting()},',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                ).animate().fadeIn(duration: 280.ms).slideX(begin: -0.05, end: 0),
                const SizedBox(height: 2),
                Text(
                  userName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ).animate().fadeIn(delay: 60.ms, duration: 320.ms).slideX(begin: -0.05, end: 0),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                  ).animate().fadeIn(delay: 140.ms, duration: 320.ms),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[trailing!, const SizedBox(width: 10)],
          _Avatar(url: avatarUrl, name: userName, onTap: onAvatarTap),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name, this.onTap});
  final String? url;
  final String name;
  final VoidCallback? onTap;

  String get _initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Text(
        _initial,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20),
      ),
    );

    final content = url == null || url!.isEmpty
        ? fallback
        : SizedBox(
            width: 52,
            height: 52,
            child: ClipOval(
              child: OptimizedImage(url: url, fit: BoxFit.cover, radius: 0),
            ),
          );

    return Semantics(
      label: _chromeProfile,
      button: onTap != null,
      child: GestureDetector(onTap: onTap, child: content),
    );
  }
}

/// Stat card with a brand-matched gradient background. Pairs well with
/// [AnimatedCounter] as the value widget. Use 2-4 of these in a row on a
/// dashboard; any more crowds the UI.
///
/// ```dart
/// GradientStatCard(
///   icon: Icons.fitness_center,
///   label: 'Workouts',
///   valueWidget: AnimatedCounter(value: 12),
///   gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
/// )
/// ```
class GradientStatCard extends StatelessWidget {
  const GradientStatCard({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
    this.delta,
    this.gradient,
    this.onTap,
  }) : assert(value != null || valueWidget != null, 'Pass either value or valueWidget');

  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;

  /// Optional delta text in the top-right corner ("↑ 12%", "+3 this week").
  final String? delta;

  /// Override the brand gradient if you want per-card colouring (e.g. green
  /// for wins, amber for pending). Defaults to `primary → secondary`.
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final g = gradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.secondary],
        );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            gradient: g,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(icon, color: Colors.white, size: 20),
                  ),
                  if (delta != null) ...[
                    const Spacer(),
                    Text(
                      delta!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              DefaultTextStyle(
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                child: valueWidget ?? Text(value!),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Number that tweens from 0 (or [from]) up to [value] when mounted.
/// Respects the current locale via `formatNumber`, so thousands separators
/// match what the user expects ("1 234" sv / "1,234" en).
///
/// ```dart
/// AnimatedCounter(value: repo.total)               // integer
/// AnimatedCounter(value: ratio, decimals: 1, suffix: '%')
/// ```
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.from = 0,
    this.duration = const Duration(milliseconds: 900),
    this.curve = Curves.easeOutCubic,
    this.decimals = 0,
    this.prefix = '',
    this.suffix = '',
    this.style,
  });

  final num value;
  final num from;
  final Duration duration;
  final Curve curve;
  final int decimals;
  final String prefix;
  final String suffix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from.toDouble(), end: value.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, v, _) {
        final text = '$prefix${formatNumber(v, decimals: decimals)}$suffix';
        return Text(text, style: style);
      },
    );
  }
}
