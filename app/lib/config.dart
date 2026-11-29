class AppConfig {
  // API_URL points to the project's backend via the platform proxy.
  // The platform API forwards requests to the container's Express backend.
  // Format: https://api.appmuse.dev/api/v1/projects/{PROJECT_ID}/backend
  // Fallback: Android emulator localhost for local development.
  // Ensure trailing slash so Dio resolves relative paths correctly (e.g. 'auth/register' not '/auth/register')
  static String get apiUrl {
    const raw = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');
    return raw.endsWith('/') ? raw : '$raw/';
  }
  // API_KEY is a project-scoped proxy credential, not a client-side secret.
  static const apiKey = String.fromEnvironment('API_KEY', defaultValue: '');
}
