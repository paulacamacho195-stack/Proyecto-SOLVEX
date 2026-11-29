import 'package:flutter/foundation.dart';

/// Direccion del servidor Laravel.
///
/// - Emulador de Android: http://10.0.2.2:8000  (10.0.2.2 = el PC donde corre `php artisan serve`)
/// - Celular fisico: usa la IP de tu PC, por ejemplo
///     flutter run --dart-define=API_URL=http://192.168.1.15:8000
///   y arranca Laravel con:  php artisan serve --host=0.0.0.0
class AppConfig {
  static const String _override = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:8000';
    return 'http://localhost:8000';
  }
}
