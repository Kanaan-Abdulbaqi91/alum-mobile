import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  static const String _envApiUrl = String.fromEnvironment('API_URL');
  static const String _envFileServerUrl = String.fromEnvironment('FILE_SERVER_URL');

  static String get baseUrl {
    if (_envApiUrl.isNotEmpty) return _envApiUrl;
    if (kIsWeb) return 'http://localhost:4000/api';
    try {
      if (Platform.isAndroid) return 'http://192.168.1.10:4000/api';
    } catch (_) {}
    return 'http://localhost:4000/api';
  }

  static String get fileServerUrl {
    if (_envFileServerUrl.isNotEmpty) return _envFileServerUrl;
    if (kIsWeb) return 'http://localhost:8080/images';
    try {
      if (Platform.isAndroid) return 'http://192.168.1.10:8080/images';
    } catch (_) {}
    return 'http://localhost:8080/images';
  }
}
