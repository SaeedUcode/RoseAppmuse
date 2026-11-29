import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';

/// Kind of toast — drives the icon + accent color shown to the user.
enum ToastKind { info, success, warning, error }

/// Lightweight toast record. The [ToastNotifier] keeps a single "current"
/// toast and auto-dismisses after [duration]; a UI host widget
/// (`ToastHost` — mounted once at the root `Scaffold` level) listens and
/// renders. Multiple `showToast` calls queue — newer replaces older.
class Toast {
  final String message;
  final ToastKind kind;
  final Duration duration;
  final VoidCallback? onAction;
  final String? actionLabel;

  const Toast({
    required this.message,
    this.kind = ToastKind.info,
    this.duration = const Duration(seconds: 4),
    this.onAction,
    this.actionLabel,
  });
}

class ToastNotifier extends StateNotifier<Toast?> {
  ToastNotifier() : super(null);

  Timer? _dismissTimer;

  void show(Toast toast) {
    _dismissTimer?.cancel();
    state = toast;
    _dismissTimer = Timer(toast.duration, dismiss);
  }

  void info(String message, {Duration? duration, VoidCallback? onAction, String? actionLabel}) =>
      show(Toast(
        message: message,
        kind: ToastKind.info,
        duration: duration ?? const Duration(seconds: 4),
        onAction: onAction,
        actionLabel: actionLabel,
      ));

  void success(String message, {Duration? duration, VoidCallback? onAction, String? actionLabel}) =>
      show(Toast(
        message: message,
        kind: ToastKind.success,
        duration: duration ?? const Duration(seconds: 3),
        onAction: onAction,
        actionLabel: actionLabel,
      ));

  void warning(String message, {Duration? duration, VoidCallback? onAction, String? actionLabel}) =>
      show(Toast(
        message: message,
        kind: ToastKind.warning,
        duration: duration ?? const Duration(seconds: 5),
        onAction: onAction,
        actionLabel: actionLabel,
      ));

  void error(String message, {Duration? duration, VoidCallback? onAction, String? actionLabel}) =>
      show(Toast(
        message: message,
        kind: ToastKind.error,
        duration: duration ?? const Duration(seconds: 6),
        onAction: onAction,
        actionLabel: actionLabel,
      ));

  /// Destructive-action-with-undo pattern (Gmail / Linear / Notion). The
  /// UI has ALREADY optimistically removed/changed the item; this toast
  /// gives the user a time-boxed "Undo" button. Pass `onUndo` to restore
  /// and `onCommit` to make the change permanent (network POST, DB delete,
  /// etc.). One of the two always fires — exactly once.
  ///
  /// ```dart
  /// // optimistic UI update first
  /// state = removeLocally(state, id);
  /// ref.read(toastProvider.notifier).undo(
  ///   'Item deleted',
  ///   onUndo: () => state = restoreLocally(state, id),
  ///   onCommit: () => repo.delete(id),
  ///   actionLabel: 'Undo',
  ///   duration: const Duration(seconds: 5),
  /// );
  /// ```
  void undo(
    String message, {
    required VoidCallback onUndo,
    required Future<void> Function() onCommit,
    Duration duration = const Duration(seconds: 5),
    String actionLabel = 'Undo',
  }) {
    _dismissTimer?.cancel();
    var resolved = false;
    state = Toast(
      message: message,
      kind: ToastKind.warning,
      duration: duration,
      actionLabel: actionLabel,
      onAction: () {
        if (resolved) return;
        resolved = true;
        onUndo();
        dismiss();
      },
    );
    _dismissTimer = Timer(duration, () async {
      if (resolved) return;
      resolved = true;
      state = null;
      try {
        await onCommit();
      } catch (e, st) {
        // Timer callback has no caller to rethrow to, so at minimum surface
        // the failure to the console. Feature code can wrap `onCommit` in
        // its own try/catch to trigger an error toast when the commit fails.
        // ignore: avoid_print
        print('[toast.undo] onCommit failed: $e\n$st');
      }
    });
  }

  void dismiss() {
    _dismissTimer?.cancel();
    state = null;
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }
}

/// Global toast provider. Use like:
/// ```dart
/// ref.read(toastProvider.notifier).success('Lista skapad');
/// ref.read(toastProvider.notifier).error(apiError.userMessage);
/// ```
///
/// Mount `ToastHost` once at the `MaterialApp`'s builder/home wrapper level
/// so the toast overlays any screen.
final toastProvider = StateNotifierProvider<ToastNotifier, Toast?>((ref) => ToastNotifier());

/// Renders the currently-active toast as a Material snackbar-ish overlay.
/// Place inside the main shell scaffold `Stack` or wrap the router with it.
/// Does nothing when no toast is active.
class ToastHost extends ConsumerWidget {
  final Widget child;
  const ToastHost({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toast = ref.watch(toastProvider);
    return Stack(
      children: [
        child,
        if (toast != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 24 + MediaQuery.of(context).padding.bottom,
            child: _ToastCard(
              toast: toast,
              onDismiss: () => ref.read(toastProvider.notifier).dismiss(),
            ),
          ),
      ],
    );
  }
}

class _ToastCard extends StatelessWidget {
  final Toast toast;
  final VoidCallback onDismiss;

  const _ToastCard({required this.toast, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color) = switch (toast.kind) {
      ToastKind.info => (Icons.info_outline_rounded, theme.colorScheme.primary),
      ToastKind.success => (Icons.check_circle_outline_rounded, const Color(0xFF10B981)),
      ToastKind.warning => (Icons.warning_amber_rounded, const Color(0xFFF59E0B)),
      ToastKind.error => (Icons.error_outline_rounded, AppColors.error),
    };

    return Material(
      color: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                toast.message,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            if (toast.actionLabel != null && toast.onAction != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  toast.onAction!();
                  onDismiss();
                },
                style: TextButton.styleFrom(foregroundColor: color),
                child: Text(toast.actionLabel!),
              ),
            ],
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onDismiss,
              splashRadius: 18,
              tooltip: 'Close',
            ),
          ],
        ),
      ),
    );
  }
}
