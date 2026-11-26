/// Environment-based application configuration.
///
/// Values are injected at build/run time using `--dart-define` or
/// `--dart-define-from-file=.env` (never hardcode secrets in source code).
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://smasim825--skinai-bd-fastapi-app.us-east.modal.run',
  );

  static const int apiTimeoutSeconds = int.fromEnvironment(
    'API_TIMEOUT_SECONDS',
    defaultValue: 45,
  );

  static Duration get apiTimeout => Duration(seconds: apiTimeoutSeconds);

  /// Enforces HTTPS for all non-local API URLs.
  static bool get isSecureEndpoint {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null) return false;
    return uri.scheme == 'https' ||
        uri.host == 'localhost' ||
        uri.host == '127.0.0.1';
  }
}
