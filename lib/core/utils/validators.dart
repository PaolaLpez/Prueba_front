import 'mexico_catalog_helper.dart';

/// Validadores de negocio para formularios de login, referencias y pagos
class Validators {
  /// Valida campo no vacío
  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    return null;
  }

  /// Valida formato de correo electrónico
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo electrónico es obligatorio';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Formato de correo inválido (ej. usuario@dominio.com)';
    }
    return null;
  }

  /// Valida formato de número de teléfono mexicano a 10 dígitos (no permite puros ceros, puros unos sí)
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El número de teléfono es obligatorio';
    }
    final clean = value.replaceAll(RegExp(r'\D'), '');
    if (RegExp(r'^0+$').hasMatch(clean)) {
      return 'El teléfono no puede ser puros ceros (0000000000). Ingresa un número válido';
    }
    if (clean.length < 10) {
      return 'El teléfono móvil está incompleto (${clean.length} de 10 dígitos; faltan ${10 - clean.length})';
    }
    if (clean.length > 10) {
      return 'El teléfono móvil excede 10 dígitos (tienes ${clean.length})';
    }
    return null;
  }

  /// Valida referencias de servicios según el tipo de producto
  static String? reference(String? value, {String? tipoReferencia, String? productName}) {
    if (value == null || value.trim().isEmpty) {
      return 'La referencia del servicio es obligatoria';
    }
    final clean = value.trim();

    // Telcel / Telefonía suelen ser números de 10 dígitos
    final isTelefonia = tipoReferencia == 'TELEFONIA' ||
        productName?.toLowerCase().contains('telcel') == true ||
        productName?.toLowerCase().contains('movistar') == true ||
        productName?.toLowerCase().contains('at&t') == true ||
        productName?.toLowerCase().contains('recarga') == true;

    if (isTelefonia) {
      final digits = clean.replaceAll(RegExp(r'\D'), '');
      if (digits.length != 10) {
        return 'Para recargas telefónicas, el número debe ser de exactamente 10 dígitos';
      }
      if (RegExp(r'^0+$').hasMatch(digits)) {
        return 'El número a recargar no puede ser puros ceros';
      }
      return null;
    }

    // CFE suele ser servicio de 12 a 30 dígitos
    if (productName?.toLowerCase().contains('cfe') == true) {
      final digits = clean.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 12 || digits.length > 30) {
        return 'El número de servicio CFE debe tener entre 12 y 30 dígitos';
      }
      return null;
    }

    // Validación general: longitud mínima de 6 caracteres alfanuméricos
    if (clean.length < 5) {
      return 'La referencia debe contener al menos 5 caracteres';
    }
    return null;
  }

  /// Valida monto monetario
  static String? amount(String? value, {double? maxBalance}) {
    if (value == null || value.trim().isEmpty) {
      return 'El monto es obligatorio';
    }
    final clean = value.replaceAll('\$', '').replaceAll(',', '').trim();
    final parsed = double.tryParse(clean);
    if (parsed == null || parsed <= 0) {
      return 'Ingresa un monto numérico mayor a \$0.00';
    }
    if (maxBalance != null && parsed > maxBalance) {
      return 'Saldo insuficiente. Tu saldo disponible es \$ ${maxBalance.toStringAsFixed(2)}';
    }
    return null;
  }

  /// Valida código OTP 2FA de 6 dígitos numéricos
  static String? otpCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El código 2FA es obligatorio';
    }
    final clean = value.trim();
    if (clean.length != 6 || int.tryParse(clean) == null) {
      return 'El código debe ser de exactamente 6 dígitos numéricos';
    }
    return null;
  }

  /// Valida CURP de 18 caracteres oficial
  static String? curp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La CURP es obligatoria';
    }
    final clean = value.trim().toUpperCase();
    if (clean.length < 18) {
      return 'CURP incompleta (${clean.length} de 18 car.; faltan ${18 - clean.length})';
    }
    if (clean.length > 18) {
      return 'La CURP excede 18 caracteres (tienes ${clean.length})';
    }
    if (!MexicoCatalogHelper.isValidCurp(clean)) {
      return 'Formato de CURP inválido (verifica estructura oficial AAMMDD, género y entidad)';
    }
    return null;
  }

  /// Valida RFC de 12 o 13 caracteres
  static String? rfc(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El RFC es obligatorio';
    }
    final clean = value.trim().toUpperCase();
    if (clean.length < 12) {
      return 'RFC incompleto (${clean.length} car.; faltan ${12 - clean.length} para el mínimo de 12)';
    }
    if (clean.length > 13) {
      return 'El RFC excede los 13 caracteres reglamentarios (tienes ${clean.length})';
    }
    return null;
  }

  /// Valida Código Postal mexicano de 5 dígitos
  static String? postalCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El código postal es obligatorio';
    }
    final clean = value.trim();
    if (clean.length < 5) {
      return 'Código postal incompleto (${clean.length} de 5 dígitos; faltan ${5 - clean.length})';
    }
    if (clean.length > 5 || int.tryParse(clean) == null) {
      return 'El código postal debe tener exactamente 5 dígitos numéricos (tienes ${clean.length})';
    }
    return null;
  }

  /// Valida nombre o apellido con longitud mínima (3) y máxima (62)
  static String? nameWithLimits(String? value, String fieldName, {int min = 3, int max = 62}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    final clean = value.trim();
    if (clean.length < min) {
      return '$fieldName debe tener al menos $min letras (tienes ${clean.length})';
    }
    if (clean.length > max) {
      return '$fieldName excede el máximo de $max caracteres (tienes ${clean.length})';
    }
    return null;
  }

  /// Valida número exterior (obligatorio, máximo 10 caracteres)
  static String? numeroExterior(String? value, {int max = 10}) {
    if (value == null || value.trim().isEmpty) {
      return 'El número exterior es obligatorio';
    }
    final clean = value.trim();
    if (clean.length > max) {
      return 'El número exterior no debe exceder $max caracteres (tienes ${clean.length})';
    }
    return null;
  }

  /// Valida número interior (opcional, máximo 10 caracteres si se ingresa)
  static String? numeroInterior(String? value, {int max = 10}) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final clean = value.trim();
    if (clean.length > max) {
      return 'El número interior no debe exceder $max caracteres (tienes ${clean.length})';
    }
    return null;
  }

  /// Valida que el salario numérico se encuentre dentro del rango de catálogo seleccionado
  static String? salaryInRange(String? value, String rangeLabel) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa el sueldo o ingreso mensual';
    }
    final clean = value.replaceAll('\$', '').replaceAll(',', '').trim();
    final parsed = double.tryParse(clean);
    if (parsed == null || parsed <= 0) {
      return 'Ingresa un sueldo numérico válido mayor a \$0.00 MXN';
    }
    if (!MexicoCatalogHelper.isAmountInRange(parsed, rangeLabel)) {
      final desc = MexicoCatalogHelper.getRangeLimitsDescription(rangeLabel);
      return 'El sueldo ingresado (\$$clean) debe estar dentro del rango $rangeLabel ($desc)';
    }
    return null;
  }
}
