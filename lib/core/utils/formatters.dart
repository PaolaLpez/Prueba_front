import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _dateTimeFormatter = DateFormat('dd/MM/yyyy HH:mm:ss');
  static final DateFormat _dateOnlyFormatter = DateFormat('dd/MM/yyyy');

  /// Formatea cantidades numéricas a formato de moneda (ej: $ 250.00)
  static String formatCurrency(dynamic amount) {
    if (amount == null) return '\$ 0.00';
    if (amount is num) {
      return _currencyFormatter.format(amount);
    }
    final parsed = double.tryParse(amount.toString());
    if (parsed != null) {
      return _currencyFormatter.format(parsed);
    }
    return '\$ $amount';
  }

  /// Formatea fechas ISO o DateTime a formato legible de usuario
  static String formatDateTime(dynamic dateTime) {
    if (dateTime == null) return 'N/A';
    if (dateTime is DateTime) {
      return _dateTimeFormatter.format(dateTime);
    }
    try {
      final parsed = DateTime.parse(dateTime.toString());
      return _dateTimeFormatter.format(parsed);
    } catch (_) {
      return dateTime.toString();
    }
  }

  /// Formato de fecha corta
  static String formatDate(dynamic dateTime) {
    if (dateTime == null) return 'N/A';
    if (dateTime is DateTime) {
      return _dateOnlyFormatter.format(dateTime);
    }
    try {
      final parsed = DateTime.parse(dateTime.toString());
      return _dateOnlyFormatter.format(parsed);
    } catch (_) {
      return dateTime.toString();
    }
  }

  /// Enmascara números de cuenta o tarjetas (ej. ****4736)
  static String maskAccount(String? accountNumber) {
    if (accountNumber == null || accountNumber.length < 4) return '****';
    final visible = accountNumber.substring(accountNumber.length - 4);
    return '•••• •••• $visible';
  }

  /// Enmascara correos electrónicos (ej. lo****@gmail.com)
  static String maskEmail(String? email) {
    if (email == null || !email.contains('@')) return '***@***.com';
    final parts = email.split('@');
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) {
      return '${name}****@$domain';
    }
    return '${name.substring(0, 2)}****@$domain';
  }
}
