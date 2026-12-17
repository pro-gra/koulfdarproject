/// Build-time environment selected with --dart-define=APP_ENV=...
enum AppEnvironment {
  development,
  production;

  static const String _configuredName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const AppEnvironment current = _configuredName == 'production'
      ? AppEnvironment.production
      : AppEnvironment.development;

  bool get isProduction => this == AppEnvironment.production;
  bool get isDevelopment => this == AppEnvironment.development;
}
