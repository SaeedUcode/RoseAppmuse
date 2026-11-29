import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/models/user.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/services/auth_service.dart';

void main() {
  group('AuthNotifier', () {
    test('keeps cached user authenticated when profile refresh fails offline', () async {
      final notifier = AuthNotifier(
        auth: _FakeAuthService(
          loggedIn: true,
          cachedUser: const User(
            id: 'user-1',
            email: 'offline@appmuse.dev',
            name: 'Offline User',
          ),
          meError: Exception('offline'),
        ),
        autoCheck: false,
      );

      await notifier.checkAuth();

      expect(notifier.state, isA<Authenticated>());
      final state = notifier.state as Authenticated;
      expect(state.user.name, 'Offline User');
      expect(state.isOffline, isTrue);
    });

    test('falls back to unauthenticated when refresh fails and no cached user exists', () async {
      final notifier = AuthNotifier(
        auth: _FakeAuthService(
          loggedIn: true,
          meError: Exception('offline'),
        ),
        autoCheck: false,
      );

      await notifier.checkAuth();

      expect(notifier.state, isA<Unauthenticated>());
    });

    test('goes to Unauthenticated on a real 401 even when a cached user exists (reinstall-hang fix)', () async {
      // A DioException(401) = the session is dead (refresh already failed + cleared
      // it). The app must land on login, NOT resurrect a stale cached user as an
      // "offline" session — that was the infinite-load after a reinstall.
      final notifier = AuthNotifier(
        auth: _FakeAuthService(
          loggedIn: true,
          cachedUser: const User(id: 'user-1', email: 'stale@appmuse.dev', name: 'Stale User'),
          meError: DioException(
            requestOptions: RequestOptions(path: '/auth/me'),
            response: Response(requestOptions: RequestOptions(path: '/auth/me'), statusCode: 401),
          ),
        ),
        autoCheck: false,
      );

      await notifier.checkAuth();

      expect(notifier.state, isA<Unauthenticated>());
    });
  });
}

class _FakeAuthService implements AuthServiceBase {
  _FakeAuthService({
    required this.loggedIn,
    this.cachedUser,
    this.meError,
  });

  final bool loggedIn;
  final User? cachedUser;
  final Exception? meError;

  @override
  Future<User?> getCachedUser() async => cachedUser;

  @override
  Future<String?> getAccessToken() async => loggedIn ? 'token' : null;

  @override
  Future<User> getMe() async {
    if (meError != null) throw meError!;
    return cachedUser!;
  }

  @override
  Future<bool> isLoggedIn() async => loggedIn;

  @override
  Future<User> login(String email, String password) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() {
    throw UnimplementedError();
  }

  @override
  Future<User> register(String email, String password, String name) {
    throw UnimplementedError();
  }

  @override
  Future<User> guestSession() {
    throw UnimplementedError();
  }

  @override
  Future<void> forgotPassword(String email) {
    throw UnimplementedError();
  }

  @override
  Future<void> resetPassword(String token, String newPassword) {
    throw UnimplementedError();
  }

  @override
  Future<User> updateProfile({String? name, String? avatar}) {
    throw UnimplementedError();
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) {
    throw UnimplementedError();
  }
}
