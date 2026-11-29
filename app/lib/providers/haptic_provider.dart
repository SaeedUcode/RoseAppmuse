import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_provider.dart';

/// Haptic feedback wrapper with a user-preference veto.
///
/// Use everywhere the app has a button press, list tap, swipe-action, or
/// pull-to-refresh. The template wires `selection()` into `ElevatedButton`
/// / `FilledButton` taps automatically via `HapticButton`; new feature
/// widgets that call `onPressed` handlers directly should fire the same
/// via `ref.read(hapticProvider.notifier).selection()` before doing the work
/// (`ref.read(hapticProvider)` is the immutable `HapticPreferences` state — the
/// haptic methods live on the notifier).
///
/// iOS-respectful: calls `HapticFeedback.*` only when
/// `state.enabled == true`. Default is `true`; a settings screen can expose
/// a toggle.
///
/// ```dart
/// ElevatedButton(
///   onPressed: () {
///     ref.read(hapticProvider.notifier).selection();
///     _save();
///   },
///   child: const Text('Save'),
/// );
/// ```
class HapticPreferences {
  final bool enabled;
  const HapticPreferences({this.enabled = true});

  HapticPreferences copyWith({bool? enabled}) => HapticPreferences(enabled: enabled ?? this.enabled);
}

class HapticNotifier extends StateNotifier<HapticPreferences> {
  HapticNotifier(this._ref) : super(const HapticPreferences()) {
    _sync();
    _ref.listen<AppSettings>(settingsProvider, (_, next) {
      state = state.copyWith(enabled: next.hapticsEnabled);
    });
  }

  final Ref _ref;

  void _sync() {
    state = state.copyWith(enabled: _ref.read(settingsProvider).hapticsEnabled);
  }

  /// Subtle tick — use for button press, list-item tap, nav-bar selection.
  Future<void> selection() async {
    if (!state.enabled) return;
    await HapticFeedback.selectionClick();
  }

  /// Light impact — use for pull-to-refresh, slide-to-delete reveal,
  /// completion of an async action.
  Future<void> light() async {
    if (!state.enabled) return;
    await HapticFeedback.lightImpact();
  }

  /// Medium impact — use for destructive actions, long-press menus,
  /// elevated emphasis on a state change.
  Future<void> medium() async {
    if (!state.enabled) return;
    await HapticFeedback.mediumImpact();
  }

  /// Heavy impact — use sparingly; errors or strongly negative confirmations.
  Future<void> heavy() async {
    if (!state.enabled) return;
    await HapticFeedback.heavyImpact();
  }

  /// Prefer updating via `settingsProvider.setHapticsEnabled` which persists.
  /// This setter is kept for in-memory overrides (tests, kiosks).
  void setEnabled(bool value) => state = state.copyWith(enabled: value);
}

final hapticProvider = StateNotifierProvider<HapticNotifier, HapticPreferences>((ref) => HapticNotifier(ref));
