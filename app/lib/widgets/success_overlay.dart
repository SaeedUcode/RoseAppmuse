import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';
import '../design/spacing.dart';

/// Full-screen success confirmation overlay with an animated checkmark.
/// Shows briefly after a completed action (save, delete, upload) then
/// auto-dismisses. Feels much more "shipped" than a silent snackbar.
///
/// ```dart
/// await repo.save(...);
/// await showSuccessOverlay(context, message: 'Saved');
/// context.pop(); // or refresh
/// ```
///
/// The returned Future completes when the overlay finishes dismissing.
Future<void> showSuccessOverlay(
  BuildContext context, {
  required String message,
  IconData icon = Icons.check_circle_rounded,
  Duration hold = const Duration(milliseconds: 800),
  Color? accent,
}) async {
  final overlay = Overlay.of(context, rootOverlay: true);
  final entry = OverlayEntry(
    builder: (_) => _SuccessOverlay(
      message: message,
      icon: icon,
      accent: accent ?? AppColors.success,
      hold: hold,
    ),
  );
  overlay.insert(entry);

  // Total on-screen time: in + hold + out. Matches the internal animation
  // durations in _SuccessOverlay below.
  final total = const Duration(milliseconds: 260) + hold + const Duration(milliseconds: 220);
  await Future.delayed(total);
  // Guard: if the surrounding route was popped before the delay finished,
  // Flutter has already disposed the overlay and `entry.remove()` throws
  // "Cannot remove an OverlayEntry that was never inserted or already
  // removed". `mounted` was added in Flutter 3.7.
  if (entry.mounted) entry.remove();
}

class _SuccessOverlay extends StatelessWidget {
  const _SuccessOverlay({
    required this.message,
    required this.icon,
    required this.accent,
    required this.hold,
  });

  final String message;
  final IconData icon;
  final Color accent;
  final Duration hold;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Material(
          color: Colors.black.withValues(alpha: 0.18),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: accent, size: 64)
                      .animate()
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        end: const Offset(1, 1),
                        duration: 260.ms,
                        curve: Curves.elasticOut,
                      )
                      .fadeIn(duration: 160.ms),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                  ).animate().fadeIn(delay: 120.ms, duration: 180.ms),
                ],
              ),
            ).animate().fadeIn(duration: 140.ms).then(delay: hold).fadeOut(duration: 220.ms),
          ),
        ),
      ),
    );
  }
}
