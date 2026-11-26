import 'package:flutter/foundation.dart';

/// Endereço da API do Zorba's (json-server rodando a pasta /api).
///
/// - Web / Windows: o servidor está na mesma máquina -> localhost.
/// - Emulador Android: 10.0.2.2 é o "localhost" do computador visto pelo emulador.
/// - Celular físico: rode com
///   flutter run --dart-define=API_URL=http://IP_DO_SEU_PC:3000
class ApiConfig {
  static const String _urlDefinida = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_urlDefinida.isNotEmpty) return _urlDefinida;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  /// Tempo máximo de espera de uma requisição.
  static const Duration timeout = Duration(seconds: 10);
}
