import 'dart:convert';
import 'dart:math';

import '../models/user.dart';
import 'api_client.dart';
import 'secure_store.dart';

abstract class AuthServiceBase {
  Future<User> register(String email, String password, String name);

  Future<User> login(String email, String password);

  /// Open or resume the per-device guest session of an app without accounts
  /// (APP_AUTH=none). Same token/user handling as [login].
  Future<User> guestSession();

  Future<void> logout();

  Future<User> getMe();

  Future<String?> getAccessToken();

  Future<bool> isLoggedIn();

  Future<User?> getCachedUser();

  Future<void> forgotPassword(String email);

  Future<void> resetPassword(String token, String newPassword);

  Future<User> updateProfile({String? name, String? avatar});

  Future<void> changePassword(String currentPassword, String newPassword);
}

class AuthService implements AuthServiceBase {
  // Timeout-hardened secure storage: a slow/hanging Android keystore must never
  // freeze login/register (see secure_store.dart).
  final _storage = secureStore;

  static const _cachedUserKey = 'cached_user';
  static const _deviceIdKey = 'device_id';
  static const _deviceIdAlphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';

  /// Open (or resume) the per-device guest session of an app without accounts
  /// (APP_AUTH=none; ADR-0046). Every feature route requires a bearer token,
  /// so the app sends a device id — generated once, kept in secure storage,
  /// never cleared by logout — to POST /auth/guest and stores the answer
  /// exactly like a login. The backend keeps one guest user per device id.
  @override
  Future<User> guestSession() async {
    final deviceId = await _deviceId();
    final response = await dio.post('auth/guest', data: {'deviceId': deviceId});

    final data = response.data as Map<String, dynamic>;
    await _saveTokens(data);
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _saveUser(user);
    return user;
  }

  Future<String> _deviceId() async {
    final existing = await _storage.read(_deviceIdKey);
    if (existing != null && existing.length >= 16) return existing;
    final random = Random.secure();
    final fresh = List.generate(
      32,
      (_) => _deviceIdAlphabet[random.nextInt(_deviceIdAlphabet.length)],
    ).join();
    await _storage.write(_deviceIdKey, fresh);
    return fresh;
  }

  /// Register a new user account.
  /// POST /auth/register
  @override
  Future<User> register(String email, String password, String name) async {
    final response = await dio.post('auth/register', data: {
      'email': email,
      'password': password,
      'name': name,
    });

    final data = response.data as Map<String, dynamic>;
    await _saveTokens(data);
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _saveUser(user);
    return user;
  }

  /// Log in with email and password.
  /// POST /auth/login
  @override
  Future<User> login(String email, String password) async {
    final response = await dio.post('auth/login', data: {
      'email': email,
      'password': password,
    });

    final data = response.data as Map<String, dynamic>;
    await _saveTokens(data);
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _saveUser(user);
    return user;
  }

  /// Log out the current user.
  /// POST /auth/logout
  @override
  Future<void> logout() async {
    try {
      final refreshToken = await _storage.read('refresh_token');
      await dio.post('auth/logout', data: {
        if (refreshToken != null) 'refreshToken': refreshToken,
      });
    } catch (_) {
      // Always clear tokens even if the request fails
    }
    await _clearTokens();
  }

  /// Get the current authenticated user.
  /// GET /auth/me
  @override
  Future<User> getMe() async {
    final response = await dio.get('auth/me');
    final data = response.data as Map<String, dynamic>;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _saveUser(user);
    return user;
  }

  /// Read the stored access token.
  @override
  Future<String?> getAccessToken() async {
    return await _storage.read('access_token');
  }

  /// Check whether the user has a stored token.
  @override
  Future<bool> isLoggedIn() async {
    final token = await _storage.read('access_token');
    return token != null && token.isNotEmpty;
  }

  @override
  Future<User?> getCachedUser() async {
    final raw = await _storage.read(_cachedUserKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      return User.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      await _storage.delete(_cachedUserKey);
      return null;
    }
  }

  /// Request a password reset email.
  /// POST /auth/forgot-password
  @override
  Future<void> forgotPassword(String email) async {
    await dio.post('auth/forgot-password', data: {'email': email});
  }

  /// Reset password using a token from the reset email.
  /// POST /auth/reset-password
  @override
  Future<void> resetPassword(String token, String newPassword) async {
    await dio.post('auth/reset-password', data: {
      'token': token,
      'password': newPassword,
    });
  }

  /// Update profile (name, avatar).
  /// PUT /auth/me
  @override
  Future<User> updateProfile({String? name, String? avatar}) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (avatar != null) data['avatar'] = avatar;
    final res = await dio.put('auth/me', data: data);
    final user = User.fromJson(res.data['user'] as Map<String, dynamic>);
    await _saveUser(user);
    return user;
  }

  /// Change password (requires current password).
  /// POST /auth/change-password
  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    await dio.post('auth/change-password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  // ── Private helpers ──────────────────────────────────────────────────

  Future<void> _saveTokens(Map<String, dynamic> data) async {
    final accessToken = data['accessToken'] as String?;
    final refreshToken = data['refreshToken'] as String?;

    if (accessToken != null) {
      await _storage.write('access_token', accessToken);
    }
    if (refreshToken != null) {
      await _storage.write('refresh_token', refreshToken);
    }
  }

  Future<void> _clearTokens() async {
    await _storage.delete('access_token');
    await _storage.delete('refresh_token');
    await _storage.delete(_cachedUserKey);
  }

  Future<void> _saveUser(User user) async {
    await _storage.write(_cachedUserKey, jsonEncode(user.toJson()));
  }
}

/// Global singleton instance of [AuthService].
final authService = AuthService();
