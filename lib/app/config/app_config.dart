/// Central, environment-independent product configuration.
abstract final class AppConfig {
  static const String appName = 'Koulfdar';
  static const String defaultCity = 'Casablanca';
  static const String currencyCode = 'MAD';
  static const String defaultLanguageCode = 'fr';
  static const List<String> supportedLanguageCodes = <String>['ar', 'fr', 'en'];

  static const String publicBaseUrl = 'https://koulfdar.ma';
  static const String cookPublicPath = '/c';

  /// Feature flags for optional frontend sections.
  static const bool showSeasonalBanner = true;
}
