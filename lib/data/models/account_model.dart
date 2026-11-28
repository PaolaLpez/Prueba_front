/// Modelo de cuenta bancaria y saldo del usuario
class AccountModel {
  final int? id;
  final String numeroCuenta;
  final String estatus;
  final double saldoDisponible;
  final double saldoRetenido;
  final int? clienteId;
  final String? clienteNombre;

  AccountModel({
    this.id,
    required this.numeroCuenta,
    required this.estatus,
    required this.saldoDisponible,
    this.saldoRetenido = 0.0,
    this.clienteId,
    this.clienteNombre,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json, {double? saldoFallback}) {
    double parseDouble(dynamic val) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString()) ?? 0.0;
      return 0.0;
    }

    final clienteObj = json['cliente'];
    int? cId;
    String? cNom;
    if (clienteObj is Map) {
      cId = clienteObj['id'] is int ? clienteObj['id'] : int.tryParse(clienteObj['id']?.toString() ?? '');
      cNom = '${clienteObj['nombre'] ?? ''} ${clienteObj['apellidoPaterno'] ?? ''}'.trim();
    }

    final jsonSaldo = parseDouble(json['saldoDisponible'] ?? json['saldo']);
    final finalSaldo = jsonSaldo > 0 ? jsonSaldo : (saldoFallback ?? 0.0);

    return AccountModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      numeroCuenta: json['numeroCuenta']?.toString() ?? '5730094736',
      estatus: json['estatus']?.toString() ?? 'ACTIVA',
      saldoDisponible: finalSaldo,
      saldoRetenido: parseDouble(json['saldoRetenido']),
      clienteId: cId,
      clienteNombre: cNom,
    );
  }

  AccountModel copyWith({
    int? id,
    String? numeroCuenta,
    String? estatus,
    double? saldoDisponible,
    double? saldoRetenido,
    int? clienteId,
    String? clienteNombre,
  }) {
    return AccountModel(
      id: id ?? this.id,
      numeroCuenta: numeroCuenta ?? this.numeroCuenta,
      estatus: estatus ?? this.estatus,
      saldoDisponible: saldoDisponible ?? this.saldoDisponible,
      saldoRetenido: saldoRetenido ?? this.saldoRetenido,
      clienteId: clienteId ?? this.clienteId,
      clienteNombre: clienteNombre ?? this.clienteNombre,
    );
  }
}
