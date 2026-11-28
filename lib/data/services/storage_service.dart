import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/transaction_record_model.dart';

/// Servicio de almacenamiento local seguro para persistencia de sesiones e historial
class StorageService {
  static const String _keyUser = 'gestopago_active_user';
  static const String _keyHistory = 'gestopago_tx_history_';
  static const String _keyServerUrl = 'gestopago_custom_server_url';
  static const String _keyAccountBalance = 'gestopago_account_balance_';

  /// Guarda el saldo disponible de una cuenta bancaria tras compras o transferencias
  Future<void> saveAccountBalance(String numeroCuenta, double balance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('$_keyAccountBalance$numeroCuenta', balance);
  }

  /// Recupera el saldo disponible guardado de una cuenta bancaria si existe
  Future<double?> getSavedAccountBalance(String numeroCuenta) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('$_keyAccountBalance$numeroCuenta');
  }

  /// Guarda la URL personalizada del servidor
  Future<void> saveServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyServerUrl, url.trim());
  }

  /// Recupera la URL personalizada del servidor si fue guardada
  Future<String?> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyServerUrl);
  }

  /// Guarda la sesión del usuario autenticado
  Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, jsonEncode(user.toJson()));
  }

  /// Recupera la sesión del usuario si está activa
  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyUser);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  /// Elimina la sesión activa al cerrar sesión
  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
  }

  /// Guarda una transacción exitosa o registrada en el historial exclusivo de su usuario/cuenta
  Future<void> saveTransaction(TransactionRecordModel record) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Guardar en el almacén global unificado de transacciones
    await _insertTransactionInKey(prefs, 'gestopago_all_transactions', record);

    // 2. Guardar por número de cuenta bancaria si está presente (aislamiento por cuenta)
    if (record.numeroCuenta.isNotEmpty) {
      await _insertTransactionInKey(prefs, '$_keyHistory${record.numeroCuenta}', record);
    }

    // 3. Guardar por clienteId correspondiente
    if (record.clienteId > 0) {
      await _insertTransactionInKey(prefs, '$_keyHistory${record.clienteId}', record);
    }

    // 4. Si la cuenta pertenece a Paola Lopez (cuenta 5730094736 o IDs 1 / 3), sincronizar sus alias
    if (record.numeroCuenta == '5730094736' || record.clienteId == 1 || record.clienteId == 3) {
      await _insertTransactionInKey(prefs, '${_keyHistory}5730094736', record);
      await _insertTransactionInKey(prefs, '${_keyHistory}1', record);
      await _insertTransactionInKey(prefs, '${_keyHistory}3', record);
      await _insertTransactionInKey(prefs, '${_keyHistory}lopezpao869@gmail.com', record);
    }

    // 5. Si la cuenta pertenece al Administrador (cuenta maestra 9999...), asegurar su registro en los alias del admin
    if (record.numeroCuenta.startsWith('9999') || record.clienteId == 99) {
      await _insertTransactionInKey(prefs, '${_keyHistory}99', record);
      await _insertTransactionInKey(prefs, '${_keyHistory}9999000001', record);
      await _insertTransactionInKey(prefs, '${_keyHistory}mariajacke.mata@gmail.com', record);
    }
  }

  /// Obtiene el historial de transacciones por correo electrónico del usuario
  Future<List<TransactionRecordModel>> getTransactionsByEmail(String correo) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyHistory${correo.toLowerCase().trim()}';
    final jsonStr = prefs.getString(key);
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      final rawList = list
          .map((e) => TransactionRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final cleanList = rawList.where((t) => !isSyntheticOrInvalid(t)).toList();
      if (cleanList.length != rawList.length) {
        await prefs.setString(key, jsonEncode(cleanList.map((e) => e.toJson()).toList()));
      }
      return cleanList;
    } catch (_) {
      return [];
    }
  }

  static bool isSyntheticOrInvalid(TransactionRecordModel t) {
    if (t.id.contains('-AUTO-') || t.transaccionId.contains('-AUTO-')) return true;
    if ((t.importe - 87.5).abs() < 0.01) return true;
    final authCode = t.autorizacion ?? '';
    if (authCode.startsWith('AUT-329181') ||
        authCode.startsWith('AUT-329182') ||
        authCode.startsWith('AUT-329183')) {
      return true;
    }
    return false;
  }

  Future<void> _insertTransactionInKey(SharedPreferences prefs, String key, TransactionRecordModel record) async {
    if (isSyntheticOrInvalid(record)) return;

    final jsonStr = prefs.getString(key);
    List<TransactionRecordModel> list = [];
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final decoded = jsonDecode(jsonStr) as List<dynamic>;
        list = decoded.map((e) => TransactionRecordModel.fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    list.removeWhere((item) =>
        isSyntheticOrInvalid(item) ||
        (item.transaccionId.isNotEmpty && item.transaccionId == record.transaccionId) ||
        (item.id.isNotEmpty && item.id == record.id));
    list.insert(0, record);
    await prefs.setString(key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  /// Obtiene todas las transacciones guardadas en el dispositivo
  Future<List<TransactionRecordModel>> getAllTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'gestopago_all_transactions';
    final jsonStr = prefs.getString(key);
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      final rawList = list
          .map((e) => TransactionRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final cleanList = rawList.where((t) => !isSyntheticOrInvalid(t)).toList();
      if (cleanList.length != rawList.length) {
        await prefs.setString(key, jsonEncode(cleanList.map((e) => e.toJson()).toList()));
      }
      return cleanList;
    } catch (_) {
      return [];
    }
  }

  /// Obtiene el historial de transacciones pertenecientes exclusivamente al usuario autenticado
  Future<List<TransactionRecordModel>> getTransactions(int clienteId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyHistory$clienteId';
    final jsonStr = prefs.getString(key);
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      final rawList = list
          .map((e) => TransactionRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final cleanList = rawList.where((t) => !isSyntheticOrInvalid(t)).toList();
      if (cleanList.length != rawList.length) {
        await prefs.setString(key, jsonEncode(cleanList.map((e) => e.toJson()).toList()));
      }
      return cleanList;
    } catch (_) {
      return [];
    }
  }

  /// Obtiene el historial de transacciones por número de cuenta bancaria
  Future<List<TransactionRecordModel>> getTransactionsByAccount(String numeroCuenta) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyHistory$numeroCuenta';
    final jsonStr = prefs.getString(key);
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      final rawList = list
          .map((e) => TransactionRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final cleanList = rawList.where((t) => !isSyntheticOrInvalid(t)).toList();
      if (cleanList.length != rawList.length) {
        await prefs.setString(key, jsonEncode(cleanList.map((e) => e.toJson()).toList()));
      }
      return cleanList;
    } catch (_) {
      return [];
    }
  }

  /// Guarda el sueldo o ingreso mensual registrado de un usuario
  Future<void> saveUserSalary(String emailOrId, double salary) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('gestopago_user_salary_${emailOrId.toLowerCase().trim()}', salary);
  }

  /// Recupera el sueldo o ingreso mensual registrado de un usuario
  Future<double?> getUserSalary(String emailOrId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('gestopago_user_salary_${emailOrId.toLowerCase().trim()}');
  }
}
