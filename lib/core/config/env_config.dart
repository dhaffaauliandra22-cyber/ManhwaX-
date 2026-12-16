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

  static const backendApiUrl = String.fromEnvironment(
    'BACKEND_API_URL',
    defaultValue: 'https://api.example.com',
  );

  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static Uri get apiUri => Uri.parse(apiBaseUrl);
}
