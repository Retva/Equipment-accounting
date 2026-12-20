import 'package:flutter/foundation.dart';

/// Конфигурация интеграции клиентского модуля с REST API.
class ApiConfig {
  ApiConfig._();

  /// Для Chrome/Windows — localhost; для Android-эмулятора — 10.0.2.2.
  static String get baseUrl {
    const fromEnv = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: '',
    );
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kIsWeb) return 'http://127.0.0.1:8000';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000';
      default:
        return 'http://127.0.0.1:8000';
    }
  }

  static const Duration timeout = Duration(seconds: 4);
}
