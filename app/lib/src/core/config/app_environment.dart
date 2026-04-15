class AppEnvironment {
  const AppEnvironment({
    required this.name,
    required this.apiBaseUrl,
    required this.wsBaseUrl,
    required this.enablePreviewAuth,
    this.googleClientId = '',
    this.googleServerClientId = '',
    this.appleServiceId = '',
    this.appleRedirectUrl = '',
  });

  factory AppEnvironment.fromDefines() {
    return AppEnvironment(
      name: const String.fromEnvironment(
        'APP_ENV',
        defaultValue: 'development',
      ),
      apiBaseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://localhost:3000/api',
      ),
      wsBaseUrl: const String.fromEnvironment(
        'WS_BASE_URL',
        defaultValue: 'http://localhost:3000/live',
      ),
      enablePreviewAuth: const bool.fromEnvironment(
        'ENABLE_PREVIEW_AUTH',
        defaultValue: true,
      ),
      googleClientId: const String.fromEnvironment(
        'GOOGLE_CLIENT_ID',
        defaultValue: '',
      ),
      googleServerClientId: const String.fromEnvironment(
        'GOOGLE_SERVER_CLIENT_ID',
        defaultValue: '',
      ),
      appleServiceId: const String.fromEnvironment(
        'APPLE_SERVICE_ID',
        defaultValue: '',
      ),
      appleRedirectUrl: const String.fromEnvironment(
        'APPLE_REDIRECT_URL',
        defaultValue: '',
      ),
    );
  }

  final String name;
  final String apiBaseUrl;
  final String wsBaseUrl;
  final bool enablePreviewAuth;
  final String googleClientId;
  final String googleServerClientId;
  final String appleServiceId;
  final String appleRedirectUrl;

  String? get googleClientIdOrNull =>
      googleClientId.isEmpty ? null : googleClientId;

  String? get googleServerClientIdOrNull =>
      googleServerClientId.isEmpty ? null : googleServerClientId;

  String? get appleServiceIdOrNull =>
      appleServiceId.isEmpty ? null : appleServiceId;

  String? get appleRedirectUrlOrNull =>
      appleRedirectUrl.isEmpty ? null : appleRedirectUrl;
}
