import 'dart:async';

import 'package:dio/dio.dart';

import '../config.dart';
import 'api_error.dart';
import 'secure_store.dart';

/// Broadcasts once the session is irrecoverably expired (refresh failed, or no
/// refresh token). `auth_provider` listens and flips to `Unauthenticated`, which
/// the router's redirect turns into a jump to `/auth/login`. A broadcast stream
/// is used instead of a direct `GoRouter.go` because on a fresh app start the
/// root navigator is not mounted yet — the old `rootNavigatorKey.currentContext`
/// was null, the redirect no-op'd, and the app hung on the loading screen forever
/// after a reinstall left a stale refresh token in the Android keystore. Module-
/// level singleton (mirrors `dio`); never closed.
final StreamController<void> authSessionExpired = StreamController<void>.broadcast();

void _forceSessionExpired() {
  if (!authSessionExpired.isClosed) authSessionExpired.add(null);
}

/// A 401 on an auth endpoint itself (wrong password on login, an expired/invalid
/// refresh token, forgot/reset) is a real credential failure — it must surface to
/// the caller, NOT enter the token-refresh machinery (which caused both the
/// wrong-password hang and the reinstall infinite-load).
bool _isAuthEndpoint(String path) {
  final p = path.toLowerCase();
  return p.contains('auth/login') ||
      p.contains('auth/register') ||
      p.contains('auth/refresh') ||
      p.contains('auth/forgot') ||
      p.contains('auth/reset');
}

final Dio dio = _createDio();

Dio _createDio() {
  final client = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Single-flight token refresh: the first 401 refreshes; concurrent 401s queue
  // and are released (drained) whether the refresh succeeds OR fails, so a failed
  // refresh can never leave `_isRefreshing` stuck true with requests awaiting a
  // completer that never completes (the original hang).
  bool _isRefreshing = false;
  final _refreshQueue = <Completer<void>>[];
  void drainRefreshQueue() {
    for (final c in _refreshQueue) {
      if (!c.isCompleted) c.complete();
    }
    _refreshQueue.clear();
  }

  client.interceptors.add(
    InterceptorsWrapper(
      onResponse: (response, handler) {
        // Validate pagination payload shape
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          if (data.containsKey('total') && data.containsKey('page') && !data.containsKey('items')) {
            print('WARNING: API response looks like a paginated list but is missing the "items" key. '
                'Check your backend route to ensure it uses paginatedResponse() correctly.');
          }
        }
        return handler.next(response);
      },
      onRequest: (options, handler) async {
        // Add the project-scoped proxy credential when the companion injects one.
        if (AppConfig.apiKey.isNotEmpty) {
          options.headers['X-API-Key'] = AppConfig.apiKey;
        }

        // Add auth token if available
        final token = await secureStore.read('access_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        return handler.next(options);
      },
      onError: (error, handler) async {
        final isRefreshableUnauthorized =
            error.response?.statusCode == 401 && !_isAuthEndpoint(error.requestOptions.path);

        if (isRefreshableUnauthorized) {
          // A refresh is already in flight — wait for it, then retry once.
          if (_isRefreshing) {
            final completer = Completer<void>();
            _refreshQueue.add(completer);
            await completer.future;
            final newToken = await secureStore.read('access_token');
            if (newToken != null && newToken.isNotEmpty) {
              try {
                error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
                final retry = await client.fetch(error.requestOptions);
                return handler.resolve(retry);
              } catch (_) {
                // fall through to the classified error below
              }
            }
            // The refresh that we waited on failed (session cleared) — surface the
            // error instead of hanging.
            return handler.next(error.copyWith(error: ApiError.fromDio(error)));
          }

          // We own the refresh. `refreshed` gates the retry AND the token-wipe so
          // that (a) the latch/queue always release in `finally`, and (b) a fresh
          // token is never deleted just because the post-refresh retry threw.
          _isRefreshing = true;
          var refreshed = false;
          try {
            final refreshToken = await secureStore.read('refresh_token');
            if (refreshToken != null && refreshToken.isNotEmpty) {
              final refreshDio = Dio(BaseOptions(
                baseUrl: AppConfig.apiUrl,
                headers: {
                  if (AppConfig.apiKey.isNotEmpty) 'X-API-Key': AppConfig.apiKey,
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ));
              final res = await refreshDio.post('auth/refresh', data: {'refreshToken': refreshToken});
              final newAccess = res.data['accessToken'] as String?;
              final newRefresh = res.data['refreshToken'] as String?;
              if (newAccess != null && newAccess.isNotEmpty) {
                await secureStore.write('access_token', newAccess);
                if (newRefresh != null) await secureStore.write('refresh_token', newRefresh);
                refreshed = true;
              }
            }
          } catch (_) {
            // Refresh threw (e.g. 401 "Invalid refresh token") — refreshed stays false.
          } finally {
            _isRefreshing = false;
            drainRefreshQueue();
          }

          if (refreshed) {
            final newAccess = await secureStore.read('access_token');
            try {
              error.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
              final retry = await client.fetch(error.requestOptions);
              return handler.resolve(retry);
            } catch (_) {
              // The retry failed for some OTHER reason — surface it, but keep the
              // freshly-refreshed tokens (do NOT wipe the session).
              return handler.next(error.copyWith(error: ApiError.fromDio(error)));
            }
          }

          // No refresh token, or the refresh failed → the session is dead. Clear
          // the stale credentials and signal the app to route to login (works even
          // before the navigator is mounted, unlike the old context-based redirect).
          await secureStore.delete('access_token');
          await secureStore.delete('refresh_token');
          await secureStore.delete('cached_user');
          _forceSessionExpired();
          return handler.next(error.copyWith(error: ApiError.fromDio(error)));
        }

        // Attach an ApiError to the DioException so callers have a type-classified
        // handle without each provider re-implementing the network/validation/auth/
        // server branching.
        final classified = ApiError.fromDio(error);
        final enriched = error.copyWith(error: classified);
        return handler.next(enriched);
      },
    ),
  );

  return client;
}
