import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';

/// Excepción personalizada para respuestas de error de la API
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic details;

  ApiException({
    required this.statusCode,
    required this.message,
    this.details,
  });

  @override
  String toString() => message;
}

/// Cliente HTTP centralizado para consumo de APIs REST
class ApiClient {
  final http.Client _client = http.Client();

  /// Petición GET
  Future<dynamic> get(String endpoint, {String? token, Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint').replace(queryParameters: queryParams);
    try {
      final response = await _client.get(
        uri,
        headers: ApiConstants.defaultHeaders(token: token),
      ).timeout(const Duration(milliseconds: ApiConstants.receiveTimeoutMs));

      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        statusCode: 0,
        message: 'No fue posible conectar con el servidor. Verifica que el backend esté ejecutándose en ${ApiConstants.baseUrl}',
      );
    } on http.ClientException catch (e) {
      throw ApiException(statusCode: 0, message: 'Error de conexión: ${e.message}');
    }
  }

  /// Petición POST
  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body, String? token}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    try {
      final response = await _client.post(
        uri,
        headers: ApiConstants.defaultHeaders(token: token),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(const Duration(milliseconds: ApiConstants.receiveTimeoutMs));

      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        statusCode: 0,
        message: 'No fue posible conectar con el servidor. Verifica que el backend esté activo en ${ApiConstants.baseUrl}',
      );
    } on http.ClientException catch (e) {
      throw ApiException(statusCode: 0, message: 'Error de red en la transacción: ${e.message}');
    }
  }

  /// Petición PUT
  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body, String? token}) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final response = await _client.put(
      uri,
      headers: ApiConstants.defaultHeaders(token: token),
      body: body != null ? jsonEncode(body) : null,
    ).timeout(const Duration(milliseconds: ApiConstants.receiveTimeoutMs));

    return _processResponse(response);
  }

  /// Procesa y deserializa la respuesta HTTP validando códigos de estado
  dynamic _processResponse(http.Response response) {
    dynamic jsonBody;
    try {
      if (response.body.isNotEmpty) {
        jsonBody = jsonDecode(utf8.decode(response.bodyBytes));
      }
    } catch (_) {
      jsonBody = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    // Extracción de mensaje amigable de error del backend
    String errorMsg = 'Error en el servicio (${response.statusCode})';
    if (jsonBody is Map<String, dynamic>) {
      if (jsonBody['errores'] is List && (jsonBody['errores'] as List).isNotEmpty) {
        errorMsg = (jsonBody['errores'] as List).map((e) => e.toString()).join(', ');
      } else if (jsonBody['errors'] is List && (jsonBody['errors'] as List).isNotEmpty) {
        errorMsg = (jsonBody['errors'] as List).map((e) {
          if (e is Map && e['defaultMessage'] != null) return e['defaultMessage'].toString();
          return e.toString();
        }).join(', ');
      } else {
        errorMsg = jsonBody['mensaje']?.toString() ??
            jsonBody['message']?.toString() ??
            jsonBody['error']?.toString() ??
            jsonBody['detalle']?.toString() ??
            errorMsg;
      }
    }

    switch (response.statusCode) {
      case 400:
        throw ApiException(statusCode: 400, message: errorMsg, details: jsonBody);
      case 401:
        throw ApiException(statusCode: 401, message: 'Credenciales inválidas o sesión expirada', details: jsonBody);
      case 403:
        throw ApiException(statusCode: 403, message: 'Acceso no autorizado', details: jsonBody);
      case 404:
        throw ApiException(statusCode: 404, message: errorMsg.isNotEmpty ? errorMsg : 'Recurso no encontrado', details: jsonBody);
      case 409:
        throw ApiException(statusCode: 409, message: errorMsg.isNotEmpty ? errorMsg : 'Transacción duplicada o en conflicto', details: jsonBody);
      case 422:
        throw ApiException(statusCode: 422, message: errorMsg, details: jsonBody);
      case 504:
        throw ApiException(statusCode: 504, message: 'Tiempo de espera agotado con la pasarela GestoPago (504)', details: jsonBody);
      default:
        throw ApiException(statusCode: response.statusCode, message: errorMsg, details: jsonBody);
    }
  }
}
