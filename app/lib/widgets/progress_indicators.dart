import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../design/design.dart';
import '../design/spacing.dart';

/// Branded linear progress bar. Use for determinate progress where the
/// total is known (file upload, build progress, multi-step wizard).
class LinearLoader extends StatelessWidget {
  final double? value;
  final double height;

  const LinearLoader({
    super.key,
    this.value,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: AppRadii.smAll,
      child: SizedBox(
        height: height,
        child: LinearProgressIndicator(
          value: value,
          backgroundColor: colors.surfaceContainerHighest,
          valueColor: AlwaysStoppedAnimation(colors.primary),
        ),
      ),
    );
  }
}

/// Branded circular spinner. Use for indeterminate waits where the
/// expected duration is short (<3s).
class CircularLoader extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color? color;

  const CircularLoader({
    super.key,
    this.size = 24,
    this.strokeWidth = 2.5,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation(c),
      ),
    );
  }
}

/// Skeleton placeholder card for list items while data loads. Wraps
/// the existing shimmer dependency so consumers don't repeat the same
/// gradient setup.
class ShimmerCard extends StatelessWidget {
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerCard({
    super.key,
    this.height = 80,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHighest,
      highlightColor: colors.surface,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: borderRadius ?? AppRadii.lgAll,
        ),
      ),
    );
  }
}

/// Step-progress indicator for multi-step flows (signup wizard, checkout).
/// `current` is 1-indexed: `current=2, total=4` means "step 2 of 4".
class StepProgress extends StatelessWidget {
  final int current;
  final int total;

  const StepProgress({
    super.key,
    required this.current,
    required this.total,
  })  : assert(current >= 1, 'current is 1-indexed'),
        assert(total >= current, 'total must be >= current');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: List.generate(total, (i) {
        final isActive = i < current;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == total - 1 ? 0 : AppSpacing.xs),
            child: AnimatedContainer(
              duration: AppMotion.quick,
              curve: AppMotion.standardCurve,
              height: AppSpacing.xs,
              decoration: BoxDecoration(
                color: isActive
                    ? colors.primary
                    : colors.surfaceContainerHighest,
                borderRadius: AppRadii.smAll,
              ),
            ),
          ),
        );
      }),
    );
  }
}
