/// DTO de respuesta transaccional del backend (/api/v1/pagos)
class PaymentResponseModel {
  final bool state;
  final String code; // "00": Aprobada, "01": 2FA Requerido, "02": Pendiente Conciliación
  final int? codigo;
  final String message;
  final PaymentDetailData? data;

  PaymentResponseModel({
    required this.state,
    required this.code,
    this.codigo,
    required this.message,
    this.data,
  });

  bool get isOtpChallenge => code == '01' || (data?.estadoTransaccion == 'PENDIENTE_CODIGO_2FA');
  bool get isSuccess => code == '00' || (data?.estadoTransaccion == 'EXITOSA');
  bool get isPending => code == '02' || (data?.estadoTransaccion == 'PENDIENTE_CONCILIACION');

  factory PaymentResponseModel.fromJson(Map<String, dynamic> json) {
    return PaymentResponseModel(
      state: json['state'] == true,
      code: json['code']?.toString() ?? '99',
      codigo: json['codigo'] is int ? json['codigo'] : int.tryParse(json['codigo']?.toString() ?? '99'),
      message: json['message']?.toString() ?? json['mensaje']?.toString() ?? 'Respuesta de servidor',
      data: json['data'] != null ? PaymentDetailData.fromJson(json['data'] as Map<String, dynamic>) : null,
    );
  }
}

class PaymentDetailData {
  final String? transaccionId;
  final String? trace;
  final String? numeroCuenta;
  final int? idCliente;
  final String? nombreCliente;
  final String? correoCliente;
  final String? idProducto;
  final String? nombreProducto;
  final double? monto;
  final double? saldoAnterior;
  final double? saldoDisponibleActual;
  final String? telefono;
  final String? referencia;
  final String? horaLocal;
  final String? upc;
  final String? estadoTransaccion;
  final String? fechaTransaccion;
  final String? folio;
  final String? autorizacion;
  final String? numeroVerificacion;
  final String? numeroAutorizacion;
  final Map<String, dynamic>? ticket;

  PaymentDetailData({
    this.transaccionId,
    this.trace,
    this.numeroCuenta,
    this.idCliente,
    this.nombreCliente,
    this.correoCliente,
    this.idProducto,
    this.nombreProducto,
    this.monto,
    this.saldoAnterior,
    this.saldoDisponibleActual,
    this.telefono,
    this.referencia,
    this.horaLocal,
    this.upc,
    this.estadoTransaccion,
    this.fechaTransaccion,
    this.folio,
    this.autorizacion,
    this.numeroVerificacion,
    this.numeroAutorizacion,
    this.ticket,
  });

  factory PaymentDetailData.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic val) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString());
      return null;
    }

    // Extraer folio y autorización desde data o desde ticket.body
    final ticketMap = json['ticket'] is Map<String, dynamic> ? json['ticket'] as Map<String, dynamic> : null;
    final ticketBody = ticketMap?['body'] is Map<String, dynamic> ? ticketMap!['body'] as Map<String, dynamic> : null;

    final folioExtraido = json['folio']?.toString() ??
        json['numeroVerificacion']?.toString() ??
        ticketBody?['Folio']?.toString() ??
        ticketBody?['FolioProveedor']?.toString() ??
        ticketBody?['NumeroVerificacion']?.toString();

    final authExtraida = json['autorizacion']?.toString() ??
        json['numeroAutorizacion']?.toString() ??
        ticketBody?['Autorizacion']?.toString() ??
        ticketBody?['AutorizacionProveedor']?.toString() ??
        ticketBody?['NumeroAutorizacion']?.toString();

    return PaymentDetailData(
      transaccionId: json['transaccionId']?.toString(),
      trace: json['trace']?.toString(),
      numeroCuenta: json['numeroCuenta']?.toString(),
      idCliente: json['idCliente'] is int ? json['idCliente'] : int.tryParse(json['idCliente']?.toString() ?? ''),
      nombreCliente: json['nombreCliente']?.toString(),
      correoCliente: json['correoCliente']?.toString(),
      idProducto: json['idProducto']?.toString(),
      nombreProducto: json['nombreProducto']?.toString(),
      monto: parseDouble(json['monto']),
      saldoAnterior: parseDouble(json['saldoAnterior']),
      saldoDisponibleActual: parseDouble(json['saldoDisponibleActual']),
      telefono: json['telefono']?.toString(),
      referencia: json['referencia']?.toString(),
      horaLocal: json['horaLocal']?.toString(),
      upc: json['upc']?.toString(),
      estadoTransaccion: json['estadoTransaccion']?.toString(),
      fechaTransaccion: json['fechaTransaccion']?.toString(),
      folio: folioExtraido,
      autorizacion: authExtraida,
      numeroVerificacion: folioExtraido,
      numeroAutorizacion: authExtraida,
      ticket: ticketMap,
    );
  }
}
