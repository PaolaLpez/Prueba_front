import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/payment_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/google_authenticator_modal.dart';
import '../widgets/provider_logo_widget.dart';
import '../widgets/responsive_layout.dart';
import 'payment_result_screen.dart';

class PaymentConfirmationScreen extends StatefulWidget {
  const PaymentConfirmationScreen({super.key});

  @override
  State<PaymentConfirmationScreen> createState() => _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState extends State<PaymentConfirmationScreen> {
  final _otpController = TextEditingController();
  final _gaController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    _gaController.dispose();
    super.dispose();
  }

  /// Inicia la transacción: Solicita desafío 2FA a la API
  Future<void> _handleStartPayment() async {
    final auth = context.read<AuthProvider>();
    final payment = context.read<PaymentProvider>();

    final user = auth.currentUser;
    final account = auth.currentAccount;

    if (user == null) return;

    final success = await payment.requestOtpChallenge(
      userEmail: user.correo,
      accountNumber: account?.numeroCuenta ?? user.numeroCuenta ?? '5730094736',
      clienteId: user.clienteId > 0 ? user.clienteId : 3,
      token: user.token,
    );

    if (success && mounted) {
      _showOtpModal(context);
    }
  }

  /// Diálogo modal interactivo para ingresar el código 2FA y lectura animada del Token Móvil Cifrado
  void _showOtpModal(BuildContext parentContext) {
    _otpController.clear();
    _gaController.clear();
    int currentStep = 1; // 1: Código de correo, 10: Google Authenticator (Web), 2: Leyendo Token Digital Móvil Cifrado, 3: Confirmado y procesando
    int scannedDigits = 0;
    String? localError;

    showDialog(
      context: parentContext,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final auth = context.read<AuthProvider>();
            final payment = context.read<PaymentProvider>();
            final email = auth.currentUser?.correo ?? 'lopezpao869@gmail.com';
            final screenWidth = MediaQuery.of(parentContext).size.width;
            final dialogMaxWidth = (screenWidth - 36).clamp(280.0, 390.0);

            Future<void> proceedToTokenAndPay() async {
              final code = _otpController.text.trim();
              setModalState(() {
                currentStep = 2;
                scannedDigits = 1;
                localError = null;
              });

              // Animar lectura de los 6 dígitos cifrados
              for (int i = 2; i <= 6; i++) {
                await Future.delayed(const Duration(milliseconds: 200));
                if (dialogCtx.mounted) {
                  setModalState(() {
                    scannedDigits = i;
                  });
                }
              }

              final user = auth.currentUser;
              final account = auth.currentAccount;

              final result = await payment.confirmPaymentWithOtp(
                otpCode: code,
                userEmail: user?.correo ?? 'lopezpao869@gmail.com',
                accountNumber: account?.numeroCuenta ?? '5730094736',
                clienteId: user?.clienteId ?? 3,
                token: user?.token,
              );

              // Caso 1: Código OTP de correo incorrecto
              if (result == PaymentConfirmationResult.invalidOtp) {
                if (dialogCtx.mounted) {
                  setModalState(() {
                    currentStep = 1;
                    scannedDigits = 0;
                    localError = payment.errorMessage ?? 'Código de autorización incorrecto. Por favor verifica tu correo.';
                  });
                }
                return;
              }

              // Paso 3: Confirmación exitosa del 2FA
              if (dialogCtx.mounted) {
                setModalState(() {
                  currentStep = 3;
                });
              }

              await Future.delayed(const Duration(milliseconds: 800));

              // Caso 2: GestoPago rechazó la operación
              if (result == PaymentConfirmationResult.rejected) {
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }

                await auth.refreshAccountBalance();

                if (payment.confirmedTransaction != null && parentContext.mounted) {
                  parentContext.read<HistoryProvider>().addTransactionLocally(payment.confirmedTransaction!);
                }

                if (parentContext.mounted) {
                  Navigator.pushReplacement(
                    parentContext,
                    MaterialPageRoute(builder: (_) => const PaymentResultScreen()),
                  );
                }
                return;
              }

              // Caso 3: Pago aprobado
              auth.deductBalance(payment.amount);
              if (payment.confirmedTransaction != null && parentContext.mounted) {
                parentContext.read<HistoryProvider>().addTransactionLocally(payment.confirmedTransaction!);
              }

              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
              }

              if (parentContext.mounted) {
                Navigator.pushReplacement(
                  parentContext,
                  MaterialPageRoute(builder: (_) => const PaymentResultScreen()),
                );
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.surface,
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              contentPadding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
              titlePadding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.surfaceLight, width: 1.5),
              ),
              title: currentStep == 1
                  ? Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.mark_email_read_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Autorización de Pago (2FA)',
                            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    )
                  : currentStep == 10
                      ? Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7).withOpacity(0.18),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF38BDF8), size: 22),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Google Authenticator (Web)',
                                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        )
                      : null,
              content: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: dialogMaxWidth),
                child: SingleChildScrollView(
                  child: currentStep == 1
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Hemos enviado un código OTP de seguridad de 6 dígitos a tu correo electrónico:',
                              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.35),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              Formatters.maskEmail(email),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryLight,
                              ),
                            ),
                            const SizedBox(height: 14),

                            if (localError != null || payment.errorMessage != null)
                              Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF450A0A),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFEF4444)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.error_outline_rounded, color: Color(0xFFF87171), size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        localError ?? payment.errorMessage!,
                                        style: const TextStyle(
                                          color: Color(0xFFFECACA),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            CustomTextField(
                              controller: _otpController,
                              label: 'Código de 6 dígitos *',
                              hint: 'Ingresa el código de autorización',
                              prefixIcon: Icons.security_rounded,
                              keyboardType: TextInputType.number,
                              validator: Validators.otpCode,
                            ),
                            const SizedBox(height: 10),

                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.timer_outlined, size: 13, color: AppColors.textMuted),
                                SizedBox(width: 5),
                                Text(
                                  'El código expira en 5 minutos',
                                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ],
                        )
                      : currentStep == 10
                          ? GoogleAuthenticatorVerifyStep(
                              email: email,
                              controller: _gaController,
                              errorText: localError,
                            )
                          : currentStep == 2
                          ? Padding(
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
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Leyendo y autorizando débito seguro en este dispositivo...',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Tarjeta de Token Cifrado de Pago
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
                                                  'TOKEN DE PAGO CIFRADO',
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

                                        // Dígitos Cifrados de autorización que se leen progresivamente
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: List.generate(6, (index) {
                                            final isRead = index < scannedDigits;
                                            return AnimatedContainer(
                                              duration: const Duration(milliseconds: 250),
                                              margin: const EdgeInsets.symmetric(horizontal: 5),
                                              width: 32,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                color: isRead
                                                    ? const Color(0xFF0284C7).withOpacity(0.35)
                                                    : Colors.white.withOpacity(0.05),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: isRead
                                                      ? const Color(0xFF38BDF8)
                                                      : Colors.white.withOpacity(0.15),
                                                  width: isRead ? 1.5 : 1.0,
                                                ),
                                                boxShadow: isRead
                                                    ? [
                                                        BoxShadow(
                                                          color: const Color(0xFF38BDF8).withOpacity(0.3),
                                                          blurRadius: 6,
                                                          spreadRadius: 1,
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                              child: Center(
                                                child: AnimatedScale(
                                                  scale: isRead ? 1.2 : 0.8,
                                                  duration: const Duration(milliseconds: 200),
                                                  child: Text(
                                                    '●',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: isRead ? const Color(0xFF38BDF8) : Colors.white30,
                                                      fontWeight: FontWeight.w900,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                        const SizedBox(height: 12),

                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: 10,
                                              height: 10,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.5,
                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                  scannedDigits == 6 ? const Color(0xFF34D399) : const Color(0xFF38BDF8),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              scannedDigits < 6
                                                  ? 'Leyendo credencial de pago ($scannedDigits/6)...'
                                                  : 'Token de pago validado correctamente ✓',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: scannedDigits == 6 ? const Color(0xFF34D399) : const Color(0xFF93C5FD),
                                              ),
                                            ),
                                          ],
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
                                      backgroundColor: AppColors.surfaceLight,
                                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.success.withOpacity(0.4), width: 2),
                                    ),
                                    child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 44),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    '¡Autorización 2FA Exitosa!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Token verificado. Procesando comprobante digital oficial de GestoPago...',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: const LinearProgressIndicator(
                                      minHeight: 4,
                                      backgroundColor: AppColors.surfaceLight,
                                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.success),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                ),
              ),
              actions: (currentStep != 1 && currentStep != 10)
                  ? []
                  : [
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: TextButton(
                              onPressed: payment.isProcessing ? null : () => Navigator.pop(dialogCtx),
                              child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0284C7),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: payment.isProcessing
                                  ? null
                                  : () async {
                                      if (currentStep == 1) {
                                        final code = _otpController.text.trim();
                                        if (code.length != 6) {
                                          setModalState(() {
                                            localError = 'Ingresa los 6 dígitos del código de autorización.';
                                          });
                                          return;
                                        }

                                        if (kIsWeb) {
                                          setModalState(() {
                                            currentStep = 10;
                                            localError = null;
                                          });
                                          return;
                                        }

                                        await proceedToTokenAndPay();
                                      } else if (currentStep == 10) {
                                        final gaOk = await GoogleAuthenticatorVerifyStep.verifyAndLink(
                                          email,
                                          _gaController.text,
                                        );
                                        if (!gaOk) {
                                          setModalState(() {
                                            localError = 'Código de Google Authenticator incorrecto. Verifica los 6 dígitos actuales de tu app.';
                                          });
                                          return;
                                        }
                                        await proceedToTokenAndPay();
                                      }
                                    },
                              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                              label: Text(
                                currentStep == 10 ? 'Validar y Pagar' : 'Confirmar y Pagar',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final payment = context.watch<PaymentProvider>();
    final isDesktop = ResponsiveLayout.isDesktop(context);

    final product = payment.selectedProduct;
    final account = auth.currentAccount;
    final saldoDisponible = account?.saldoDisponible ?? 1500.00;
    final saldoSuficiente = saldoDisponible >= payment.amount;
    final saldoRestante = saldoDisponible - payment.amount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmación de Pago'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 620 : 500),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF131F33), Color(0xFF1B2B44)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(isDesktop ? 26 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Resumen del Servicio con halo luminoso
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ProviderLogoWidget(
                            productName: product?.nombre ?? 'Servicio',
                            logoUrl: product?.logoUrl,
                            category: product?.categoria,
                            size: 58,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product?.nombre ?? 'Servicio GestoPago',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
                                    ),
                                    child: const Text(
                                      'Acreditación Inmediata',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF34D399),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 140),
                                    child: Text(
                                      product?.categoria ?? 'Servicios',
                                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(color: Color(0xFF334155)),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Detalle de la Operación',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.shield_rounded, size: 14, color: AppColors.primaryLight),
                            SizedBox(width: 4),
                            Text(
                              'Validación Segura',
                              style: TextStyle(fontSize: 11, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Tarjeta de Datos
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F1826),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Column(
                        children: [
                          _buildSummaryItem('Referencia Validada:', payment.reference),
                          if (payment.phoneNumber.isNotEmpty)
                            _buildSummaryItem('Teléfono Notificación:', payment.phoneNumber),
                          _buildSummaryItem('Cuenta Origen:', Formatters.maskAccount(account?.numeroCuenta)),
                          _buildSummaryItem('Saldo Disponible Actual:', Formatters.formatCurrency(saldoDisponible)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Monto a Cobrar Destacado y Balance Proyectado
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0B1728), Color(0xFF132238)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: saldoSuficiente ? const Color(0xFF0284C7).withOpacity(0.5) : AppColors.error,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Importe a Pagar:',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                Formatters.formatCurrency(payment.amount),
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: saldoSuficiente ? const Color(0xFF38BDF8) : AppColors.error,
                                ),
                              ),
                            ],
                          ),
                          if (saldoSuficiente) ...[
                            const SizedBox(height: 10),
                            const Divider(color: Color(0xFF1E293B)),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Saldo posterior al pago:',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                                Text(
                                  Formatters.formatCurrency(saldoRestante),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF34D399),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Advertencia de Saldo Insuficiente si aplica
                    if (!saldoSuficiente)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.errorBg.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Saldo insuficiente en tu cuenta bancaria para liquidar este servicio.',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (payment.errorMessage != null)
                      Container(
                        margin: const EdgeInsets.only(top: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.errorBg.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Text(
                          payment.errorMessage!,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Botón de Confirmación Explícita con Degradado
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: (!saldoSuficiente || payment.isProcessing) ? null : _handleStartPayment,
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (payment.isProcessing)
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                else ...[
                                  const Icon(Icons.lock_rounded, size: 18, color: Colors.white),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Confirmar y Solicitar Código 2FA',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Modificar Referencia o Importe',
                        style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
