class ApiConfig {
  ApiConfig._();

  // API URL supplied when running or building the app.
  // The default is for the Android emulator.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.156.65:8001',
  );

  static const String analyzeEndpoint = '/api/analyze';
  static const String healthEndpoint = '/api/health';

  static const Duration requestTimeout = Duration(seconds: 60);
}
