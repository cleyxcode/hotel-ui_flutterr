import 'dart:io';

import 'package:flutter/foundation.dart';

/// API base config for the hosted Laravel backend.
///
/// Local override examples:
/// ```bash
/// flutter run --dart-define=API_BASE=http://192.168.0.107:8081
/// flutter run --dart-define=API_BASE=http://10.0.2.2:8081
/// ```
class ApiConfig {
  /// Production Hostinger domain.
  static const String productionOrigin =
      'https://indigo-ibex-269678.hostingersite.com';

  /// Full origin override, e.g. `http://192.168.0.107:8081`
  static const String _baseOverride = String.fromEnvironment('API_BASE');

  /// Legacy host/port overrides (still supported).
  static const String _hostOverride = String.fromEnvironment('API_HOST');
  static const String _portOverride = String.fromEnvironment('API_PORT');
  static const String _schemeOverride = String.fromEnvironment(
    'API_SCHEME',
    defaultValue: 'http',
  );

  /// LAN IP of your machine (for physical devices on local Sail).
  static const String lanHost = '192.168.0.107';

  static String get origin {
    if (_baseOverride.isNotEmpty) {
      return _baseOverride.replaceAll(RegExp(r'/$'), '');
    }

    if (_hostOverride.isNotEmpty) {
      final port = _portOverride.isNotEmpty ? ':$_portOverride' : '';
      return '$_schemeOverride://$_hostOverride$port';
    }

    // Default: hosted Laravel API.
    return productionOrigin;
  }

  static String get baseUrl => '$origin/api/v1';

  /// Rewrite localhost media URLs from Laravel to the active API origin.
  static String resolveMediaUrl(String? url) {
    if (url == null || url.isEmpty) {
      return '';
    }
    if (url.startsWith('http://localhost') ||
        url.startsWith('http://127.0.0.1') ||
        url.startsWith('http://10.0.2.2')) {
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

  /// True when talking to production Hostinger.
  static bool get isProduction => origin == productionOrigin;

  /// Helper kept for older call sites / docs.
  static String get host {
    if (_hostOverride.isNotEmpty) return _hostOverride;
    if (kIsWeb) return 'localhost';
    if (!kIsWeb && Platform.isAndroid) return '10.0.2.2';
    return 'localhost';
  }
}
