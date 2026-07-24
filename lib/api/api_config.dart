import 'dart:io';

import 'package:flutter/foundation.dart';

/// API base config for Laravel Sail.
///
/// Override at run time:
/// `flutter run --dart-define=API_HOST=192.168.0.107 --dart-define=API_PORT=8081`
class ApiConfig {
  static const String _hostOverride = String.fromEnvironment('API_HOST');
  static const String _portOverride = String.fromEnvironment('API_PORT');

  /// LAN IP of your machine (for physical devices). Change if needed.
  static const String lanHost = '192.168.0.107';

  static String get host {
    if (_hostOverride.isNotEmpty) {
      return _hostOverride;
    }
    if (kIsWeb) {
      return 'localhost';
    }
    if (Platform.isAndroid) {
      // Android emulator loopback to host machine.
      // For a physical Android device, run with:
      // --dart-define=API_HOST=192.168.0.107
      return '10.0.2.2';
    }
    return 'localhost';
  }

  static String get port {
    if (_portOverride.isNotEmpty) {
      return _portOverride;
    }
    return '8081';
  }

  static String get origin => 'http://$host:$port';

  static String get baseUrl => '$origin/api/v1';

  /// Laravel often returns `http://localhost:8081/...` — rewrite for device.
  static String resolveMediaUrl(String? url) {
    if (url == null || url.isEmpty) {
      return '';
    }
    if (url.startsWith('http://localhost') ||
        url.startsWith('http://127.0.0.1')) {
      final uri = Uri.parse(url);
      return url.replaceFirst(
        '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}',
        origin,
      );
    }
    if (url.startsWith('/')) {
      return '$origin$url';
    }
    return url;
  }
}
