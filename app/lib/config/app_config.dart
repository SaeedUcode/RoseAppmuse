/// Runtime-fetched app config. Read at compile time from `--dart-define`
/// flags passed by the builder's flutter build command.
///
/// The platform passes these via:
///   flutter build apk \
///     --dart-define=APP_ARCHETYPE=game-interactive \
///     --dart-define=APP_AUTH=optional
///
/// To change the archetype mid-project, the platform updates
/// `Project.appArchetype` in the database and the container-manager
/// rebuilds the Flutter app with the new `--dart-define` value.
///
/// Defaults match today's CRUD behavior (crud-content + required auth)
/// so any Flutter build without the dart-defines falls back cleanly.
class AppConfig {
  AppConfig._();

  /// Archetype — drives which screens, widgets, and flows the AI-
  /// generated code uses. See `packages/ai-agent/src/prompts/
  /// archetype-*.txt` for the per-archetype rule set.
  ///
  /// Valid values: crud-content, utility-tool, content-reader,
  /// chat-messaging, game-interactive. Unknown values fall back to
  /// crud-content via the derived getters.
  static const String appArchetype = String.fromEnvironment(
    'APP_ARCHETYPE',
    defaultValue: 'crud-content',
  );

  /// Auth mode — required = every route needs JWT (today's default);
  /// optional = auth routes exist but authMiddleware is opt-in per
  /// route (good for games with optional leaderboards); none = no auth
  /// routes at all (pure utility or offline-only game).
  static const String authMode = String.fromEnvironment(
    'APP_AUTH',
    defaultValue: 'required',
  );

  // ── Derived flags ─────────────────────────────────────────────────
  // Computed at compile time from appArchetype. Kept as getters
  // (not `static const`) so derived logic stays in one place; Dart
  // tree-shaking still eliminates unreachable branches.

  /// Whether to render MainShell's bottom navigation bar. False for
  /// single-screen archetypes (utility) and immersive fullscreen
  /// archetypes (game). True for everyone else.
  static bool get bottomNavEnabled =>
      appArchetype != 'game-interactive' && appArchetype != 'utility-tool';

  /// Whether to include the /welcome onboarding-tour route. False for
  /// archetypes where a tour is overkill (utility, game).
  static bool get includeWelcome =>
      appArchetype != 'game-interactive' && appArchetype != 'utility-tool';

  /// Whether to render a Settings tab. Games put settings in a pause
  /// menu, not a top-level tab. Utilities typically don't have settings
  /// at all.
  static bool get includeSettingsTab =>
      appArchetype != 'game-interactive' && appArchetype != 'utility-tool';

  /// Whether to include the Profile tab. Users-of-a-timer don't have
  /// a profile. Games only need it if there's leaderboard identity.
  static bool get includeProfileTab =>
      authMode != 'none' && appArchetype != 'utility-tool';

  /// Whether the auth flow (login/register/forgot/reset routes) is
  /// mounted. When false, the app skips auth entirely — splash routes
  /// straight to the home screen.
  static bool get authEnabled => authMode != 'none';
}
