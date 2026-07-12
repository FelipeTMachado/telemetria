import 'dart:io' show Platform;

/// Padrão de Configuração Centralizada (Configuration Pattern)
/// Isola configurações mutáveis do resto da aplicação.
class AppConfig {
  // Para emuladores Android enxergarem o localhost da máquina hospedeira, 
  // usa-se o IP especial 10.0.2.2. Para iOS ou Web, usa-se localhost.
  static String baseUrl = 'http://192.168.1.61:3000';
}
