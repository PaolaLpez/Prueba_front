/// Modelo de perfil integral del cliente conforme a ClienteResponse del backend
class ClientProfileModel {
  final int id;
  final String nombre;
  final String? segundoNombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String? fechaNacimiento;
  final String curp;
  final String rfc;
  final String sexo;
  final String nacionalidad;
  final String estadoCivil;
  final String correo;
  final String telefonoMovil;
  final String? telefonoAlternativo;
  final String? ocupacion;
  final String? empresa;
  final double? ingresoMensual;
  final bool activo;
  final String? fechaCreacion;
  final String? numeroCuenta;
  final double? saldoDisponible;

  ClientProfileModel({
    required this.id,
    required this.nombre,
    this.segundoNombre,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    this.fechaNacimiento,
    required this.curp,
    required this.rfc,
    required this.sexo,
    required this.nacionalidad,
    required this.estadoCivil,
    required this.correo,
    required this.telefonoMovil,
    this.telefonoAlternativo,
    this.ocupacion,
    this.empresa,
    this.ingresoMensual,
    this.activo = true,
    this.fechaCreacion,
    this.numeroCuenta,
    this.saldoDisponible,
  });

  String get nombreCompleto {
    final parts = [nombre, if (segundoNombre != null && segundoNombre!.isNotEmpty) segundoNombre, apellidoPaterno, apellidoMaterno];
    return parts.where((e) => e != null && e.toString().trim().isNotEmpty).join(' ');
  }

  factory ClientProfileModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic val) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString());
      return null;
    }

    String? cuenta;
    double? saldo;
    if (json['cuentas'] is List && (json['cuentas'] as List).isNotEmpty) {
      final c = (json['cuentas'] as List).first as Map<String, dynamic>;
      cuenta = c['numeroCuenta']?.toString();
      saldo = parseDouble(c['saldoDisponible']);
    }

    return ClientProfileModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      segundoNombre: json['segundoNombre']?.toString(),
      apellidoPaterno: json['apellidoPaterno']?.toString() ?? '',
      apellidoMaterno: json['apellidoMaterno']?.toString() ?? '',
      fechaNacimiento: json['fechaNacimiento']?.toString(),
      curp: json['curp']?.toString() ?? '',
      rfc: json['rfc']?.toString() ?? '',
      sexo: json['sexo']?.toString() ?? 'MASCULINO',
      nacionalidad: json['nacionalidad']?.toString() ?? 'MEXICANA',
      estadoCivil: json['estadoCivil']?.toString() ?? 'SOLTERO',
      correo: json['correo']?.toString() ?? '',
      telefonoMovil: json['telefonoMovil']?.toString() ?? '',
      telefonoAlternativo: json['telefonoAlternativo']?.toString(),
      ocupacion: json['ocupacion']?.toString(),
      empresa: json['empresa']?.toString(),
      ingresoMensual: parseDouble(json['ingresoMensual']),
      activo: json['activo'] == true,
      fechaCreacion: json['fechaCreacion']?.toString(),
      numeroCuenta: cuenta,
      saldoDisponible: saldo,
    );
  }

  ClientProfileModel copyWith({
    int? id,
    String? nombre,
    String? segundoNombre,
    String? apellidoPaterno,
    String? apellidoMaterno,
    String? fechaNacimiento,
    String? curp,
    String? rfc,
    String? sexo,
    String? nacionalidad,
    String? estadoCivil,
    String? correo,
    String? telefonoMovil,
    String? telefonoAlternativo,
    String? ocupacion,
    String? empresa,
    double? ingresoMensual,
    bool? activo,
    String? fechaCreacion,
    String? numeroCuenta,
    double? saldoDisponible,
  }) {
    return ClientProfileModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      segundoNombre: segundoNombre ?? this.segundoNombre,
      apellidoPaterno: apellidoPaterno ?? this.apellidoPaterno,
      apellidoMaterno: apellidoMaterno ?? this.apellidoMaterno,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      curp: curp ?? this.curp,
      rfc: rfc ?? this.rfc,
      sexo: sexo ?? this.sexo,
      nacionalidad: nacionalidad ?? this.nacionalidad,
      estadoCivil: estadoCivil ?? this.estadoCivil,
      correo: correo ?? this.correo,
      telefonoMovil: telefonoMovil ?? this.telefonoMovil,
      telefonoAlternativo: telefonoAlternativo ?? this.telefonoAlternativo,
      ocupacion: ocupacion ?? this.ocupacion,
      empresa: empresa ?? this.empresa,
      ingresoMensual: ingresoMensual ?? this.ingresoMensual,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      numeroCuenta: numeroCuenta ?? this.numeroCuenta,
      saldoDisponible: saldoDisponible ?? this.saldoDisponible,
    );
  }

  Map<String, dynamic> toUpdateRequest({String? password}) {
    final map = <String, dynamic>{
      'id': id,
      'curp': curp,
      'rfc': rfc,
      'nombre': nombre,
      if (segundoNombre != null && segundoNombre!.isNotEmpty) 'segundoNombre': segundoNombre,
      'apellidoPaterno': apellidoPaterno,
      'apellidoMaterno': apellidoMaterno,
      if (fechaNacimiento != null) 'fechaNacimiento': fechaNacimiento,
      'sexo': sexo,
      'nacionalidad': nacionalidad,
      'estadoCivil': estadoCivil,
      'correo': correo,
      'telefonoMovil': telefonoMovil,
      if (telefonoAlternativo != null && telefonoAlternativo!.isNotEmpty) 'telefonoAlternativo': telefonoAlternativo,
      if (ocupacion != null && ocupacion!.isNotEmpty) 'ocupacion': ocupacion,
      if (empresa != null && empresa!.isNotEmpty) 'empresa': empresa,
      if (ingresoMensual != null && ingresoMensual! > 0) 'ingresoMensual': ingresoMensual,
    };
    if (password != null && password.isNotEmpty) {
      map['password'] = password;
    }
    return map;
  }
}
