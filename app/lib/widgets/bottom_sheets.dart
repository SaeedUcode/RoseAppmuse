import 'package:flutter/material.dart';

import '../design/design.dart';
import '../design/spacing.dart';

/// Shows a keyboard-safe, draggable modal bottom sheet.
///
/// The [builder] receives a [ScrollController] to wire into its scrollable
/// child (`ListView`, `SingleChildScrollView`) so drag-to-expand and inner
/// scrolling cooperate. The on-screen keyboard (`viewInsets`) pushes content
/// up so form fields stay visible — use this instead of a raw
/// `showModalBottomSheet` for any sheet that contains inputs.
///
/// ```dart
/// final picked = await showSafeBottomSheet<Category>(
///   context,
///   builder: (scrollController) => ListView(
///     controller: scrollController,
///     padding: const EdgeInsets.all(AppSpacing.lg),
///     children: [/* fields / options */],
///   ),
/// );
/// ```
Future<T?> showSafeBottomSheet<T>(
  BuildContext context, {
  required Widget Function(ScrollController scrollController) builder,
  double initialChildSize = 0.6,
  double minChildSize = 0.3,
  double maxChildSize = 0.95,
  bool isDismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      builder: (context, scrollController) {
        final scheme = Theme.of(context).colorScheme;
        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
            boxShadow: AppShadows.xl,
          ),
          // viewInsets keeps content (and focused inputs) above the keyboard.
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle.
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Container(
                  width: 40,
                  height: AppSpacing.xs,
                  decoration: BoxDecoration(
                    color: scheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: AppRadii.pill,
                  ),
                ),
              ),
              Flexible(child: builder(scrollController)),
            ],
          ),
        );
      },
    ),
  );
}
