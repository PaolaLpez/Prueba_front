import '../../core/constants/api_constants.dart';
import '../models/payment_request_model.dart';
import '../models/payment_response_model.dart';
import 'api_client.dart';

/// Servicio de procesamiento transaccional de pagos (GestoPago sendTx.do y 2FA Brevo)
class PaymentService {
  final ApiClient _apiClient;

  PaymentService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  /// Procesa o confirma una transacción de pago (POST /api/v1/pagos)
  /// - Si dobleAutenticacion es null: Fase 1 (Valida cuenta, catálogo y dispara OTP 2FA por correo)
  /// - Si dobleAutenticacion es 'XXXXXX': Fase 2 (Valida OTP, reserva saldo con bloqueo pesimista y ejecuta sendTx.do)
  Future<PaymentResponseModel> processPayment(PaymentRequestModel request, {String? token}) async {
    final response = await _apiClient.post(
      ApiConstants.pagosEndpoint,
      body: request.toJson(),
      token: token,
    );

    if (response is Map<String, dynamic>) {
      return PaymentResponseModel.fromJson(response);
    }

    throw ApiException(
      statusCode: 500,
      message: 'Respuesta inválida recibida de la pasarela de pagos',
    );
  }

  /// Consulta el historial de compras y pagos del cliente desde el backend mediante su correo electrónico
  Future<List<PaymentDetailData>> getPaymentHistory({
    String? correo,
    int? clienteId,
    String? numeroCuenta,
    String? token,
  }) async {
    try {
      String endpoint = '${ApiConstants.pagosEndpoint}/historial';
      if (correo != null && correo.trim().isNotEmpty) {
        endpoint += '/${Uri.encodeComponent(correo.trim())}';
      } else if (clienteId != null && clienteId > 0) {
        endpoint += '/$clienteId';
      }

      final response = await _apiClient.get(endpoint, token: token);

      if (response is List) {
        return response
            .map((e) => PaymentDetailData.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
