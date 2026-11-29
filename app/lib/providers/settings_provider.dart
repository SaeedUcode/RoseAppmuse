import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/secure_store.dart';

/// App-level user preferences that survive restart.
///
/// Currently covers ThemeMode + haptic toggle. Extend by adding fields to
/// [AppSettings], updating [copyWith] and the serialize pair, and exposing
/// a setter on the notifier.
class AppSettings {
  final ThemeMode themeMode;
  final bool hapticsEnabled;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.hapticsEnabled = true,
  });

  AppSettings copyWith({ThemeMode? themeMode, bool? hapticsEnabled}) => AppSettings(
        themeMode: themeMode ?? this.themeMode,
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'hapticsEnabled': hapticsEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == json['themeMode'],
          orElse: () => ThemeMode.system,
        ),
        hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      );
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  static const _storageKey = 'app_settings_v1';

  Future<void> _load() async {
    // secureStore.read never throws or hangs (timeout → null); a corrupt or
    // missing blob just falls through to defaults, and the next write fixes it.
    final raw = await secureStore.read(_storageKey);
    if (raw == null) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      state = AppSettings.fromJson(map);
    } catch (_) {
      // Corrupt blob — keep defaults; next write overwrites it.
    }
  }

  Future<void> _persist() async {
    await secureStore.write(_storageKey, jsonEncode(state.toJson()));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _persist();
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    state = state.copyWith(hapticsEnabled: enabled);
    await _persist();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);
