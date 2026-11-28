/// Constantes de configuración de APIs del Backend y GestoPago
class ApiConstants {
  static const String defaultUrl = 'https://prueba-3-faos.onrender.com';
  static String? _customBaseUrl;

  static void setCustomBaseUrl(String url) {
    var clean = url.trim();
    try {
      final uri = Uri.parse(clean);
      if (uri.hasScheme && uri.hasAuthority) {
        clean = '${uri.scheme}://${uri.authority}';
      }
    } catch (_) {
      if (clean.endsWith('/')) {
        clean = clean.substring(0, clean.length - 1);
      }
    }
    _customBaseUrl = clean;
  }

  /// URL Base de la API REST del backend de pagos
  /// Por defecto apunta al backend en Render: https://prueba-3-faos.onrender.com
  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
      return _customBaseUrl!;
    }
    return defaultUrl;
  }

  /// Timeout estándar para peticiones HTTP en milisegundos (60s para permitir arranque en frío de Render)
  static const int connectTimeoutMs = 60000;
  static const int receiveTimeoutMs = 60000;

  // 1. Módulo de Autenticación
  static const String loginEndpoint = '/api/v1/auth/login';
  static const String registerBiometricsEndpoint = '/api/v1/auth/registrar-biometria';
  static const String loginBiometricsEndpoint = '/api/v1/auth/login-biometrico';

  // 2. Módulo de Catálogo de Productos y Servicios
  static const String productosEndpoint = '/api/v1/productos';

  // 3. Módulo Transaccional de Pagos (Fase 1: 2FA / Fase 2: Confirmación)
  static const String pagosEndpoint = '/api/v1/pagos';

  // 4. Módulo de Cuentas Bancarias y Saldos
  static const String cuentasEndpoint = '/cuentas';
  static String cuentaDetalleEndpoint(String numeroCuenta) => '/cuentas/$numeroCuenta';
  static String cuentaSaldoEndpoint(String numeroCuenta) => '/cuentas/$numeroCuenta/saldo';
  static String cuentaClienteEndpoint(String numeroCuenta) => '/cuentas/$numeroCuenta/cliente';
  static const String cuentasActivasEndpoint = '/cuentas/activas';

  // 5. Módulo de Clientes
  static const String clientesBuscarEndpoint = '/clientes/buscar';
  static const String clientesEndpoint = '/clientes';

  // Headers estándar
  static Map<String, String> defaultHeaders({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}
