import 'package:student_card_mobile/core/utils/runtime_env.dart';

abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://transport-resolved-uniquely.ngrok-free.dev',
  );

  static const bool _forceMock = bool.fromEnvironment('USE_MOCK_API');

  static bool get useMockApi => _forceMock || isFlutterTestEnv;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
