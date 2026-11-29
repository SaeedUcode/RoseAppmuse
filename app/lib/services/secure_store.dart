import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A timeout- and error-hardened wrapper around [FlutterSecureStorage].
///
/// On Android the `encryptedSharedPreferences` backend (Jetpack Security's
/// `EncryptedSharedPreferences`) performs keystore crypto on the platform
/// thread. On some physical devices — and notably right after an app UPDATE
/// that reuses an existing keystore master key — the very first read or write
/// can block for a long time, or never return at all. Any `await` on such a
/// call then freezes forever: the Dio `onRequest` interceptor never dispatches
/// the request, or the post-login/register token save never completes, and the
/// UI is stuck on a spinner with no error and no timeout (the HTTP timeouts
/// don't apply — the request was never sent).
///
/// Every operation here is bounded by a timeout and swallows errors, so a slow
/// or broken keystore degrades to "no stored value" / "not persisted" instead
/// of a hung screen. On a healthy device reads/writes complete in a few
/// milliseconds, far under the bound, so the happy path is unaffected.
class SecureStore {
  SecureStore._();

  /// Global singleton — mirrors the module-level `dio`/`authService` idiom.
  static final SecureStore instance = SecureStore._();

  static const _storage = FlutterSecureStorage(
    // Keep encryptedSharedPreferences to avoid keystore issues on emulators
    // without a lockscreen; the timeouts below cover the physical-device hang.
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// A single platform-channel call to the keystore should be near-instant.
  /// Five seconds is generous headroom for a cold first access while still
  /// guaranteeing the UI can never be frozen by the store.
  static const _timeout = Duration(seconds: 5);

  /// Read a value, or `null` on any error/timeout (treated as "not stored").
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key).timeout(_timeout);
    } catch (_) {
      return null;
    }
  }

  /// Persist a value best-effort. A failed/slow write must never freeze the
  /// caller — the in-memory session still works; only cross-launch persistence
  /// is lost.
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value).timeout(_timeout);
    } catch (_) {
      // best-effort
    }
  }

  /// Delete a value best-effort.
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key).timeout(_timeout);
    } catch (_) {
      // best-effort
    }
  }
}

/// Global hardened secure-storage instance used across the app.
final secureStore = SecureStore.instance;
