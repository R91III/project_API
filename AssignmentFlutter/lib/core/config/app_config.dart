abstract final class AppConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://assignment-api-2026.runasp.net',
  );
}
