import '../../core/utils/provider_logos.dart';

/// Registro de historial de transacciones para consulta del usuario
class TransactionRecordModel {
  final String id;
  final String transaccionId;
  final String? trace;
  final String nombreServicio;
  final String logoUrl;
  final DateTime fechaOperacion;
  final String referencia;
  final double importe;
  final String numeroCuenta;
  final String estado; // EXITOSA, PENDIENTE_CONCILIACION, RECHAZADA
  final String? telefono;
  final String? folio;
  final String? autorizacion;
  final Map<String, dynamic>? ticket;
  final int clienteId;
  final String? leyenda;

  TransactionRecordModel({
    required this.id,
    required this.transaccionId,
    this.trace,
    required this.nombreServicio,
    required this.logoUrl,
    required this.fechaOperacion,
    required this.referencia,
    required this.importe,
    required this.numeroCuenta,
    required this.estado,
    this.telefono,
    this.folio,
    this.autorizacion,
    this.ticket,
    required this.clienteId,
    this.leyenda,
  });

  /// Leyenda oficial de reclamaciones adaptada a éxito o rechazo
  String get leyendaReclamaciones {
    if (leyenda != null && leyenda!.trim().isNotEmpty) {
      return leyenda!.trim();
    }
    final isRechazada = estado == 'RECHAZADA' || estado == 'RECHAZADO';
    if (isRechazada) {
      return 'Para aclaraciones o reclamos sobre esta transacción no autorizada o rechazada de $nombreServicio, comuníquese directamente al soporte oficial de GestoPago al 800-GESTOPAGO con su folio de operación. Su saldo permanece protegido y sin cargos.';
    }
    return 'Para cualquier duda, aclaración o reclamo sobre su servicio $nombreServicio, comuníquese directamente al centro de atención a clientes del proveedor o al soporte oficial de GestoPago al 800-GESTOPAGO.';
  }

  factory TransactionRecordModel.fromJson(Map<String, dynamic> json) {
    final ticketMap = json['ticket'] is Map<String, dynamic> ? json['ticket'] as Map<String, dynamic> : null;
    final ticketBody = ticketMap?['body'] is Map<String, dynamic> ? ticketMap!['body'] as Map<String, dynamic> : null;

    final rawFolio = json['folio']?.toString() ??
        json['numeroVerificacion']?.toString() ??
        ticketBody?['Folio']?.toString() ??
        ticketBody?['FolioProveedor']?.toString() ??
        ticketBody?['NumeroVerificacion']?.toString();

    final String folioExtraido;
    if (rawFolio != null && rawFolio.trim().isNotEmpty && !rawFolio.contains('NO EMITIDO')) {
      folioExtraido = rawFolio.trim();
    } else {
      final txId = (json['transaccionId'] ?? json['id'] ?? '').toString();
      final digits = txId.replaceAll(RegExp(r'\D'), '');
      folioExtraido = digits.isNotEmpty ? 'GP-$digits' : 'GP-${DateTime.now().millisecondsSinceEpoch.toString().substring(3)}';
    }

    final authExtraida = json['autorizacion']?.toString() ??
        json['numeroAutorizacion']?.toString() ??
        ticketBody?['Autorizacion']?.toString() ??
        ticketBody?['AutorizacionProveedor']?.toString() ??
        ticketBody?['NumeroAutorizacion']?.toString();

    return TransactionRecordModel(
      id: json['id'] ?? json['transaccionId'] ?? '',
      transaccionId: json['transaccionId'] ?? json['id'] ?? '',
      trace: json['trace'],
      nombreServicio: json['nombreServicio'] ?? 'Servicio',
      logoUrl: json['logoUrl'] ?? ProviderLogos.getLogoUrl(json['nombreServicio']),
      fechaOperacion: json['fechaOperacion'] != null 
          ? DateTime.tryParse(json['fechaOperacion'].toString()) ?? DateTime.now()
          : DateTime.now(),
      referencia: json['referencia'] ?? '',
      importe: (json['importe'] is num) ? (json['importe'] as num).toDouble() : double.tryParse(json['importe']?.toString() ?? '0') ?? 0.0,
      numeroCuenta: json['numeroCuenta'] ?? '',
      estado: json['estado'] ?? 'EXITOSA',
      telefono: json['telefono'],
      folio: folioExtraido,
      autorizacion: authExtraida,
      ticket: ticketMap,
      clienteId: json['clienteId'] is int ? json['clienteId'] : int.tryParse(json['clienteId']?.toString() ?? '0') ?? 0,
      leyenda: json['leyenda']?.toString() ??
          ticketMap?['leyenda']?.toString() ??
          ticketBody?['leyenda']?.toString() ??
          ticketBody?['Leyenda']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaccionId': transaccionId,
      'trace': trace,
      'nombreServicio': nombreServicio,
      'logoUrl': logoUrl,
      'fechaOperacion': fechaOperacion.toIso8601String(),
      'referencia': referencia,
      'importe': importe,
      'numeroCuenta': numeroCuenta,
      'estado': estado,
      'telefono': telefono,
      'folio': folio,
      'autorizacion': autorizacion,
      'ticket': ticket,
      'clienteId': clienteId,
      'leyenda': leyenda,
    };
  }
}
