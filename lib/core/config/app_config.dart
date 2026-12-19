/// Single place for product constants and feature flags.
abstract final class AppConfig {
  /// Launch city (configurable).
  static const String city = 'Casablanca';

  /// Placeholder domain for shareable cook links.
  static const String shareDomain = 'koulfdar.ma';

  /// Toggles the seasonal (Ramadan) banner on the buyer home screen.
  static const bool seasonalBannerEnabled = true;

  static const String appVersion = '1.0.0';

  /// Fee a delivering cook charges in the mock data layer.
  static const int defaultDeliveryFee = 10;

  static String cookLink(String slug) => 'https://$shareDomain/c/$slug';
}
