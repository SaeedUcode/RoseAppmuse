import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/api_error.dart';
import '../services/auth_service.dart';

// ── Auth State ───────────────────────────────────────────────────────────────

sealed class AuthState {
  const AuthState();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final User user;
  final bool isOffline;
  const Authenticated(this.user, {this.isOffline = false});
}

class Unauthenticated extends AuthState {
  final String? error;
  const Unauthenticated({this.error});
}

// ── Auth Notifier ────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({AuthServiceBase? auth, bool autoCheck = true})
      : _auth = auth ?? authService,
        super(const AuthLoading()) {
    // The api_client clears a dead session (refresh failed / no token) and
    // broadcasts here — flip to Unauthenticated so the router redirects to login.
    // This works even before the navigator is mounted (the reinstall-hang fix).
    _expirySub = authSessionExpired.stream.listen((_) {
      if (!mounted) return;
      if (!AppConfig.authEnabled) {
        // No login screen exists in this mode: a dead guest session is
        // replaced by a fresh one for the same device.
        unawaited(_ensureGuestSession());
        return;
      }
      state = const Unauthenticated();
    });
    if (autoCheck) {
      checkAuth();
    }
  }

  final AuthServiceBase _auth;
  StreamSubscription<void>? _expirySub;

  @override
  void dispose() {
    _expirySub?.cancel();
    super.dispose();
  }

  /// Check whether the user is already logged in (e.g. on app start).
  /// Includes a timeout to prevent hanging on emulators where secure storage can stall.
  Future<void> checkAuth() async {
    state = const AuthLoading();
    if (!AppConfig.authEnabled) {
      await _ensureGuestSession();
      return;
    }
    try {
      final loggedIn = await _auth.isLoggedIn().timeout(
        const Duration(seconds: 5),
        onTimeout: () => false,
      );
      if (!loggedIn) {
        state = const Unauthenticated();
        return;
      }
      try {
        final user = await _auth.getMe();
        state = Authenticated(user);
      } catch (e) {
        // A real auth failure (401 → refresh already failed and cleared the
        // session) must land on login — NOT fall back to a cached user, which
        // produced an infinite "offline" load after a reinstall left a stale,
        // now-invalid token in the keystore. Only a NON-auth error (offline,
        // server, timeout) uses the cached-user offline fallback.
        if (ApiError.fromException(e).kind == ApiErrorKind.auth) {
          state = const Unauthenticated();
          return;
        }
        final cachedUser = await _auth.getCachedUser();
        if (cachedUser != null) {
          state = Authenticated(cachedUser, isOffline: true);
          return;
        }
        state = Unauthenticated(error: _extractError(e));
      }
    } catch (e) {
      state = Unauthenticated(error: _extractError(e));
    }
  }

  /// APP_AUTH=none (ADR-0046): the app has no accounts, but every feature
  /// route still needs a bearer token. A stored guest session is reused after
  /// the same /auth/me check a normal session gets; without one — or when the
  /// stored one is dead — a fresh guest session is opened for this device.
  /// Offline with a cached guest → offline mode; offline with nothing →
  /// Unauthenticated, which the router still routes to the home screen in this
  /// mode (no login route exists), and the next start or 401 retries.
  Future<void> _ensureGuestSession() async {
    try {
      final loggedIn = await _auth.isLoggedIn().timeout(
        const Duration(seconds: 5),
        onTimeout: () => false,
      );
      if (loggedIn) {
        try {
          state = Authenticated(await _auth.getMe());
          return;
        } catch (e) {
          if (ApiError.fromException(e).kind != ApiErrorKind.auth) {
            final cachedUser = await _auth.getCachedUser();
            if (cachedUser != null) {
              state = Authenticated(cachedUser, isOffline: true);
              return;
            }
          }
          // A dead session (401 → cleared) or nothing cached: open a new one.
        }
      }
      state = Authenticated(await _auth.guestSession());
    } catch (e) {
      state = Unauthenticated(error: _extractError(e));
    }
  }

  /// Log in with email and password.
  Future<void> login(String email, String password) async {
    state = const AuthLoading();
    try {
      final user = await _auth.login(email, password);
      state = Authenticated(user);
    } catch (e) {
      state = Unauthenticated(error: _extractError(e));
    }
  }

  /// Register a new account.
  Future<void> register(String email, String password, String name) async {
    state = const AuthLoading();
    try {
      final user = await _auth.register(email, password, name);
      state = Authenticated(user);
    } catch (e) {
      state = Unauthenticated(error: _extractError(e));
    }
  }

  /// Log out the current user.
  Future<void> updateProfile({String? name, String? avatar}) async {
    try {
      final user = await _auth.updateProfile(name: name, avatar: avatar);
      state = Authenticated(user);
    } catch (e) {
      // Keep current state, surface error via snackbar
      throw Exception(_extractError(e));
    }
  }

  Future<void> logout() async {
    state = const AuthLoading();
    try {
      await _auth.logout();
    } catch (_) {
      // Always transition to unauthenticated
    }
    state = const Unauthenticated();
  }

  String _extractError(dynamic e) {
    if (e is Exception) {
      return e.toString().replaceFirst('Exception: ', '');
    }
    return 'An unexpected error occurred';
  }
}

// ── Provider ─────────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
