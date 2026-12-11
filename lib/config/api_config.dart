import 'package:flutter/foundation.dart';

/// Alamat backend (api-sepatu).
///
/// Default otomatis:
///  - Android emulator -> 10.0.2.2 (alias "localhost" komputer host)
///  - Web / iOS simulator / desktop -> localhost
///
/// HP asli / server deploy: jalankan dengan
///   flutter run --dart-define=API_URL=http://192.168.1.10:8080
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static const Duration timeout = Duration(seconds: 15);
}
