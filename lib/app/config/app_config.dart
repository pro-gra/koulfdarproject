/// Central, environment-independent product configuration.
abstract final class AppConfig {
  /// The product name is intentionally defined in exactly one place.
  static const String appName = 'Koulfdar';

  static const String firebaseProjectId = 'locationandalous';
  static const String defaultCity = 'Casablanca';
  static const String currencyCode = 'MAD';
  static const String defaultLanguageCode = 'fr';
  static const List<String> supportedLanguageCodes = <String>[
    'ar',
    'fr',
    'en',
  ];

  static const String publicBaseUrl = 'https://koulfdar.ma';
  static const String cookPublicPath = '/c';
  static const String storageRoot = 'koulfdar';
}
