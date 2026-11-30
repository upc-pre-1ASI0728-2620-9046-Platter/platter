/// Configuración de compilación.
///
/// Se sobrescribe con `--dart-define=API_BASE_URL=...`.
/// En el emulador de Android usa `http://10.0.2.2:8080/api/v1`.
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  static const String _rawLegalBaseUrl = String.fromEnvironment(
    'LEGAL_BASE_URL',
    defaultValue: 'https://platter.pe',
  );

  static String get legalBaseUrl {
    if (_rawLegalBaseUrl.isEmpty || _rawLegalBaseUrl == '/') {
      return Uri.base.origin;
    }
    return _rawLegalBaseUrl;
  }

  static Uri get termsUri => Uri.parse('$legalBaseUrl/terminos.html');
  static Uri get privacyUri => Uri.parse('$legalBaseUrl/privacidad.html');

  /// Tamaño máximo de foto aceptado por el backend (10 MB).
  static const int maxPhotoBytes = 10 * 1024 * 1024;
}
