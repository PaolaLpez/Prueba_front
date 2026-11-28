/// DTO de solicitud de pago para enviar al backend (/api/v1/pagos)
class PaymentRequestModel {
  final String correo;
  final String? nombreProducto;
  final String? idProducto;
  final int? idServicio;
  final double monto;
  final String telefono;
  final String referencia;
  final String? dobleAutenticacion; // Null para solicitar 2FA (Fase 1); 6 dígitos para confirmar (Fase 2)
  final String? numeroCuenta;
  final int? idCliente;

  PaymentRequestModel({
    required this.correo,
    this.nombreProducto,
    this.idProducto,
    this.idServicio,
    required this.monto,
    required this.telefono,
    required this.referencia,
    this.dobleAutenticacion,
    this.numeroCuenta,
    this.idCliente,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'correo': correo,
      'monto': monto,
      'telefono': telefono,
      'referencia': referencia,
      'unidad': '1',
    };
    if (nombreProducto != null && nombreProducto!.isNotEmpty) {
      map['nombreProducto'] = nombreProducto;
    }
    if (idProducto != null && idProducto!.isNotEmpty) {
      map['idProducto'] = idProducto;
    }
    if (idServicio != null) {
      map['idServicio'] = idServicio;
    }
    if (dobleAutenticacion != null && dobleAutenticacion!.isNotEmpty) {
      map['dobleAutenticacion'] = dobleAutenticacion;
    }
    if (numeroCuenta != null && numeroCuenta!.isNotEmpty) {
      map['numeroCuenta'] = numeroCuenta;
    }
    if (idCliente != null) {
      map['idCliente'] = idCliente;
    }
    return map;
  }
}
