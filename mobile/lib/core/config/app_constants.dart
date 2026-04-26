import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

class AppConstants {
  AppConstants._();

  static const String appName = 'InvenAudit';

  /// Can be overridden at build/run time:
  /// flutter run --dart-define=API_BASE_URL=http://<host>:8080/api/v1
  static const String _apiBaseUrlOverride =
      String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) {
      return _apiBaseUrlOverride;
    }

    if (kIsWeb) {
      return 'http://localhost:8080/api/v1';
    }

    // Android emulator maps host machine localhost to 10.0.2.2.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api/v1';
    }

    // Windows/macOS/Linux/iOS simulator use localhost by default.
    return 'http://localhost:8080/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
