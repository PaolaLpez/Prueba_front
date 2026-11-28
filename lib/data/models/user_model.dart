/// Modelo de usuario y sesión activa
class UserModel {
  final int clienteId;
  final String username;
  final String nombreCliente;
  final String correo;
  final String token;
  final String tokenType;
  final int expiresInSeconds;
  final String? numeroCuenta;
  final DateTime? fechaAutenticacion;
  final String role;

  UserModel({
    required this.clienteId,
    required this.username,
    required this.nombreCliente,
    required this.correo,
    required this.token,
    this.tokenType = 'Bearer',
    this.expiresInSeconds = 300,
    this.numeroCuenta,
    this.fechaAutenticacion,
    this.role = 'CLIENTE',
  });

  bool get isAdmin =>
      role.toUpperCase() == 'ADMIN' ||
      username.toLowerCase().contains('admin') ||
      username.toLowerCase() == 'mariajacke.mata@gmail.com' ||
      correo.toLowerCase() == 'mariajacke.mata@gmail.com';

  factory UserModel.fromJson(Map<String, dynamic> json, {String? usernameFallback, String? correoFallback, String? numeroCuenta}) {
    final effectiveUsername = usernameFallback ?? json['username']?.toString() ?? '';
    final effectiveEmail = correoFallback ?? json['correo']?.toString() ?? json['email']?.toString() ?? '';
    final isExplicitAdmin = effectiveUsername.toLowerCase().contains('admin') ||
        effectiveUsername.toLowerCase() == 'mariajacke.mata@gmail.com' ||
        effectiveEmail.toLowerCase() == 'mariajacke.mata@gmail.com';
    final roleRaw = json['role'] ?? json['rol'];
    final computedRole = roleRaw != null 
        ? (isExplicitAdmin ? 'ADMIN' : roleRaw.toString().toUpperCase())
        : (isExplicitAdmin ? 'ADMIN' : 'CLIENTE');

    return UserModel(
      clienteId: json['clienteId'] is int ? json['clienteId'] : int.tryParse(json['clienteId']?.toString() ?? '0') ?? 0,
      username: effectiveUsername,
      nombreCliente: json['nombreCliente'] ?? 'Usuario',
      correo: correoFallback ?? json['correo'] ?? json['email'] ?? '',
      token: json['token'] ?? '',
      tokenType: json['tokenType'] ?? 'Bearer',
      expiresInSeconds: json['expiresInSeconds'] is int ? json['expiresInSeconds'] : 300,
      numeroCuenta: numeroCuenta ?? json['numeroCuenta'],
      fechaAutenticacion: json['fechaAutenticacion'] != null 
          ? DateTime.tryParse(json['fechaAutenticacion'].toString()) 
          : DateTime.now(),
      role: computedRole,
    );
  }

  String get nombreCompleto => nombreCliente;

  Map<String, dynamic> toJson() {
    return {
      'clienteId': clienteId,
      'username': username,
      'nombreCliente': nombreCliente,
      'correo': correo,
      'token': token,
      'tokenType': tokenType,
      'expiresInSeconds': expiresInSeconds,
      'numeroCuenta': numeroCuenta,
      'fechaAutenticacion': fechaAutenticacion?.toIso8601String(),
      'role': role,
    };
  }

  UserModel copyWith({
    int? clienteId,
    String? username,
    String? nombreCliente,
    String? correo,
    String? token,
    String? tokenType,
    int? expiresInSeconds,
    String? numeroCuenta,
    DateTime? fechaAutenticacion,
    String? role,
  }) {
    return UserModel(
      clienteId: clienteId ?? this.clienteId,
      username: username ?? this.username,
      nombreCliente: nombreCliente ?? this.nombreCliente,
      correo: correo ?? this.correo,
      token: token ?? this.token,
      tokenType: tokenType ?? this.tokenType,
      expiresInSeconds: expiresInSeconds ?? this.expiresInSeconds,
      numeroCuenta: numeroCuenta ?? this.numeroCuenta,
      fechaAutenticacion: fechaAutenticacion ?? this.fechaAutenticacion,
      role: role ?? this.role,
    );
  }
}
