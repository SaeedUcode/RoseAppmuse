import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../design/spacing.dart';

// Phrase-book chrome. Single-language builds translate these in place;
// multi-locale builds rewrite them to catalog getters. The labels default to
// null so the declarations decide — a default parameter must be const and can
// never carry the getter form.
const String _chromeConfirm = 'Confirm';
const String _chromeCancel = 'Cancel';

/// Show a standard confirmation dialog. Returns `true` when the user
/// confirms, `false` (or null on backdrop tap) otherwise.
///
/// Button labels follow the app's language via the phrase-book chrome above;
/// override `confirmLabel` / `cancelLabel` only to change the copy. Every
/// caller must pass localised `title` + `message` — the template does not
/// ship a translation table for arbitrary confirmation copy.
///
/// ```dart
/// final ok = await showConfirmDialog(
///   context,
///   title: 'Delete list?',
///   message: 'The list and its items will be gone permanently.',
///   confirmLabel: 'Delete',
///   isDestructive: true,
/// );
/// if (ok == true) await delete();
/// ```
///
/// Consistent copy, layout and destructive-color styling — avoids every
/// screen re-inventing its own `AlertDialog` from scratch.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
  IconData? icon,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final accent = isDestructive ? AppColors.error : theme.colorScheme.primary;
      return AlertDialog(
        icon: icon != null ? Icon(icon, color: accent, size: 36) : null,
        title: Text(title, textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel ?? _chromeCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: isDestructive
                ? FilledButton.styleFrom(backgroundColor: AppColors.error)
                : null,
            child: Text(confirmLabel ?? _chromeConfirm),
          ),
        ],
      );
    },
  );
}

/// Show a bottom sheet with a curated list of actions. Each action has a
/// label + optional icon + onTap. Use over `showModalBottomSheet` when
/// you need the common "more options" pattern.
///
/// ```dart
/// showActionSheet(context, actions: [
///   ActionSheetItem(icon: Icons.edit, label: 'Edit', onTap: _edit),
///   ActionSheetItem(icon: Icons.delete, label: 'Delete',
///                   onTap: _delete, isDestructive: true),
/// ]);
/// ```
Future<void> showActionSheet(
  BuildContext context, {
  required List<ActionSheetItem> actions,
  String? title,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ),
              const Divider(height: 1),
            ],
            ...actions.map(
              (a) => ListTile(
                leading: a.icon != null
                    ? Icon(a.icon, color: a.isDestructive ? AppColors.error : null)
                    : null,
                title: Text(
                  a.label,
                  style: TextStyle(
                    color: a.isDestructive ? AppColors.error : null,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  a.onTap();
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      );
    },
  );
}

class ActionSheetItem {
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const ActionSheetItem({
    this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });
}
