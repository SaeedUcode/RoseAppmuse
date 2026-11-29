import 'package:flutter/material.dart';

import '../design/design.dart';

/// Full-width hero card for the top of a dashboard / home screen — the single
/// focal element that lifts a screen from "widget showroom" to "designed".
///
/// Renders a [title] plus an optional large [primaryValue] (with a
/// [secondaryLabel]) and [subtitle] over the brand gradient, or over a
/// [backgroundImage] with a dark legibility scrim layered on top. All text is
/// white because it sits on a saturated/photographic background.
///
/// Kept animation-free on purpose so it doesn't re-animate on every parent
/// rebuild. For the first-load "wow", add a screen-level entrance, e.g.
/// `FeaturedCard(...).animate().fadeIn().slideY(begin: 0.04)`.
///
/// ```dart
/// FeaturedCard(
///   title: 'Today',
///   primaryValue: '1,240',
///   secondaryLabel: 'steps',
///   subtitle: "You're on a 7-day streak",
///   icon: Icons.local_fire_department,
///   onTap: () => context.push('/activity'),
/// )
/// ```
class FeaturedCard extends StatelessWidget {
  const FeaturedCard({
    super.key,
    required this.title,
    this.subtitle,
    this.primaryValue,
    this.secondaryLabel,
    this.icon,
    this.gradient,
    this.backgroundImage,
    this.onTap,
    this.cta,
    this.height = 200,
  });

  final String title;
  final String? subtitle;

  /// Large hero metric (e.g. "1,240"). Pair with [secondaryLabel] for a unit.
  final String? primaryValue;
  final String? secondaryLabel;
  final IconData? icon;

  /// Override the default `primary → secondary` brand gradient.
  final Gradient? gradient;

  /// When set, the image fills the card and a dark scrim is layered on top for
  /// text legibility. Takes visual precedence over [gradient].
  final ImageProvider? backgroundImage;
  final VoidCallback? onTap;

  /// Optional trailing call-to-action (e.g. a `FilledButton` / `TextButton`).
  final Widget? cta;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brandGradient = gradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.secondary],
        );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.xlAll,
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            gradient: backgroundImage == null ? brandGradient : null,
            image: backgroundImage != null
                ? DecorationImage(image: backgroundImage!, fit: BoxFit.cover)
                : null,
            borderRadius: AppRadii.xlAll,
            boxShadow: AppShadows.lg,
          ),
          child: Stack(
            children: [
              // Legibility scrim — only when a photo backs the card.
              if (backgroundImage != null)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AppRadii.xlAll,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.38)],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (icon != null) ...[
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: AppRadii.mdAll,
                            ),
                            child: Icon(icon, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (primaryValue != null)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              primaryValue!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          if (secondaryLabel != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: Text(
                                secondaryLabel!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                      ),
                    ],
                    if (cta != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Align(alignment: Alignment.centerLeft, child: cta!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
