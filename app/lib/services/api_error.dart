import 'package:dio/dio.dart';

import '../theme/app_locale.dart';

/// Canonical error classification emitted by the API client. Every provider
/// / repository that talks to the backend should let errors bubble as
/// [ApiError] (or re-`throw` after state mutation) instead of swallowing
/// them into `return null`. UI code can then pick the right `ErrorCard`
/// variant and show the user what actually happened — not a generic
/// "something went wrong" banner.
///
/// Anti-pattern (DO NOT do this):
/// ```dart
/// try {
///   return await repo.create(...);
/// } catch (_) {
///   return null;  // ❌ user sees generic error, backend bug hidden
/// }
/// ```
///
/// Correct pattern:
/// ```dart
/// try {
///   return await repo.create(...);
/// } on DioException catch (e, st) {
///   state = AsyncError(ApiError.fromDio(e), st);
///   rethrow;
/// }
/// ```
/// Built-in error copy keyed by locale → message-key. These are the only
/// strings bundled in the template; everything else (feature-specific error
/// reasons) is supplied by the backend's localised `error`/`code` response.
///
/// English is the guaranteed fallback. Add a locale here when you want
/// native-language error banners in a new language — or override per-call
/// via `ApiError.copyWith(userMessage: ...)` in a feature provider.
const Map<String, Map<String, String>> _errorMessages = {
  'en': {
    'network': 'No internet connection. Check your connection and try again.',
    'auth.401': 'Your session has expired. Please log in again.',
    'auth.403': "You don't have permission to do that.",
    'notFound': 'Not found.',
    'validation': "The information doesn't look right. Please check the fields.",
    'server': 'The server had a problem. Please try again shortly.',
    'unknown': 'Something went wrong. Please try again.',
  },
  'sv': {
    'network': 'Ingen internetanslutning. Kontrollera nätet och försök igen.',
    'auth.401': 'Sessionen har gått ut. Logga in igen.',
    'auth.403': 'Du har inte behörighet att göra detta.',
    'notFound': 'Hittades inte.',
    'validation': 'Uppgifterna stämmer inte. Kontrollera fälten.',
    'server': 'Servern hade problem. Försök igen om en stund.',
    'unknown': 'Något gick fel. Försök igen.',
  },
  'es': {
    'network': 'Sin conexión a internet. Comprueba la red y vuelve a intentarlo.',
    'auth.401': 'Tu sesión ha caducado. Vuelve a iniciar sesión.',
    'auth.403': 'No tienes permiso para hacer esto.',
    'notFound': 'No encontrado.',
    'validation': 'Los datos no parecen correctos. Revisa los campos.',
    'server': 'El servidor ha tenido un problema. Inténtalo de nuevo en un momento.',
    'unknown': 'Algo salió mal. Inténtalo de nuevo.',
  },
  'de': {
    'network': 'Keine Internetverbindung. Bitte Verbindung prüfen und erneut versuchen.',
    'auth.401': 'Deine Sitzung ist abgelaufen. Bitte erneut anmelden.',
    'auth.403': 'Du hast keine Berechtigung dafür.',
    'notFound': 'Nicht gefunden.',
    'validation': 'Die Angaben stimmen nicht. Bitte die Felder prüfen.',
    'server': 'Der Server hatte ein Problem. Bitte später erneut versuchen.',
    'unknown': 'Etwas ist schiefgelaufen. Bitte erneut versuchen.',
  },
  'fr': {
    'network': "Pas de connexion Internet. Vérifiez votre réseau et réessayez.",
    'auth.401': 'Votre session a expiré. Veuillez vous reconnecter.',
    'auth.403': "Vous n'avez pas la permission de faire cela.",
    'notFound': 'Introuvable.',
    'validation': 'Les informations ne semblent pas correctes. Vérifiez les champs.',
    'server': 'Le serveur a rencontré un problème. Réessayez dans un instant.',
    'unknown': "Une erreur s'est produite. Veuillez réessayer.",
  },
};

String _msg(String key) {
  final lang = _errorMessages[activeLocale.languageCode] ?? _errorMessages['en']!;
  return lang[key] ?? _errorMessages['en']![key] ?? 'Error';
}

enum ApiErrorKind {
  /// No internet, DNS fail, socket reset, request timeout, connection refused.
  /// User-facing fix: "check your connection + retry".
  network,

  /// Request reached the server but it rejected the payload (400/422 with
  /// validation details). UI should surface per-field errors when possible.
  validation,

  /// 401/403. Token expired/missing, or the user tried to act on a resource
  /// they don't own. Refresh flow already retried once at the interceptor
  /// level before this reaches UI, so this really means "log in again" or
  /// "not allowed".
  auth,

  /// 5xx. Server blew up. Not the user's fault; retry is the right action.
  server,

  /// 404 / resource-not-found. Something the user expected isn't there.
  notFound,

  /// Anything we couldn't classify — cast-errors, parse errors, unexpected
  /// exception types. Caught by [ApiError.fromException].
  unknown,
}

class ApiError implements Exception {
  final ApiErrorKind kind;

  /// Locale-matched short message suitable for showing directly to an end
  /// user. Uses `_errorMessages[appLocale.languageCode]` by default with
  /// English fallback; feature providers may override per call.
  final String userMessage;

  /// Per-field validation errors when [kind] == validation.
  /// Keys are backend field names (`"email"`, `"password"`), values are
  /// human-readable reasons.
  final Map<String, String>? fieldErrors;

  /// Original HTTP status when available (null for network errors).
  final int? statusCode;

  /// Backend's `code` field (when it follows the AppError contract), e.g.
  /// `"INVALID_CREDENTIALS"`. Stable id UI can branch on.
  final String? backendCode;

  /// The raw cause, kept for logging / debugging. Do not show to users.
  final Object? cause;

  /// Platform-api request-id if the backend round-tripped it in the
  /// `X-Request-Id` response header. Surface in support dialogs.
  final String? requestId;

  const ApiError({
    required this.kind,
    required this.userMessage,
    this.fieldErrors,
    this.statusCode,
    this.backendCode,
    this.cause,
    this.requestId,
  });

  /// True when showing a "Retry" button makes sense.
  bool get isRetryable => kind == ApiErrorKind.network || kind == ApiErrorKind.server;

  factory ApiError.fromDio(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    final backendCode = data is Map<String, dynamic> ? data['code'] as String? : null;
    final backendMsg = data is Map<String, dynamic> ? data['error'] as String? : null;
    final requestId = e.response?.headers.value('x-request-id');

    // Network-level (no response at all) OR DNS / socket / timeout.
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.response == null) {
      return ApiError(
        kind: ApiErrorKind.network,
        userMessage: _msg('network'),
        statusCode: status,
        cause: e,
        requestId: requestId,
      );
    }

    if (status == 401 || status == 403) {
      return ApiError(
        kind: ApiErrorKind.auth,
        userMessage: status == 401 ? _msg('auth.401') : _msg('auth.403'),
        statusCode: status,
        backendCode: backendCode,
        cause: e,
        requestId: requestId,
      );
    }

    if (status == 404) {
      return ApiError(
        kind: ApiErrorKind.notFound,
        userMessage: backendMsg ?? _msg('notFound'),
        statusCode: status,
        backendCode: backendCode,
        cause: e,
        requestId: requestId,
      );
    }

    if (status != null && status >= 400 && status < 500) {
      // 400/422/etc — validation errors. Backend may supply a `fields` map.
      final rawFields = data is Map<String, dynamic> ? data['fields'] : null;
      final fieldErrors = <String, String>{};
      if (rawFields is Map) {
        rawFields.forEach((k, v) {
          if (v is String) fieldErrors[k.toString()] = v;
        });
      }
      return ApiError(
        kind: ApiErrorKind.validation,
        userMessage: backendMsg ?? _msg('validation'),
        fieldErrors: fieldErrors.isEmpty ? null : fieldErrors,
        statusCode: status,
        backendCode: backendCode,
        cause: e,
        requestId: requestId,
      );
    }

    if (status != null && status >= 500) {
      return ApiError(
        kind: ApiErrorKind.server,
        userMessage: _msg('server'),
        statusCode: status,
        backendCode: backendCode,
        cause: e,
        requestId: requestId,
      );
    }

    return ApiError(
      kind: ApiErrorKind.unknown,
      userMessage: backendMsg ?? _msg('unknown'),
      statusCode: status,
      backendCode: backendCode,
      cause: e,
      requestId: requestId,
    );
  }

  /// Fallback for non-Dio exceptions (cast errors, JSON parse failures, etc.).
  factory ApiError.fromException(Object e) {
    if (e is ApiError) return e;
    if (e is DioException) return ApiError.fromDio(e);
    return ApiError(
      kind: ApiErrorKind.unknown,
      userMessage: _msg('unknown'),
      cause: e,
    );
  }

  @override
  String toString() => 'ApiError($kind, status=$statusCode, msg=$userMessage)';
}
