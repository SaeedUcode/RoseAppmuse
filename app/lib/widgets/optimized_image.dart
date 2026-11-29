import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../design/motion.dart';
import '../theme/app_theme.dart';

/// Network image with sensible defaults for app use:
///   - Shimmer placeholder while loading (preserves layout)
///   - Graceful fallback (icon + muted background) for null/empty URLs
///     or error responses
///   - Disk + memory cache via `cached_network_image`
///   - Optional aspect ratio + rounded corners
///
/// Prefer over `Image.network(...)` anywhere a URL comes from backend.
/// Replaces ~30 lines of boilerplate the AI otherwise generates per
/// screen (CachedNetworkImage + placeholder + errorWidget + shimmer).
///
/// ```dart
/// OptimizedImage(
///   url: product.imageUrl,
///   aspectRatio: 16 / 9,
///   radius: 12,
/// )
/// ```
class OptimizedImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final double? aspectRatio;
  final double radius;
  final BoxFit fit;
  final IconData fallbackIcon;

  const OptimizedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.aspectRatio,
    this.radius = 0,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = url == null || url!.isEmpty
        ? _buildFallback(context)
        : CachedNetworkImage(
            imageUrl: url!,
            width: width,
            height: height,
            fit: fit,
            placeholder: (_, __) => _buildShimmer(context),
            errorWidget: (_, __, ___) => _buildFallback(context),
            fadeInDuration: AppMotion.standard,
          );

    if (radius > 0) {
      child = ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
    }
    if (aspectRatio != null) {
      child = AspectRatio(aspectRatio: aspectRatio!, child: child);
    }
    return child;
  }

  Widget _buildShimmer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(color: Colors.white),
    );
  }

  Widget _buildFallback(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      color: Color.lerp(scheme.surface, scheme.primary, 0.06),
      child: Icon(fallbackIcon, size: 32, color: AppColors.textSecondary.withValues(alpha: 0.5)),
    );
  }
}
