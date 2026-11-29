import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/main_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_screen.dart';
import 'screens/auth/reset_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'providers/first_launch_provider.dart';
import 'widgets/animated_splash.dart';
import 'widgets/onboarding_tour.dart';
import 'config/app_config.dart';
import 'theme/app_locale.dart';
import 'screens/community_screen.dart';

const _appmuseInitialRoute = '/';

Widget _loginScreen() => const LoginScreen();
Widget _registerScreen() => const RegisterScreen();
Widget _forgotScreen() => const ForgotScreen();
Widget _resetScreen(String token) => ResetScreen(token: token);
Widget _homeScreen() => const HomeScreen();
Widget _profileScreen() => const ProfileScreen();
// ── Auth refresh bridge ──────────────────────────────────────────────────────

class _AuthRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

// ── Router ───────────────────────────────────────────────────────────────────

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

CustomTransitionPage<void> _buildPageWithTransition(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier();
  ref.listen<AuthState>(authProvider, (_, __) {
    refreshNotifier.notify();
  });
  // Also re-run the redirect when the first-launch state loads from secure
  // storage — the `seenTour` flag gates the /welcome route and the initial
  // build is `loaded: false`, so without this the tour silently skips.
  ref.listen<FirstLaunchState>(firstLaunchProvider, (_, __) {
    refreshNotifier.notify();
  });
  ref.onDispose(() => refreshNotifier.dispose());

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: _appmuseInitialRoute,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final firstLaunch = ref.read(firstLaunchProvider);
      final location = state.uri.toString();
      final isAuthRoute = location.startsWith('/auth');
      final isSplash = location == '/splash';
      final isWelcome = location == '/welcome';

      // While loading, stay on auth/splash screens (avoids flicker during login)
      if (authState is AuthLoading) {
        if (isSplash || isAuthRoute) return null;
        return '/splash';
      }

      // Not logged in → go to login (unless already on auth page).
      // If auth is disabled entirely (utility / game archetype with
      // APP_AUTH=none) there IS no /auth/login route — skip straight to
      // home. Without this guard every non-auth app crashes on startup
      // because GoRouter redirects to a route that was not registered.
      if (authState is Unauthenticated) {
        if (!AppConfig.authEnabled) {
          return isSplash || isWelcome ? _appmuseInitialRoute : null;
        }
        return isAuthRoute ? null : '/auth/login';
      }

      // Logged in → maybe show the onboarding tour first, then home
      if (authState is Authenticated) {
        if (AppConfig.includeWelcome && firstLaunch.loaded && !firstLaunch.seenTour) {
          return isWelcome ? null : '/welcome';
        }
        if (isAuthRoute || isSplash || isWelcome) return _appmuseInitialRoute;
      }

      return null;
    },
    routes: [
      // ── Splash (shown while checking auth state) ──────────────────────
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _buildPageWithTransition(const _SplashScreen(), state),
      ),

      // ── Auth routes (omitted when AppConfig.authEnabled is false) ────
      if (AppConfig.authEnabled) ...[
        GoRoute(
          path: '/auth/login',
          pageBuilder: (context, state) => _buildPageWithTransition(_loginScreen(), state),
        ),
        GoRoute(
          path: '/auth/register',
          pageBuilder: (context, state) => _buildPageWithTransition(_registerScreen(), state),
        ),
        GoRoute(
          path: '/auth/forgot-password',
          pageBuilder: (context, state) => _buildPageWithTransition(_forgotScreen(), state),
        ),
        GoRoute(
          path: '/auth/reset-password',
          pageBuilder: (context, state) =>
              _buildPageWithTransition(_resetScreen(state.uri.queryParameters['token'] ?? ''), state),
        ),
      ],

      // ── Welcome / first-launch onboarding tour ───────────────────────
      // AI: update the TourPage list below during Todo 2 so the 3-4 cards
      // describe the user's actual app features. Copy MUST be in the
      // app's chosen language (see `lib/theme/app_locale.dart`). Omitted
      // entirely when AppConfig.includeWelcome is false (utility/game).
      if (AppConfig.includeWelcome)
        GoRoute(
          path: '/welcome',
          pageBuilder: (context, state) => _buildPageWithTransition(
            OnboardingTour(
              pages: const [
                TourPage(
                  icon: Icons.waving_hand_rounded,
                  title: 'خوش آمدید',
                  description: 'مروری کوتاه بر کارهایی که این برنامه می‌تواند برایتان انجام دهد.',
                ),
                TourPage(
                  icon: Icons.rocket_launch_rounded,
                  title: 'شروع کنید',
                  description: 'وارد شوید، پروفایل خود را تنظیم کنید و بلافاصله شروع کنید.',
                ),
                TourPage(
                  icon: Icons.celebration_rounded,
                  title: "آماده‌اید",
                  description: "برای ورود به برنامه، دکمهٔ زیر را بزنید. تنظیمات همیشه از طریق پروفایل شما در دسترس است.",
                ),
              ],
              onFinished: () => context.go(_appmuseInitialRoute),
            ),
            state,
          ),
        ),

      // ── Main app (shell with bottom nav) ─────────────────────────────
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => _buildPageWithTransition(_homeScreen(), state),
          ),
          if (AppConfig.includeProfileTab)
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) => _buildPageWithTransition(_profileScreen(), state),
            ),
          if (AppConfig.includeSettingsTab)
            GoRoute(
              path: '/settings',
              pageBuilder: (context, state) => _buildPageWithTransition(const SettingsScreen(), state),
            ),
          GoRoute(
            path: '/community',
            pageBuilder: (context, state) => _buildPageWithTransition(const CommunityScreen(), state),
          ),
        ],
      ),
    ],
  );
});

// ── Splash screen ────────────────────────────────────────────────────────────
// Auto-reads the app's title from `MaterialApp.title`, so renaming the app
// propagates to the splash without separate edits. `AnimatedSplash` paints
// a gradient bg, monogrammed logo, and tagline — much more polished than
// the old plain-text splash. AI: pass a `tagline` during Todo 2 for extra
// wow (one short line in the app's locale language).

class _SplashScreen extends ConsumerWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to auth state — when it changes from Loading, navigate.
    // For no-auth archetypes (APP_AUTH=none) Unauthenticated is the
    // expected terminal state; route straight to home instead of /auth/login
    // (which doesn't exist when AppConfig.authEnabled is false).
    ref.listen(authProvider, (prev, next) {
      if (next is Unauthenticated) {
        context.go(AppConfig.authEnabled ? '/auth/login' : _appmuseInitialRoute);
      } else if (next is Authenticated) {
        context.go(_appmuseInitialRoute);
      }
    });
    return const AnimatedSplash(title: appTitle);
  }
}

