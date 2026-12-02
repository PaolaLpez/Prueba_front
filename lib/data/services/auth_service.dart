import '../../core/constants/api_constants.dart';
import '../models/client_profile_model.dart';
import '../models/user_model.dart';
import 'api_client.dart';

/// Servicio de autenticación y sesiones
class AuthService {
  final ApiClient _apiClient;

  AuthService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  /// Inicia sesión utilizando usuario y contraseña (POST /api/v1/auth/login)
  Future<UserModel> login({required String username, required String password}) async {
    final response = await _apiClient.post(
      ApiConstants.loginEndpoint,
      body: {
        'username': username.trim(),
        'password': password.trim(),
      },
    );

    if (response is Map<String, dynamic>) {
      final clienteId = response['clienteId'] is int
          ? response['clienteId'] as int
          : int.tryParse(response['clienteId']?.toString() ?? '0') ?? 0;
      final token = response['token']?.toString();

      String? realNumeroCuenta;
      if (clienteId > 0) {
        try {
          final profile = await getClientProfile(clienteId, token: token);
          if (profile != null && profile.numeroCuenta != null && profile.numeroCuenta!.isNotEmpty) {
            realNumeroCuenta = profile.numeroCuenta;
          }
        } catch (_) {}
      }

      final emailClean = username.contains('@') ? username.trim() : (response['correo'] ?? response['username'] ?? username);
      return UserModel.fromJson(
        response,
        usernameFallback: username,
        correoFallback: emailClean,
        numeroCuenta: realNumeroCuenta ?? response['numeroCuenta']?.toString(),
      );
    }

    throw ApiException(
      statusCode: 500,
      message: 'Respuesta inválida del servidor en la autenticación',
    );
  }

  /// Obtiene los datos completos del perfil del cliente (POST /clientes/consulta con {id: clienteId})
  Future<ClientProfileModel?> getClientProfile(int clienteId, {String? token}) async {
    try {
      final response = await _apiClient.post(
        '${ApiConstants.clientesEndpoint}/consulta',
        body: {'id': clienteId},
        token: token,
      );

      if (response is List && response.isNotEmpty) {
        return ClientProfileModel.fromJson(response.first as Map<String, dynamic>);
      } else if (response is Map<String, dynamic>) {
        return ClientProfileModel.fromJson(response);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Actualiza los datos permitidos del cliente (PUT /clientes)
  Future<ClientProfileModel> updateClientProfile(Map<String, dynamic> updateData, {String? token}) async {
    final response = await _apiClient.put(
      ApiConstants.clientesEndpoint,
      body: updateData,
      token: token,
    );

    if (response is Map<String, dynamic>) {
      return ClientProfileModel.fromJson(response);
    }

    throw ApiException(
      statusCode: 500,
      message: 'No se pudo actualizar la información del cliente',
    );
  }

  /// Registra un nuevo cliente y genera sus credenciales bancarias y de login (POST /clientes)
  Future<Map<String, dynamic>> register({
    required String nombre,
    required String apellidoPaterno,
    required String apellidoMaterno,
    required String correo,
    required String telefono,
    String? telefonoAlternativo,
    String? ocupacion,
    String? empresa,
    double ingresoMensual = 30000.0,
    required String password,
    required String curp,
    required String rfc,
    required String fechaNacimiento,
    Map<String, dynamic>? domicilio,
    String sexo = 'FEMENINO',
    String nacionalidad = 'MEXICANA',
    String estadoCivil = 'SOLTERO',
    double saldoInicial = 0.0,
  }) async {
    final curpUpper = curp.trim().toUpperCase();
    String sexoFinal = sexo;
    if (curpUpper.length >= 11) {
      final genderChar = curpUpper[10];
      if (genderChar == 'H') {
        sexoFinal = 'MASCULINO';
      } else if (genderChar == 'M') {
        sexoFinal = 'FEMENINO';
      }
    }

    final body = <String, dynamic>{
      'nombre': nombre.trim(),
      'apellidoPaterno': apellidoPaterno.trim(),
      'apellidoMaterno': apellidoMaterno.trim(),
      'correo': correo.trim().toLowerCase(),
      'telefonoMovil': telefono.trim(),
      'password': password.trim(),
      'curp': curpUpper,
      'rfc': rfc.trim().toUpperCase(),
      'fechaNacimiento': fechaNacimiento.trim(),
      'sexo': sexoFinal,
      'nacionalidad': nacionalidad,
      'estadoCivil': estadoCivil,
      'ingresoMensual': ingresoMensual > 0 ? ingresoMensual : 30000.0,
      'saldoInicial': saldoInicial,
      'domicilio': domicilio ?? {
        'calle': 'Av Insurgentes Sur',
        'numeroExterior': '120',
        'numeroInterior': '',
        'colonia': 'Juarez',
        'municipio': 'Cuauhtemoc',
        'estado': 'Ciudad de Mexico',
        'codigoPostal': '06600',
        'pais': 'Mexico',
      },
    };

    if (telefonoAlternativo != null && telefonoAlternativo.trim().isNotEmpty) {
      body['telefonoAlternativo'] = telefonoAlternativo.trim();
    }
    if (ocupacion != null && ocupacion.trim().isNotEmpty) {
      body['ocupacion'] = ocupacion.trim();
    }
    if (empresa != null && empresa.trim().isNotEmpty) {
      body['empresa'] = empresa.trim();
    }

    final response = await _apiClient.post(
      ApiConstants.clientesEndpoint,
      body: body,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }

    throw ApiException(
      statusCode: 500,
      message: 'Error al registrar nuevo usuario en el sistema',
    );
  }

  /// Obtiene todos los clientes registrados en la plataforma (GET /clientes)
  Future<List<ClientProfileModel>> getAllClients({String? token}) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.clientesEndpoint,
        token: token,
      );

      if (response is List) {
        return response
            .map((e) => ClientProfileModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      // Fallback: Si no responde GET directo, usamos POST /clientes/consulta vacío
      try {
        final fallback = await _apiClient.post(
          '${ApiConstants.clientesEndpoint}/consulta',
          body: {},
          token: token,
        );
        if (fallback is List) {
          return fallback
              .map((e) => ClientProfileModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
      return [];
    }
  }

  /// Cambia el estatus de un usuario (Dar de Alta / Dar de Baja) (PUT /clientes/{id}/estatus)
  Future<bool> changeClientStatus(int clienteId, bool activo, {String? token}) async {
    try {
      final endpoint = '${ApiConstants.clientesEndpoint}/$clienteId/estatus?activo=$activo';
      await _apiClient.put(
        endpoint,
        body: {},
        token: token,
      );
      return true;
    } catch (e) {
      // Intentar endpoints dedicados /alta o /baja
      try {
        final sub = activo ? 'alta' : 'baja';
        await _apiClient.put(
          '${ApiConstants.clientesEndpoint}/$clienteId/$sub',
          body: {},
          token: token,
        );
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  /// Realiza una transferencia administrativa o entre cuentas (POST /cuentas/transferir)
  Future<Map<String, dynamic>> transferFunds({
    required String fromAccount,
    required String toAccount,
    required double amount,
    String concept = 'Transferencia Administrativa',
    String? token,
  }) async {
    final response = await _apiClient.post(
      '${ApiConstants.cuentasEndpoint}/transferir',
      body: {
        'numeroCuentaOrigen': fromAccount.trim(),
        'numeroCuentaDestino': toAccount.trim(),
        'monto': amount,
        'concepto': concept.trim(),
      },
      token: token,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }

    throw ApiException(
      statusCode: 500,
      message: 'No fue posible completar la transferencia',
    );
  }

  /// Asigna o agrega saldo directamente a la cuenta de un usuario por parte del Administrador (POST /cuentas/asignar-saldo)
  Future<Map<String, dynamic>> assignBalance({
    required String numeroCuenta,
    required double amount,
    String concept = 'Asignación de saldo por Administrador',
    String? token,
  }) async {
    try {
      final response = await _apiClient.post(
        '${ApiConstants.cuentasEndpoint}/asignar-saldo',
        body: {
          'numeroCuenta': numeroCuenta.trim(),
          'monto': amount,
          'concepto': concept.trim(),
        },
        token: token,
      );

      if (response is Map<String, dynamic>) {
        return response;
      }
    } catch (_) {
      // Fallback al endpoint de transferencia administrativa si el backend aún no ha desplegado /asignar-saldo
      try {
        return await transferFunds(
          fromAccount: '9999000001',
          toAccount: numeroCuenta,
          amount: amount,
          concept: concept,
          token: token,
        );
      } catch (_) {
        return await transferFunds(
          fromAccount: '9999000002',
          toAccount: numeroCuenta,
          amount: amount,
          concept: concept,
          token: token,
        );
      }
    }

    throw ApiException(
      statusCode: 500,
      message: 'No fue posible asignar el saldo a la cuenta',
    );
  }

  /// Recarga / fondeo de saldo realizado por el propio usuario (POST /cuentas/recargar)
  Future<Map<String, dynamic>> rechargeBalance({
    required String numeroCuenta,
    required double amount,
    required String metodo, // 'TARJETA' o 'SPEI'
    required String referencia,
    String? token,
  }) async {
    try {
      final response = await _apiClient.post(
        '${ApiConstants.cuentasEndpoint}/recargar',
        body: {
          'numeroCuenta': numeroCuenta.trim(),
          'monto': amount,
          'metodo': metodo.trim().toUpperCase(),
          'referencia': referencia.trim(),
        },
        token: token,
      );

      if (response is Map<String, dynamic>) {
        return response;
      }
    } catch (_) {
      // Fallback si el backend remoto aún no despliega /cuentas/recargar
      final concept = metodo.toUpperCase() == 'SPEI'
          ? 'Depósito SPEI recibido ($referencia)'
          : 'Recarga de saldo con tarjeta $referencia';
      return await assignBalance(
        numeroCuenta: numeroCuenta,
        amount: amount,
        concept: concept,
        token: token,
      );
    }

    throw ApiException(
      statusCode: 500,
      message: 'No fue posible acreditar la recarga de saldo',
    );
  }
}
