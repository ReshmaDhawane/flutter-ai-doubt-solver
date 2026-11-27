/// Runtime configuration. Secrets are NEVER committed - pass them at build time:
///
///   flutter run --dart-define=AI_API_KEY=sk-... --dart-define=AI_MODEL=gpt-4o-mini
///
/// When no key is provided the app falls back to an offline mock tutor,
/// so the UI can be explored without any API account.
class AppConfig {
  static const String apiKey = String.fromEnvironment('AI_API_KEY');
  static const String model =
      String.fromEnvironment('AI_MODEL', defaultValue: 'gpt-4o-mini');
  static const String baseUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'https://api.openai.com/v1',
  );

  static bool get hasApiKey => apiKey.isNotEmpty;
}
