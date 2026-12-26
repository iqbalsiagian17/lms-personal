class AppEnv {
  AppEnv._();

  static const String env = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Works with `adb reverse tcp:8000 tcp:8000` on physical Android device
    // or directly on desktop/web. Override with --dart-define=API_BASE_URL=...
    defaultValue: 'http://localhost:8000/api/v1',
  );

  static bool get isDev => env == 'dev';
  static bool get isProd => env == 'prod';
}
