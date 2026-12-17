/// Central, environment-independent product configuration.
abstract final class AppConfig {
  static const String appName = 'Koulfdar';

  /// Set only after creating a dedicated Firebase project for Koulfdar.
  /// Never point this app at the Location Andalous project.
  static const String firebaseProjectId = 'NOT_CONFIGURED';
  static const String defaultCity = 'Casablanca';
  static const String currencyCode = 'MAD';
  static const String defaultLanguageCode = 'fr';
  static const List<String> supportedLanguageCodes = <String>['ar', 'fr', 'en'];

  static const String publicBaseUrl = 'https://koulfdar.ma';
  static const String cookPublicPath = '/c';
  static const String storageRoot = 'koulfdar';
}
