final class EnvConfig {
  const EnvConfig._();

  static const apiBaseUrl = String.fromEnvironment(
    'MANGADEX_API_BASE_URL',
    defaultValue: 'https://api.mangadex.org',
  );

  static const enableAds = bool.fromEnvironment(
    'ENABLE_ADS',
    defaultValue: false,
  );

  static Uri get apiUri => Uri.parse(apiBaseUrl);
}
