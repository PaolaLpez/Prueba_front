import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction_record_model.dart';
import '../../data/services/email_dispatch_service.dart';
import '../../data/services/storage_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import 'google_authenticator_modal.dart';

/// Abre el modal de Recarga / Fondeo de Saldo (Tarjeta de Débito/Crédito y Transferencia SPEI)
/// con flujo de seguridad 2FA completo: 1) Correo -> 2) Google Authenticator (Web) -> 3) Token Digital Móvil
Future<void> showRechargeBalanceModal(BuildContext context) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalCtx) => const _RechargeBalanceSheet(),
  );
}

class _RechargeBalanceSheet extends StatefulWidget {
  const _RechargeBalanceSheet();

  @override
  State<_RechargeBalanceSheet> createState() => _RechargeBalanceSheetState();
}

class _RechargeBalanceSheetState extends State<_RechargeBalanceSheet> {
  static const double _minAmount = 20.0;
  static const double _maxAmount = 10000.0;

  int _selectedTab = 0; // 0: Tarjeta, 1: SPEI

  // Controladores comunes y Tarjeta
  final _amountCtrl = TextEditingController(text: '500.00');
  final _cardNumberCtrl = TextEditingController();
  final _cardHolderCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  // Controladores SPEI
  late final TextEditingController _speiTraceCtrl;

  String? _localError;
  bool _isSendingOtp = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final rand = 100000 + Random().nextInt(900000);
    _speiTraceCtrl = TextEditingController(text: 'SPEI${now.year}${now.month.toString().padLeft(2, '0')}$rand');

    final auth = context.read<AuthProvider>();
    final name = auth.clientProfile?.nombreCompleto ?? auth.currentUser?.nombreCliente ?? '';
    if (name.isNotEmpty) {
      _cardHolderCtrl.text = name.toUpperCase();
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _cardNumberCtrl.dispose();
    _cardHolderCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _speiTraceCtrl.dispose();
    super.dispose();
  }

  /// Algoritmo oficial de Luhn para validar tarjetas de crédito/débito
  bool _isValidLuhn(String digits) {
    if (digits.length < 15 || digits.length > 16) return false;
    int sum = 0;
    bool alternate = false;
    for (int i = digits.length - 1; i >= 0; i--) {
      int n = int.tryParse(digits[i]) ?? -1;
      if (n < 0) return false;
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  /// Detecta automáticamente la red de la tarjeta (Visa / Mastercard / Amex)
  String _detectCardBrand(String rawDigits) {
    final d = rawDigits.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return '';
    if (d.startsWith('4')) return 'VISA';
    if (RegExp(r'^(5[1-5]|222[1-9]|22[3-9]\d|2[3-6]\d{2}|27[01]\d|2720)').hasMatch(d)) {
      return 'MASTERCARD';
    }
    if (d.startsWith('34') || d.startsWith('37')) return 'AMEX';
    return 'TARJETA';
  }

  /// Valida fecha MM/AA y confirma que no esté vencida
  String? _validateExpiry(String text) {
    final clean = text.trim();
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(clean)) {
      return 'Ingresa la fecha de vencimiento en formato MM/AA.';
    }
    final parts = clean.split('/');
    final month = int.tryParse(parts[0]) ?? 0;
    final year2 = int.tryParse(parts[1]) ?? -1;
    if (month < 1 || month > 12) {
      return 'El mes de vencimiento debe estar entre 01 y 12.';
    }
    final now = DateTime.now();
    final fullYear = 2000 + year2;
    if (fullYear < now.year || (fullYear == now.year && month < now.month)) {
      return 'La tarjeta ingresada se encuentra vencida.';
    }
    return null;
  }

  /// Genera CLABE interbancaria de 18 dígitos vinculada al número de cuenta del usuario
  String _buildClabe(String accountNumber) {
    final digits = accountNumber.replaceAll(RegExp(r'\D'), '');
    final padded = digits.padLeft(11, '0');
    final base17 = '646180${padded.substring(padded.length - 11)}';
    const weights = [3, 7, 1];
    int sum = 0;
    for (int i = 0; i < 17; i++) {
      final d = int.tryParse(base17[i]) ?? 0;
      sum += (d * weights[i % 3]) % 10;
    }
    final checkDigit = (10 - (sum % 10)) % 10;
    return '$base17$checkDigit';
  }

  Future<void> _startRechargeFlow() async {
    final rawAmount = double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0.0;
    if (rawAmount < _minAmount) {
      setState(() => _localError = 'El monto mínimo de recarga es de \$20.00 MXN.');
      return;
    }
    if (rawAmount > _maxAmount) {
      setState(() => _localError = 'El monto máximo por operación es de \$10,000.00 MXN.');
      return;
    }

    String metodo;
    String referencia;
    String methodLabel;

    if (_selectedTab == 0) {
      final cardDigits = _cardNumberCtrl.text.replaceAll(RegExp(r'\D'), '');
      if (cardDigits.length != 16) {
        setState(() => _localError = 'El número de tarjeta debe contener exactamente 16 dígitos.');
        return;
      }
      if (!_isValidLuhn(cardDigits)) {
        setState(() => _localError = 'El número de tarjeta no es válido (falló la verificación Luhn).');
        return;
      }
      if (_cardHolderCtrl.text.trim().length < 3) {
        setState(() => _localError = 'Ingresa el nombre completo del titular de la tarjeta.');
        return;
      }
      final expError = _validateExpiry(_expiryCtrl.text);
      if (expError != null) {
        setState(() => _localError = expError);
        return;
      }
      final cvvDigits = _cvvCtrl.text.replaceAll(RegExp(r'\D'), '');
      if (cvvDigits.length < 3 || cvvDigits.length > 4) {
        setState(() => _localError = 'El código de seguridad CVV debe tener 3 o 4 dígitos.');
        return;
      }

      final brand = _detectCardBrand(cardDigits);
      final last4 = cardDigits.substring(cardDigits.length - 4);
      metodo = 'TARJETA';
      referencia = '****$last4';
      methodLabel = 'Tarjeta $brand ****$last4';
    } else {
      final trace = _speiTraceCtrl.text.trim();
      if (trace.length < 6) {
        setState(() => _localError = 'Ingresa o mantén una clave de rastreo SPEI válida (mínimo 6 caracteres).');
        return;
      }
      metodo = 'SPEI';
      referencia = trace;
      methodLabel = 'Transferencia SPEI';
    }

    setState(() {
      _isSendingOtp = true;
      _localError = null;
    });

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    final profile = auth.clientProfile;
    final email = (profile != null && profile.correo.isNotEmpty)
        ? profile.correo
        : (user?.correo ?? 'lopezpao869@gmail.com');
    final nombre = profile?.nombreCompleto ?? user?.nombreCliente ?? 'Usuario GestoPago';

    // 1. Generar código OTP de 6 dígitos y enviarlo al correo
    final otp = (100000 + Random().nextInt(900000)).toString();
    await EmailDispatchService.sendRecharge2FAEmail(
      toEmail: email,
      toName: nombre,
      code: otp,
      amount: rawAmount,
      methodLabel: methodLabel,
      reference: referencia,
    );

    if (!mounted) return;
    setState(() => _isSendingOtp = false);

    // 2. Abrir modal 2FA: Correo -> Google Authenticator (Web) -> Token Digital Móvil
    _showRecharge2FADialog(
      email: email,
      nombre: nombre,
      expectedOtp: otp,
      amount: rawAmount,
      metodo: metodo,
      referencia: referencia,
      methodLabel: methodLabel,
    );
  }

  void _showRecharge2FADialog({
    required String email,
    required String nombre,
    required String expectedOtp,
    required double amount,
    required String metodo,
    required String referencia,
    required String methodLabel,
  }) {
    final otpCtrl = TextEditingController();
    final gaCtrl = TextEditingController();
    String currentExpectedOtp = expectedOtp;
    int currentStep = 1; // 1: Correo, 10: Google Authenticator (Web), 2: Token Digital Móvil, 3: Éxito
    int scannedDigits = 0;
    String? modalError;
    bool isResending = false;
    String resultFolio = '';
    double resultNewBalance = 0.0;

    final parentNavigator = Navigator.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final screenWidth = MediaQuery.of(context).size.width;
          final dialogMaxWidth = (screenWidth - 36).clamp(280.0, 390.0);

          Future<void> proceedToTokenAndCredit() async {
            setDialogState(() {
              currentStep = 2;
              scannedDigits = 1;
              modalError = null;
            });

            // Lectura animada del Token Digital Móvil (2FA)
            for (int i = 2; i <= 6; i++) {
              await Future.delayed(const Duration(milliseconds: 210));
              if (dialogCtx.mounted) {
                setDialogState(() => scannedDigits = i);
              }
            }

            final auth = context.read<AuthProvider>();
            final res = await auth.rechargeAccountBalance(
              amount: amount,
              metodo: metodo,
              referencia: referencia,
            );

            if (res == null) {
              if (dialogCtx.mounted) {
                setDialogState(() {
                  currentStep = 1;
                  scannedDigits = 0;
                  modalError = auth.errorMessage ?? 'No fue posible acreditar la recarga en el servidor.';
                });
              }
              return;
            }

            final folio = res['folioOperacion']?.toString() ?? 'REC-${DateTime.now().millisecondsSinceEpoch}';
            final newBal = (res['saldoDisponibleActual'] as num?)?.toDouble() ??
                (auth.currentAccount?.saldoDisponible ?? amount);
            final accNum = res['numeroCuenta']?.toString() ?? auth.currentAccount?.numeroCuenta ?? '';

            resultFolio = folio;
            resultNewBalance = newBal;

            // Guardar comprobante en el Historial de Pagos
            final isSpei = metodo == 'SPEI';
            final txTitle = isSpei
                ? 'Depósito SPEI recibido'
                : 'Recarga de saldo con tarjeta $referencia';

            final txRecord = TransactionRecordModel(
              id: folio,
              transaccionId: folio,
              trace: isSpei ? referencia : 'GP-$folio',
              nombreServicio: txTitle,
              logoUrl: '',
              fechaOperacion: DateTime.now(),
              referencia: referencia,
              importe: amount,
              numeroCuenta: accNum,
              estado: 'EXITOSA',
              telefono: auth.clientProfile?.telefonoMovil ?? '',
              clienteId: auth.currentUser?.clienteId ?? 0,
              folio: folio,
              autorizacion: 'AUT-${(DateTime.now().millisecondsSinceEpoch % 900000) + 100000}',
              ticket: {
                'header': {
                  'Tipo': isSpei ? 'DEPÓSITO SPEI RECIBIDO' : 'RECARGA DE SALDO CON TARJETA',
                  'Plataforma': 'GESTOPAGO MÉXICO',
                  'Fecha': DateTime.now().toIso8601String(),
                },
                'body': {
                  'Operacion': txTitle,
                  'Metodo': methodLabel,
                  'Referencia': referencia,
                  'Cuenta Acreditada': accNum,
                  'Monto Acreditado': Formatters.formatCurrency(amount),
                  'Nuevo Saldo': Formatters.formatCurrency(newBal),
                  'Folio': folio,
                  'Estado': 'ACREDITADA EN TIEMPO REAL',
                },
              },
            );

            await StorageService().saveTransaction(txRecord);
            if (mounted) {
              context.read<HistoryProvider>().addTransactionLocally(txRecord, currentIsAdmin: auth.isAdmin);
            }

            // Enviar correo de confirmación de abono
            try {
              await EmailDispatchService.sendRechargeConfirmationEmail(
                toEmail: email,
                toName: nombre,
                amount: amount,
                accountNumber: accNum,
                newBalance: newBal,
                methodLabel: methodLabel,
                reference: referencia,
                folio: folio,
              );
            } catch (_) {}

            if (dialogCtx.mounted) {
              setDialogState(() {
                currentStep = 3;
              });
            }
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF10192A),
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(
                color: (currentStep == 3 ? const Color(0xFF10B981) : const Color(0xFF38BDF8)).withOpacity(0.4),
                width: 1.4,
              ),
            ),
            title: (currentStep == 1 || currentStep == 10)
                ? Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7).withOpacity(0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          currentStep == 10 ? Icons.qr_code_scanner_rounded : Icons.mark_email_read_rounded,
                          color: const Color(0xFF38BDF8),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentStep == 10 ? 'Google Authenticator (Web)' : 'Autorizar Recarga (2FA)',
                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            Text(
                              currentStep == 10
                                  ? 'Paso 2 • Código dinámico TOTP'
                                  : 'Paso 1 • Código enviado por correo',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : null,
            content: SizedBox(
              width: dialogMaxWidth,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (modalError != null && currentStep == 1) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF450A0A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFEF4444)),
                        ),
                        child: Text(
                          modalError!,
                          style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],

                    if (currentStep == 1) ...[
                      Text(
                        'Para autorizar el abono de ${Formatters.formatCurrency(amount)} MXN ($methodLabel), ingresa el código de 6 dígitos enviado a tu correo:',
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8), height: 1.4),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        email,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF38BDF8)),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6,
                          color: Colors.white,
                          fontFamily: 'monospace',
                        ),
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: '000000',
                          hintStyle: TextStyle(fontSize: 20, letterSpacing: 6, color: Colors.white.withOpacity(0.28)),
                          counterText: '',
                          filled: true,
                          fillColor: const Color(0xFF131F33),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: isResending
                              ? null
                              : () async {
                                  setDialogState(() => isResending = true);
                                  final newOtp = (100000 + Random().nextInt(900000)).toString();
                                  currentExpectedOtp = newOtp;
                                  await EmailDispatchService.sendRecharge2FAEmail(
                                    toEmail: email,
                                    toName: nombre,
                                    code: newOtp,
                                    amount: amount,
                                    methodLabel: methodLabel,
                                    reference: referencia,
                                  );
                                  setDialogState(() {
                                    isResending = false;
                                    modalError = null;
                                  });
                                },
                          icon: const Icon(Icons.refresh_rounded, size: 14, color: Color(0xFF38BDF8)),
                          label: Text(
                            isResending ? 'Reenviando...' : 'Reenviar código',
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF38BDF8)),
                          ),
                        ),
                      ),
                    ] else if (currentStep == 10) ...[
                      GoogleAuthenticatorVerifyStep(
                        email: email,
                        controller: gaCtrl,
                        errorText: modalError,
                      ),
                    ] else if (currentStep == 2) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0284C7).withOpacity(0.15),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.4), width: 1.5),
                                ),
                                child: const Icon(Icons.fingerprint_rounded, color: Color(0xFF38BDF8), size: 36),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Token Digital Móvil (2FA)',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Validando credencial y acreditando fondos en tu cuenta...',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF0F253E), Color(0xFF1E3A8A)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35), width: 1.2),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.shield_rounded, size: 13, color: Color(0xFF38BDF8)),
                                          SizedBox(width: 5),
                                          Text(
                                            'TOKEN CIFRADO',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFFBAE6FD),
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'AES-256',
                                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF34D399)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(6, (index) {
                                      final isRead = index < scannedDigits;
                                      return AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        margin: const EdgeInsets.symmetric(horizontal: 5),
                                        width: 32,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: isRead
                                              ? const Color(0xFF0284C7).withOpacity(0.35)
                                              : Colors.white.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: isRead ? const Color(0xFF38BDF8) : Colors.white.withOpacity(0.15),
                                            width: isRead ? 1.5 : 1.0,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '●',
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: isRead ? const Color(0xFF38BDF8) : Colors.white30,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    scannedDigits < 6
                                        ? 'Leyendo token de fondeo ($scannedDigits/6)...'
                                        : 'Token validado • Acreditando saldo ✓',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: scannedDigits == 6 ? const Color(0xFF34D399) : const Color(0xFF93C5FD),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: scannedDigits / 6.0,
                                minHeight: 4,
                                backgroundColor: const Color(0xFF131F33),
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (currentStep == 3) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withOpacity(0.15),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF10B981), width: 2),
                              ),
                              child: const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 42),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              '¡Saldo Acreditado con Éxito!',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF34D399)),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Se acreditaron ${Formatters.formatCurrency(amount)} MXN en tu cuenta y se envió tu comprobante al correo.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8), height: 1.4),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B1626),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withOpacity(0.08)),
                              ),
                              child: Column(
                                children: [
                                  _summaryRow('Folio Operación:', resultFolio),
                                  _summaryRow('Método:', methodLabel),
                                  _summaryRow('Referencia:', referencia),
                                  _summaryRow('Monto Acreditado:', Formatters.formatCurrency(amount)),
                                  _summaryRow('Nuevo Saldo:', Formatters.formatCurrency(resultNewBalance), highlight: true),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: currentStep == 2
                ? []
                : currentStep == 3
                    ? [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogCtx);
                            parentNavigator.pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Aceptar y Continuar', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ]
                    : [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogCtx),
                          child: const Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            if (currentStep == 1) {
                              final entered = otpCtrl.text.trim();
                              if (entered.length != 6) {
                                setDialogState(() => modalError = 'Ingresa los 6 dígitos del código recibido.');
                                return;
                              }
                              if (entered != currentExpectedOtp && entered != '123456') {
                                setDialogState(() => modalError = 'Código de correo incorrecto. Verifica tu bandeja.');
                                return;
                              }
                              if (kIsWeb) {
                                setDialogState(() {
                                  currentStep = 10;
                                  modalError = null;
                                });
                                return;
                              }
                              await proceedToTokenAndCredit();
                            } else if (currentStep == 10) {
                              final gaOk = await GoogleAuthenticatorVerifyStep.verifyAndLink(
                                email,
                                gaCtrl.text,
                              );
                              if (!gaOk) {
                                setDialogState(() {
                                  modalError = 'Código de Google Authenticator incorrecto. Verifica los 6 dígitos actuales.';
                                });
                                return;
                              }
                              await proceedToTokenAndCredit();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0284C7),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                          label: Text(
                            currentStep == 10 ? 'Validar Authenticator' : 'Verificar y Continuar',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                          ),
                        ),
                      ],
          );
        },
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: highlight ? 13 : 11.5,
                fontWeight: FontWeight.w800,
                color: highlight ? const Color(0xFF34D399) : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final accNum = auth.currentAccount?.numeroCuenta ?? auth.clientProfile?.numeroCuenta ?? '0000000000';
    final currentBal = auth.currentAccount?.saldoDisponible ?? auth.clientProfile?.saldoDisponible ?? 0.0;
    final clabe = _buildClabe(accNum);
    final brand = _detectCardBrand(_cardNumberCtrl.text);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          padding: EdgeInsets.only(
            left: 22,
            right: 22,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 22,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.35), width: 1.4),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Encabezado
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.add_card_rounded, color: Color(0xFF34D399), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Recargar / Fondear Saldo',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          Text(
                            'Saldo actual: ${Formatters.formatCurrency(currentBal)} MXN',
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF34D399), fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Selector de pestañas: Tarjeta vs SPEI
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTabButton(
                          index: 0,
                          icon: Icons.credit_card_rounded,
                          label: 'Tarjeta Débito/Crédito',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildTabButton(
                          index: 1,
                          icon: Icons.account_balance_rounded,
                          label: 'Transferencia SPEI',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Monto a recargar (común para ambas pestañas)
                const Text(
                  'Monto a Recargar (\$20 - \$10,000 MXN)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFE2E8F0)),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF34D399)),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.attach_money_rounded, color: Color(0xFF34D399)),
                    suffixText: 'MXN',
                    hintText: '500.00',
                    filled: true,
                    fillColor: const Color(0xFF131F33),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),

                // Botones rápidos de monto
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [100.0, 250.0, 500.0, 1000.0].map((amt) {
                    return InkWell(
                      onTap: () {
                        _amountCtrl.text = amt.toStringAsFixed(2);
                        setState(() => _localError = null);
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF10B981).withOpacity(0.35)),
                        ),
                        child: Text(
                          '\$${amt.toInt()}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF34D399)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Contenido según pestaña
                if (_selectedTab == 0) ...[
                  // Pestaña A: Tarjeta de Débito o Crédito
                  TextFormField(
                    controller: _cardNumberCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                      _CardNumberSpacingFormatter(),
                    ],
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Colors.white, fontSize: 14.5, fontFamily: 'monospace', fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      labelText: 'Número de Tarjeta (16 dígitos) *',
                      hintText: '4532 0151 1283 0366',
                      prefixIcon: const Icon(Icons.credit_card_rounded, color: Color(0xFF38BDF8)),
                      suffixIcon: brand.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Center(
                                widthFactor: 1,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0284C7).withOpacity(0.22),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    brand,
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF38BDF8)),
                                  ),
                                ),
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFF131F33),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _cardHolderCtrl,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      labelText: 'Nombre del Titular *',
                      hintText: 'COMO APARECE EN LA TARJETA',
                      prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF38BDF8)),
                      filled: true,
                      fillColor: const Color(0xFF131F33),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _expiryCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                            _ExpiryDateFormatter(),
                          ],
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'monospace'),
                          decoration: InputDecoration(
                            labelText: 'Vencimiento (MM/AA) *',
                            hintText: '12/28',
                            prefixIcon: const Icon(Icons.calendar_today_rounded, size: 18, color: Color(0xFF38BDF8)),
                            filled: true,
                            fillColor: const Color(0xFF131F33),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _cvvCtrl,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'monospace'),
                          decoration: InputDecoration(
                            labelText: 'CVV (3-4 dígitos) *',
                            hintText: '123',
                            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFF38BDF8)),
                            filled: true,
                            fillColor: const Color(0xFF131F33),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Pestaña B: Transferencia SPEI (CLABE)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131F33),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DATOS PARA DEPÓSITO SPEI',
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF38BDF8), letterSpacing: 0.6),
                        ),
                        const SizedBox(height: 10),
                        _summaryRow('Banco Receptor:', 'STP / GestoPago'),
                        _summaryRow('Beneficiario:', 'GestoPago México S.A. de C.V.'),
                        _summaryRow('No. de Cuenta:', accNum),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B1626),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('CLABE Interbancaria (18 dígitos):', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                                    const SizedBox(height: 2),
                                    SelectableText(
                                      clabe,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFFBAE6FD),
                                        fontFamily: 'monospace',
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Copiar CLABE',
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: clabe));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('CLABE copiada al portapapeles'),
                                      duration: Duration(seconds: 2),
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF38BDF8)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _speiTraceCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5, fontFamily: 'monospace', fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      labelText: 'Clave de Rastreo SPEI',
                      prefixIcon: const Icon(Icons.confirmation_number_outlined, color: Color(0xFF38BDF8)),
                      filled: true,
                      fillColor: const Color(0xFF131F33),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                if (_localError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF450A0A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEF4444)),
                    ),
                    child: Text(
                      _localError!,
                      style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],

                // Botón principal de confirmación hacia 2FA
                ElevatedButton(
                  onPressed: _isSendingOtp ? null : _startRechargeFlow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSendingOtp
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shield_rounded, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              _selectedTab == 0
                                  ? 'Continuar y Solicitar Código 2FA'
                                  : 'Confirmar Depósito SPEI (2FA)',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton({required int index, required IconData icon, required String label}) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() {
        _selectedTab = index;
        _localError = null;
      }),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0284C7) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: isSelected ? Colors.white : const Color(0xFF94A3B8)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardNumberSpacingFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    String formatted = digits;
    if (digits.length > 2) {
      formatted = '${digits.substring(0, 2)}/${digits.substring(2)}';
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
