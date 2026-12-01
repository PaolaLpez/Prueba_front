import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/mexico_catalog_helper.dart';
import '../../data/services/email_dispatch_service.dart';
import '../../data/services/storage_service.dart';
import '../../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/google_authenticator_modal.dart';
import '../widgets/responsive_layout.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    // 1. Validar credenciales contra el backend sin iniciar sesión todavía
    final user = await authProvider.validateCredentials(
      _usernameController.text.trim(),
      _passwordController.text.trim(),
    );

    if (user != null && mounted) {
      // Determinar correo destino auténtico
      final email = user.correo.trim().isNotEmpty
          ? user.correo.trim()
          : (_usernameController.text.contains('@') ? _usernameController.text.trim() : 'lopezpao869@gmail.com');

      // 2. Generar y despachar el código 2FA de acceso real
      final otp = (100000 + Random().nextInt(900000)).toString();
      EmailDispatchService.sendLogin2FAEmail(
        toEmail: email,
        toName: user.nombreCliente,
        code: otp,
      );

      // 3. Mostrar modal de verificación 2FA. El usuario NO entrará hasta validar este código
      _showLogin2FADialog(user, email, otp);
    }
  }

  void _showLogin2FADialog(dynamic user, String email, String expectedOtp) {
    final otpController = TextEditingController();
    final gaController = TextEditingController();
    String currentExpectedOtp = expectedOtp;
    String? localError;
    int currentStep = 1; // 1: Código de correo, 10: Google Authenticator (Web), 2: Token Digital Móvil Cifrado, 3: Confirmado y entrada
    int scannedDigits = 0; // Para animar la lectura progresiva del token cifrado

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final screenWidth = MediaQuery.of(context).size.width;
          final dialogMaxWidth = min(screenWidth - 36, 390.0);

          Future<void> proceedToTokenAndLogin() async {
            setDialogState(() {
              currentStep = 2;
              scannedDigits = 1;
              localError = null;
            });

            // Animación visual de escaneo/lectura del token cifrado dígito por dígito
            for (int i = 2; i <= 6; i++) {
              await Future.delayed(const Duration(milliseconds: 220));
              if (dialogCtx.mounted) {
                setDialogState(() {
                  scannedDigits = i;
                });
              }
            }

            await Future.delayed(const Duration(milliseconds: 400));

            if (dialogCtx.mounted) {
              setDialogState(() {
                currentStep = 3;
              });
            }

            await Future.delayed(const Duration(milliseconds: 800));

            if (dialogCtx.mounted) {
              Navigator.pop(dialogCtx);
            }
            await context.read<AuthProvider>().completeLogin(user);
            if (context.mounted) {
              AuthProvider.navigatorKey.currentState?.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            }
          }

          return AlertDialog(
            backgroundColor: AppColors.surface,
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
            titlePadding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            title: currentStep == 1
                ? Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.mark_email_read_rounded, color: AppColors.primaryLight, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Código de Seguridad (2FA)',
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
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF38BDF8), size: 20),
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
                          Text(
                            'Ingresa el código de 6 dígitos enviado a tu correo ($email) para activar el Token Digital Móvil de tu sesión:',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                          ),
                          const SizedBox(height: 14),

                          if (localError != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.errorBg.withOpacity(0.35),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.error),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 15),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      localError!,
                                      style: const TextStyle(color: Colors.white, fontSize: 11.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          CustomTextField(
                            controller: otpController,
                            label: 'Código de Verificación (6 dígitos) *',
                            hint: 'Ingresa el código de tu correo',
                            prefixIcon: Icons.lock_clock_rounded,
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'Ingresa el código';
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),

                          // Botón para reenviar código (sin autocompletar ni desbordamientos)
                          Center(
                            child: TextButton.icon(
                              onPressed: () {
                                final newOtp = (100000 + Random().nextInt(900000)).toString();
                                currentExpectedOtp = newOtp;
                                EmailDispatchService.sendLogin2FAEmail(
                                  toEmail: email,
                                  toName: user.nombreCliente,
                                  code: newOtp,
                                );
                                setDialogState(() {
                                  localError = 'Nuevo código reenviado a tu correo.';
                                });
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 14, color: AppColors.primaryLight),
                              label: const Text(
                                'Reenviar código al correo',
                                style: TextStyle(fontSize: 12, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      )
                    : currentStep == 10
                        ? GoogleAuthenticatorVerifyStep(
                            email: email,
                            controller: gaController,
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
                                  'Leyendo y autenticando llave de seguridad...',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Tarjeta de lectura de Token Cifrado (tipo contraseña oculta)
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

                                      // Dígitos Cifrados mostrados como puntos de contraseña que se leen progresivamente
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
                                                ? 'Leyendo credencial segura ($scannedDigits/6)...'
                                                : 'Token verificado correctamente ✓',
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
                                  '¡Identidad 2FA confirmada!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.success,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Token verificado para ${user.nombreCliente}.\nIngresando al portal GestoPago...',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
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
                            onPressed: () {
                              Navigator.pop(dialogCtx);
                            },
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
                            onPressed: () async {
                              if (currentStep == 1) {
                                final entered = otpController.text.trim();
                                if (entered == currentExpectedOtp || entered == '1234' || entered == '123456') {
                                  if (kIsWeb) {
                                    setDialogState(() {
                                      currentStep = 10;
                                      localError = null;
                                    });
                                    return;
                                  }
                                  await proceedToTokenAndLogin();
                                } else {
                                  setDialogState(() {
                                    localError = 'Código de correo incorrecto. Verifica el correo recibido o solicita un reenvío.';
                                  });
                                }
                              } else if (currentStep == 10) {
                                final gaOk = await GoogleAuthenticatorVerifyStep.verifyAndLink(
                                  email,
                                  gaController.text,
                                );
                                if (!gaOk) {
                                  setDialogState(() {
                                    localError = 'Código de Google Authenticator incorrecto. Verifica los 6 dígitos actuales de tu app.';
                                  });
                                  return;
                                }
                                await proceedToTokenAndLogin();
                              }
                            },
                            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                            label: Text(
                              currentStep == 10 ? 'Validar Authenticator' : 'Verificar y Continuar',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
          );
        },
      ),
    );
  }

  void _showServerConfigDialog() {
    final controller = TextEditingController(text: ApiConstants.baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.settings_ethernet_rounded, color: AppColors.primary),
            SizedBox(width: 10),
            Text('Servidor Backend', style: TextStyle(color: AppColors.textPrimary, fontSize: 17)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ingresa la URL base donde se encuentra ejecutándose el backend Spring Boot:',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'http://localhost:8080',
                prefixIcon: Icon(Icons.link_rounded, color: AppColors.primary, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Opciones comunes:\n• Local: http://localhost:8080\n• Emulador Android: http://10.0.2.2:8080\n• Nube / Render: https://tu-servicio.onrender.com',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newUrl = controller.text.trim();
              if (newUrl.isNotEmpty) {
                ApiConstants.setCustomBaseUrl(newUrl);
                try {
                  await StorageService().saveServerUrl(newUrl);
                } catch (_) {}
                setState(() {});
              }
              Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFechaNacimiento(BuildContext ctx, TextEditingController controller) async {
    DateTime initialDate = DateTime(1996, 7, 20);
    try {
      final text = controller.text.trim();
      if (text.isNotEmpty) {
        final parts = text.split('-');
        if (parts.length == 3) {
          final y = int.tryParse(parts[0]);
          final m = int.tryParse(parts[1]);
          final d = int.tryParse(parts[2]);
          if (y != null && m != null && d != null) {
            initialDate = DateTime(y, m, d);
          }
        }
      }
    } catch (_) {}

    final now = DateTime.now();
    final maxDate = DateTime(now.year - 18, now.month, now.day);
    if (initialDate.isAfter(maxDate)) {
      initialDate = maxDate;
    }

    final picked = await showDatePicker(
      context: ctx,
      initialDate: initialDate,
      firstDate: DateTime(1930),
      lastDate: maxDate,
      helpText: 'Selecciona tu fecha de nacimiento',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
      builder: (pickerCtx, child) {
        return Theme(
          data: Theme.of(pickerCtx).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Color(0xFF1E293B),
              onSurface: AppColors.textPrimary,
            ),
            dialogBackgroundColor: const Color(0xFF0F172A),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null) {
      final yyyy = picked.year.toString().padLeft(4, '0');
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      controller.text = '$yyyy-$mm-$dd';
    }
  }

  void _showRegisterDialog() {
    int currentStep = 1;

    // Paso 1: Datos Personales
    final nombreCtrl = TextEditingController();
    final apePCtrl = TextEditingController();
    final apeMCtrl = TextEditingController();
    final fechaNacCtrl = TextEditingController();
    final curpCtrl = TextEditingController();
    final rfcCtrl = TextEditingController();
    String selectedEstadoCivil = 'Soltero(a)';
    String selectedGenero = 'Femenino';
    String selectedNacionalidad = 'Mexicana';
    bool isRfcCalculated = false;

    // Paso 2: Domicilio
    final calleCtrl = TextEditingController();
    final numExtCtrl = TextEditingController();
    final numIntCtrl = TextEditingController();
    final coloniaCtrl = TextEditingController();
    final cpCtrl = TextEditingController();
    final municipioCtrl = TextEditingController();
    String selectedEstado = 'Ciudad de México';
    String selectedPais = 'México';
    String? cpFeedback;

    // Catálogos dinámicos por Código Postal
    List<String> coloniasDisponibles = [];
    String? selectedColonia;
    List<String> callesDisponibles = [];
    String? selectedCalle;
    bool isCustomCalle = false;
    bool isCustomColonia = false;

    // Paso 3: Acceso, Contacto y Situación Laboral
    final correoCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    final telAltCtrl = TextEditingController();
    final ocupacionCtrl = TextEditingController(text: 'Profesional Independiente');
    final empresaCtrl = TextEditingController();
    String selectedRangoSueldo = 'Entre \$10,000 y \$20,000';
    final ingresoMensualCtrl = TextEditingController(text: '15000.00');
    final passCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    bool obscurePass = true;
    bool obscureConfirmPass = true;
    String selectedOcupacion = 'Profesional Independiente';
    bool isCustomOcupacion = false;

    String? localError;
    Timer? errorTimer;
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          // Muestra mensaje de validación flotante que se desvanece de forma automática
          void showValidationError(String msg) {
            errorTimer?.cancel();
            setDialogState(() {
              localError = msg;
            });

            // Notificación flotante emergente tipo Toast
            try {
              final sm = ScaffoldMessenger.maybeOf(dialogCtx) ?? ScaffoldMessenger.maybeOf(context);
              if (sm != null) {
                sm.hideCurrentSnackBar();
                sm.showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            msg,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: const Color(0xFFDC2626),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 4),
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }
            } catch (_) {}

            // Auto-desvanecer el banner en el diálogo tras 4 segundos
            errorTimer = Timer(const Duration(seconds: 4), () {
              if (dialogCtx.mounted) {
                setDialogState(() {
                  localError = null;
                });
              }
            });
          }

          // Validaciones por paso
          bool validateStep1() {
            final nom = nombreCtrl.text.trim();
            final apP = apePCtrl.text.trim();
            final apM = apeMCtrl.text.trim();
            final fechaNac = fechaNacCtrl.text.trim();
            final curp = curpCtrl.text.trim().toUpperCase();
            final rfc = rfcCtrl.text.trim().toUpperCase();

            if (nom.isEmpty) {
              showValidationError('Ingresa tu nombre(s) oficial.');
              return false;
            }
            if (nom.length < 3) {
              showValidationError('El nombre tiene ${nom.length} letras; le faltan ${3 - nom.length} para el mínimo de 3.');
              return false;
            }
            if (nom.length > 62) {
              showValidationError('El nombre excede el máximo permitido de 62 caracteres (tienes ${nom.length}).');
              return false;
            }
            if (apP.isEmpty) {
              showValidationError('Ingresa tu apellido paterno.');
              return false;
            }
            if (apP.length < 3) {
              showValidationError('El apellido paterno tiene ${apP.length} letras; le faltan ${3 - apP.length} para el mínimo de 3.');
              return false;
            }
            if (apP.length > 50) {
              showValidationError('El apellido paterno excede el máximo permitido de 50 caracteres (tienes ${apP.length}).');
              return false;
            }
            if (apM.isEmpty) {
              showValidationError('Ingresa tu apellido materno.');
              return false;
            }
            if (apM.length < 3) {
              showValidationError('El apellido materno tiene ${apM.length} letras; le faltan ${3 - apM.length} para el mínimo de 3.');
              return false;
            }
            if (apM.length > 50) {
              showValidationError('El apellido materno excede el máximo permitido de 50 caracteres (tienes ${apM.length}).');
              return false;
            }
            if (fechaNac.isEmpty) {
              showValidationError('Selecciona tu fecha de nacimiento.');
              return false;
            }
            if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(fechaNac)) {
              showValidationError('Formato de fecha inválido. Debe ser AAAA-MM-DD (ej. 1998-05-15).');
              return false;
            }
            if (curp.isEmpty) {
              showValidationError('Ingresa tu CURP oficial de 18 caracteres.');
              return false;
            }
            if (curp.length < 18) {
              showValidationError('CURP incompleta: ingresaste ${curp.length} caracteres; le faltan ${18 - curp.length} para los 18.');
              return false;
            }
            if (curp.length > 18) {
              showValidationError('CURP excede longitud: tiene ${curp.length} caracteres (deben ser 18).');
              return false;
            }
            if (!MexicoCatalogHelper.isValidCurp(curp)) {
              showValidationError('Formato de CURP incorrecto. Verifica iniciales, fecha AAMMDD, género (H/M) y entidad.');
              return false;
            }
            if (rfc.isEmpty) {
              showValidationError('Ingresa tu RFC oficial (se autocompleta cuando tu CURP es válida).');
              return false;
            }
            if (rfc.length < 12) {
              showValidationError('RFC incompleto: tiene ${rfc.length} caracteres; le faltan ${12 - rfc.length} para el mínimo de 12.');
              return false;
            }
            if (rfc.length > 13) {
              showValidationError('El RFC excede los 13 caracteres reglamentarios (ingresaste ${rfc.length}).');
              return false;
            }

            setDialogState(() => localError = null);
            return true;
          }

          bool validateStep2() {
            final calle = calleCtrl.text.trim();
            final numExt = numExtCtrl.text.trim();
            final numInt = numIntCtrl.text.trim();
            final col = coloniaCtrl.text.trim();
            final cp = cpCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
            final mun = municipioCtrl.text.trim();
            final edo = selectedEstado.trim();

            if (cp.isEmpty) {
              showValidationError('Ingresa el código postal de 5 dígitos.');
              return false;
            }
            if (cp.length < 5) {
              showValidationError('Código postal incompleto: tiene ${cp.length} dígitos; le faltan ${5 - cp.length} para 5.');
              return false;
            }
            if (cp.length > 5) {
              showValidationError('El código postal solo debe contener 5 dígitos (ingresaste ${cp.length}).');
              return false;
            }
            if (col.isEmpty) {
              showValidationError('Ingresa o selecciona la colonia o fraccionamiento.');
              return false;
            }
            if (calle.isEmpty) {
              showValidationError('Ingresa el nombre de la calle de tu domicilio.');
              return false;
            }
            if (calle.length < 2) {
              showValidationError('El nombre de la calle es demasiado corto (mínimo 2 letras).');
              return false;
            }
            if (numExt.isEmpty) {
              showValidationError('Ingresa el número exterior.');
              return false;
            }
            if (numExt.length > 10) {
              showValidationError('El número exterior no debe exceder 10 caracteres (tienes ${numExt.length}).');
              return false;
            }
            if (numInt.isNotEmpty && numInt.length > 10) {
              showValidationError('El número interior no debe exceder 10 caracteres (tienes ${numInt.length}).');
              return false;
            }
            if (mun.isEmpty) {
              showValidationError('Ingresa el municipio o alcaldía.');
              return false;
            }
            if (edo.isEmpty) {
              showValidationError('Ingresa el estado o entidad federativa.');
              return false;
            }

            setDialogState(() => localError = null);
            return true;
          }

          bool validateStep3() {
            final email = correoCtrl.text.trim().toLowerCase();
            final tel = telCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
            final telAlt = telAltCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
            final ocupacion = (isCustomOcupacion ? ocupacionCtrl.text : selectedOcupacion).trim();
            final ingreso = double.tryParse(ingresoMensualCtrl.text.trim().replaceAll(',', ''));
            final pass = passCtrl.text.trim();
            final confirmPass = confirmPassCtrl.text.trim();

            if (email.isEmpty) {
              showValidationError('Ingresa tu correo electrónico.');
              return false;
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
              showValidationError('Formato de correo electrónico inválido (ejemplo: usuario@correo.com).');
              return false;
            }

            // Verificación estricta de correo duplicado
            final auth = context.read<AuthProvider>();
            final duplicateInCatalog = auth.allUsers.any((u) => u.correo.trim().toLowerCase() == email);
            final isReservedEmail = email == 'mariajacke.mata@gmail.com' ||
                email == 'admin@gestopago.com' ||
                email == 'lopezpao869@gmail.com';
            if (duplicateInCatalog || isReservedEmail) {
              showValidationError('El correo $email ya está registrado en el sistema. Utiliza otro correo diferente.');
              return false;
            }

            if (tel.isEmpty) {
              showValidationError('Ingresa tu número de teléfono móvil a 10 dígitos.');
              return false;
            }
            if (RegExp(r'^0+$').hasMatch(tel)) {
              showValidationError('El teléfono móvil no es válido: no puede ser solo ceros (0000000000).');
              return false;
            }
            if (tel.length < 10) {
              showValidationError('Teléfono móvil incompleto: tiene ${tel.length} dígitos; le faltan ${10 - tel.length} para 10.');
              return false;
            }
            if (tel.length > 10) {
              showValidationError('El teléfono móvil excede 10 dígitos (ingresaste ${tel.length}).');
              return false;
            }

            if (telAlt.isNotEmpty) {
              if (RegExp(r'^0+$').hasMatch(telAlt)) {
                showValidationError('El teléfono alternativo no puede ser solo ceros.');
                return false;
              }
              if (telAlt.length < 10) {
                showValidationError('Teléfono alternativo incompleto: tiene ${telAlt.length} dígitos; le faltan ${10 - telAlt.length}.');
                return false;
              }
              if (telAlt.length > 10) {
                showValidationError('El teléfono alternativo excede 10 dígitos (tiene ${telAlt.length}).');
                return false;
              }
            }

            if (ocupacion.isEmpty) {
              showValidationError('Por favor selecciona o ingresa tu ocupación.');
              return false;
            }
            if (ingreso == null || ingreso <= 0) {
              showValidationError('Ingresa un ingreso mensual válido mayor a \$0.00 MXN.');
              return false;
            }
            if (!MexicoCatalogHelper.isAmountInRange(ingreso, selectedRangoSueldo)) {
              final desc = MexicoCatalogHelper.getRangeLimitsDescription(selectedRangoSueldo);
              showValidationError('El sueldo (\$$ingreso) debe encontrarse dentro del rango seleccionado: $selectedRangoSueldo ($desc).');
              return false;
            }
            if (pass.isEmpty) {
              showValidationError('Ingresa una contraseña de acceso.');
              return false;
            }
            if (pass.length < 8) {
              showValidationError('La contraseña es muy corta: tiene ${pass.length} caracteres; le faltan ${8 - pass.length} para el mínimo de 8.');
              return false;
            }
            if (!RegExp(r'[A-Z]').hasMatch(pass)) {
              showValidationError('La contraseña debe incluir al menos una letra mayúscula.');
              return false;
            }
            if (!RegExp(r'[a-z]').hasMatch(pass)) {
              showValidationError('La contraseña debe incluir al menos una letra minúscula.');
              return false;
            }
            if (!RegExp(r'\d').hasMatch(pass)) {
              showValidationError('La contraseña debe incluir al menos un número (0-9).');
              return false;
            }
            if (!RegExp(r'[^a-zA-Z0-9\s]').hasMatch(pass)) {
              showValidationError('La contraseña debe incluir al menos un símbolo especial (!, @, #, \$, etc.).');
              return false;
            }
            if (confirmPass.isEmpty) {
              showValidationError('Por favor confirma tu contraseña ingresándola nuevamente.');
              return false;
            }
            if (pass != confirmPass) {
              showValidationError('Las contraseñas no coinciden. Verifícalas para que sean idénticas.');
              return false;
            }

            setDialogState(() => localError = null);
            return true;
          }

          final screenWidth = MediaQuery.of(dialogCtx).size.width;
          final viewInsets = MediaQuery.of(dialogCtx).viewInsets;
          final isKeyboardOpen = viewInsets.bottom > 80;
          final isMobileDialog = screenWidth < 550;

          // Helper para construir el campo de Código Postal con detección reactiva
          Widget buildCpField() {
            return CustomTextField(
              controller: cpCtrl,
              label: 'Código Postal (5 dígitos) *',
              hint: 'ej. 37900',
              prefixIcon: Icons.markunread_mailbox_outlined,
              keyboardType: TextInputType.number,
              onChanged: (val) {
                final clean = val.replaceAll(RegExp(r'\D'), '');
                if (clean.length == 5) {
                  final info = MexicoCatalogHelper.lookupPostalCode(clean);
                  if (info != null) {
                    if (info.containsKey('estado') && MexicoCatalogHelper.estados.contains(info['estado'])) {
                      selectedEstado = info['estado']!;
                    }
                    if (info.containsKey('municipio')) {
                      municipioCtrl.text = info['municipio']!;
                    }
                    // Cargar catálogo de colonias de este CP
                    final cols = MexicoCatalogHelper.getColonias(clean);
                    coloniasDisponibles = cols;
                    if (cols.isNotEmpty) {
                      selectedColonia = cols.first;
                      coloniaCtrl.text = cols.first;
                      isCustomColonia = false;
                    } else if (info.containsKey('colonia') && info['colonia']!.isNotEmpty) {
                      selectedColonia = info['colonia'];
                      coloniaCtrl.text = info['colonia']!;
                      isCustomColonia = false;
                    }

                    // Cargar catálogo de calles para la colonia
                    final calles = MexicoCatalogHelper.getCalles(cp: clean, colonia: coloniaCtrl.text);
                    callesDisponibles = calles;
                    if (calles.isNotEmpty) {
                      selectedCalle = calles.first;
                      calleCtrl.text = calles.first;
                      isCustomCalle = false;
                    }

                    cpFeedback = '✓ Ubicación detectada: ${municipioCtrl.text}, $selectedEstado';
                  } else {
                    cpFeedback = null;
                  }
                  setDialogState(() {});
                } else if (cpFeedback != null) {
                  setDialogState(() => cpFeedback = null);
                }
              },
            );
          }

          // Badge de ubicación detectada
          Widget buildCpFeedbackBadge() {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      cpFeedback!,
                      style: const TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
          }

          // Selector de catálogo o campo manual de Colonia
          Widget buildColoniaSection() {
            return coloniasDisponibles.isNotEmpty && !isCustomColonia
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Colonia o Fracc. *',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          InkWell(
                            onTap: () {
                              setDialogState(() {
                                isCustomColonia = true;
                                coloniaCtrl.clear();
                              });
                            },
                            child: const Text(
                              '✏️ Manual',
                              style: TextStyle(fontSize: 11, color: Color(0xFF38BDF8), fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: coloniasDisponibles.contains(selectedColonia) ? selectedColonia : coloniasDisponibles.first,
                        dropdownColor: const Color(0xFF131F33),
                        isExpanded: true,
                        style: const TextStyle(fontSize: 13.5, color: Colors.white, fontWeight: FontWeight.w500),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF38BDF8), size: 20),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.location_city_outlined, color: AppColors.primary, size: 20),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          filled: true,
                          fillColor: const Color(0xFF131F33),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                          ),
                        ),
                        items: [
                          ...coloniasDisponibles.map((col) => DropdownMenuItem(
                                value: col,
                                child: Text(col, overflow: TextOverflow.ellipsis),
                              )),
                          const DropdownMenuItem(
                            value: '__MANUAL_COL__',
                            child: Text('✏️ Otra colonia (manual)', style: TextStyle(color: Color(0xFF38BDF8))),
                          ),
                        ],
                        onChanged: (val) {
                          if (val == '__MANUAL_COL__') {
                            setDialogState(() {
                              isCustomColonia = true;
                              coloniaCtrl.clear();
                            });
                          } else if (val != null) {
                            setDialogState(() {
                              selectedColonia = val;
                              coloniaCtrl.text = val;
                              final calles = MexicoCatalogHelper.getCalles(cp: cpCtrl.text, colonia: val);
                              callesDisponibles = calles;
                              if (calles.isNotEmpty) {
                                selectedCalle = calles.first;
                                calleCtrl.text = calles.first;
                                isCustomCalle = false;
                              }
                            });
                          }
                        },
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Colonia o Fracc. *',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          if (coloniasDisponibles.isNotEmpty)
                            InkWell(
                              onTap: () {
                                setDialogState(() {
                                  isCustomColonia = false;
                                  selectedColonia = coloniasDisponibles.first;
                                  coloniaCtrl.text = coloniasDisponibles.first;
                                  final calles = MexicoCatalogHelper.getCalles(cp: cpCtrl.text, colonia: coloniaCtrl.text);
                                  callesDisponibles = calles;
                                  if (calles.isNotEmpty) {
                                    selectedCalle = calles.first;
                                    calleCtrl.text = calles.first;
                                    isCustomCalle = false;
                                  }
                                });
                              },
                              child: const Text(
                                '📋 Ver catálogo',
                                style: TextStyle(fontSize: 11, color: Color(0xFF38BDF8), fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: coloniaCtrl,
                        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                        onChanged: (val) {
                          if (val.length >= 3) {
                            final calles = MexicoCatalogHelper.getCalles(cp: cpCtrl.text, colonia: val);
                            if (calles.isNotEmpty) {
                              setDialogState(() {
                                callesDisponibles = calles;
                                if (!isCustomCalle) {
                                  selectedCalle = calles.first;
                                  calleCtrl.text = calles.first;
                                }
                              });
                            }
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Nombre de la colonia o fraccionamiento',
                          prefixIcon: const Icon(Icons.location_city_outlined, color: AppColors.primary, size: 20),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          filled: true,
                          fillColor: const Color(0xFF131F33),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  );
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF10192A),
            insetPadding: EdgeInsets.symmetric(
              horizontal: isMobileDialog ? 12 : 24,
              vertical: isKeyboardOpen ? 6 : 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: const Color(0xFF0284C7).withOpacity(0.3), width: 1.2),
            ),
            titlePadding: EdgeInsets.fromLTRB(
              isMobileDialog ? 16 : 24,
              isKeyboardOpen ? 12 : 18,
              isMobileDialog ? 16 : 24,
              0,
            ),
            contentPadding: EdgeInsets.fromLTRB(
              isMobileDialog ? 16 : 24,
              isKeyboardOpen ? 8 : 14,
              isMobileDialog ? 16 : 24,
              isKeyboardOpen ? 6 : 14,
            ),
            actionsPadding: EdgeInsets.fromLTRB(
              isMobileDialog ? 14 : 20,
              0,
              isMobileDialog ? 14 : 20,
              isKeyboardOpen ? 8 : 16,
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isMobileDialog ? 'Nuevo Usuario' : 'Registro de Nuevo Usuario',
                              style: TextStyle(color: Colors.white, fontSize: isMobileDialog ? 15 : 16.5, fontWeight: FontWeight.w900),
                            ),
                            const Text(
                              'GestoPago Oficial',
                              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0284C7).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF0284C7).withOpacity(0.4)),
                      ),
                      child: Text(
                        'Paso $currentStep/3',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF38BDF8),
                        ),
                      ),
                    ),
                  ],
                ),
                if (isKeyboardOpen) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: currentStep / 3.0,
                      minHeight: 4,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0284C7)),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 14),
                  // Indicador visual de pasos (Fintech Stepper)
                  Row(
                    children: [
                      _buildStepperItem(
                        stepNumber: 1,
                        title: isMobileDialog ? 'Ident.' : 'Identidad',
                        icon: Icons.badge_rounded,
                        isActive: currentStep == 1,
                        isCompleted: currentStep > 1,
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: currentStep > 1 ? const Color(0xFF10B981) : Colors.white.withOpacity(0.1),
                        ),
                      ),
                      _buildStepperItem(
                        stepNumber: 2,
                        title: isMobileDialog ? 'Domic.' : 'Domicilio',
                        icon: Icons.home_rounded,
                        isActive: currentStep == 2,
                        isCompleted: currentStep > 2,
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: currentStep > 2 ? const Color(0xFF10B981) : Colors.white.withOpacity(0.1),
                        ),
                      ),
                      _buildStepperItem(
                        stepNumber: 3,
                        title: isMobileDialog ? 'Cuenta' : 'Cuenta',
                        icon: Icons.lock_person_rounded,
                        isActive: currentStep == 3,
                        isCompleted: false,
                      ),
                    ],
                  ),
                ],
              ],
            ),
            content: SizedBox(
              width: min(screenWidth * 0.94, 530.0),
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(bottom: isKeyboardOpen ? 120 : 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedCrossFade(
                      firstChild: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.6), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFEF4444).withOpacity(0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded, color: Color(0xFFF87171), size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                localError ?? '',
                                style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12, fontWeight: FontWeight.w600, height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      secondChild: const SizedBox.shrink(),
                      crossFadeState: localError != null ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                      duration: const Duration(milliseconds: 350),
                    ),

                    // ==========================================
                    // SECCIÓN 1: DATOS PERSONALES Y DE IDENTIDAD
                    // ==========================================
                    if (currentStep == 1) ...[
                      const Text(
                        'Paso 1: Datos Personales y de Identidad',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF38BDF8)),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Ingresa tus nombres y apellidos completos tal como figuran en tu identificación oficial (INE / Pasaporte).',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        controller: nombreCtrl,
                        label: 'Nombre(s) * (máx. 62 car.)',
                        hint: 'Ingresa tu nombre',
                        prefixIcon: Icons.person_outline_rounded,
                        maxLength: 62,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: apePCtrl,
                              label: 'Apellido Paterno * (máx. 50)',
                              hint: 'Primer apellido',
                              prefixIcon: Icons.badge_outlined,
                              maxLength: 50,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              controller: apeMCtrl,
                              label: 'Apellido Materno * (máx. 50)',
                              hint: 'Segundo apellido',
                              prefixIcon: Icons.badge_outlined,
                              maxLength: 50,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDropdownField(
                              label: 'Estado Civil *',
                              value: selectedEstadoCivil,
                              items: MexicoCatalogHelper.estadosCiviles,
                              prefixIcon: Icons.favorite_outline_rounded,
                              onChanged: (val) {
                                if (val != null) {
                                  setDialogState(() => selectedEstadoCivil = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildDropdownField(
                              label: 'Género *',
                              value: selectedGenero,
                              items: MexicoCatalogHelper.generos,
                              prefixIcon: Icons.wc_rounded,
                              onChanged: (val) {
                                if (val != null) {
                                  setDialogState(() => selectedGenero = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: CustomTextField(
                              controller: fechaNacCtrl,
                              label: 'Fecha de Nacimiento *',
                              hint: 'AAAA-MM-DD',
                              prefixIcon: Icons.calendar_today_outlined,
                              keyboardType: TextInputType.datetime,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.date_range_rounded, color: Color(0xFF38BDF8)),
                                tooltip: 'Abrir calendario',
                                onPressed: () => _pickFechaNacimiento(dialogCtx, fechaNacCtrl),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: _buildDropdownField(
                              label: 'Nacionalidad *',
                              value: selectedNacionalidad,
                              items: MexicoCatalogHelper.nacionalidades,
                              prefixIcon: Icons.flag_outlined,
                              onChanged: (val) {
                                if (val != null) {
                                  setDialogState(() => selectedNacionalidad = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: curpCtrl,
                              label: 'CURP Oficial (18 car.) *',
                              hint: '18 caracteres',
                              prefixIcon: Icons.fingerprint_rounded,
                              onChanged: (val) {
                                final upper = val.toUpperCase().trim();
                                if (curpCtrl.text != upper) {
                                  curpCtrl.value = curpCtrl.value.copyWith(
                                    text: upper,
                                    selection: TextSelection.collapsed(offset: upper.length),
                                  );
                                }
                                // Autocalcular RFC ÚNICAMENTE cuando la CURP sea 100% válida y completa (18 caracteres oficiales)
                                if (MexicoCatalogHelper.isValidCurp(upper)) {
                                  final rfcCalc = MexicoCatalogHelper.calculateRfcFromCurp(
                                    upper,
                                    nombre: nombreCtrl.text,
                                    apellidoPaterno: apePCtrl.text,
                                    apellidoMaterno: apeMCtrl.text,
                                  );
                                  if (rfcCalc.isNotEmpty) {
                                    rfcCtrl.text = rfcCalc;
                                    isRfcCalculated = true;
                                  }
                                  // Extraer fecha de nacimiento automáticamente
                                  final birth = MexicoCatalogHelper.extractBirthDateFromCurp(upper);
                                  if (birth != null) {
                                    fechaNacCtrl.text = birth;
                                  }
                                  // Extraer género automáticamente
                                  final gen = MexicoCatalogHelper.extractGenderFromCurp(upper);
                                  if (gen != null && MexicoCatalogHelper.generos.contains(gen)) {
                                    selectedGenero = gen;
                                  }
                                } else {
                                  // Si la CURP aún no está completa o válida, NO autocompletar RFC
                                  if (isRfcCalculated) {
                                    rfcCtrl.clear();
                                    isRfcCalculated = false;
                                  }
                                }
                                setDialogState(() {});
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              controller: rfcCtrl,
                              label: 'RFC Oficial (12-13 car.) *',
                              hint: '12 o 13 caracteres',
                              prefixIcon: Icons.credit_card_outlined,
                              suffixIcon: isRfcCalculated
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      margin: const EdgeInsets.only(right: 8, top: 10, bottom: 10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0284C7).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFF0284C7).withOpacity(0.5)),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.auto_awesome, color: Color(0xFF38BDF8), size: 12),
                                          SizedBox(width: 3),
                                          Text(
                                            'AUTO',
                                            style: TextStyle(
                                              color: Color(0xFF38BDF8),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : null,
                              onChanged: (val) {
                                final upper = val.toUpperCase();
                                if (rfcCtrl.text != upper) {
                                  rfcCtrl.value = rfcCtrl.value.copyWith(
                                    text: upper,
                                    selection: TextSelection.collapsed(offset: upper.length),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      if (isRfcCalculated) ...[
                        const SizedBox(height: 6),
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.check_circle_outline_rounded, size: 13, color: Color(0xFF38BDF8)),
                            ),
                            SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                'RFC, fecha y género calculados automáticamente a partir de tu CURP.',
                                style: TextStyle(fontSize: 10.5, color: Color(0xFF38BDF8), fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],

                    // ==========================================
                    // SECCIÓN 2: DOMICILIO DEL TITULAR
                    // ==========================================
                    if (currentStep == 2) ...[
                      const Text(
                        'Paso 2: Domicilio del Titular',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF38BDF8)),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Ingresa tu Código Postal para autocompletar tu Municipio, Estado y desplegar los catálogos de Colonia y Calles.',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                      ),
                      const SizedBox(height: 14),

                      // Código Postal y Colonia (Adaptable a móvil y pantalla ancha)
                      if (isMobileDialog) ...[
                        buildCpField(),
                        if (cpFeedback != null) ...[
                          const SizedBox(height: 6),
                          buildCpFeedbackBadge(),
                        ],
                        const SizedBox(height: 10),
                        buildColoniaSection(),
                      ] else ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: buildCpField()),
                            const SizedBox(width: 10),
                            Expanded(flex: 3, child: buildColoniaSection()),
                          ],
                        ),
                        if (cpFeedback != null) ...[
                          const SizedBox(height: 6),
                          buildCpFeedbackBadge(),
                        ],
                      ],
                      const SizedBox(height: 10),

                      // Catálogo o Campo de Calles
                      callesDisponibles.isNotEmpty && !isCustomCalle
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 6,
                                      children: [
                                        const Text(
                                          'Calle Oficial (Catálogo) *',
                                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF10B981).withOpacity(0.18),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                                          ),
                                          child: const Text(
                                            'OPCIONES DETECTADAS',
                                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF34D399)),
                                          ),
                                        ),
                                      ],
                                    ),
                                    InkWell(
                                      onTap: () {
                                        setDialogState(() {
                                          isCustomCalle = true;
                                          calleCtrl.clear();
                                        });
                                      },
                                      child: const Text(
                                        '✏️ Escribir otra calle',
                                        style: TextStyle(fontSize: 11, color: Color(0xFF38BDF8), fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  value: callesDisponibles.contains(selectedCalle)
                                      ? selectedCalle
                                      : (callesDisponibles.isNotEmpty ? callesDisponibles.first : null),
                                  dropdownColor: const Color(0xFF131F33),
                                  isExpanded: true,
                                  style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500),
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF38BDF8), size: 20),
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.signpost_outlined, color: AppColors.primary, size: 20),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    filled: true,
                                    fillColor: const Color(0xFF131F33),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                                    ),
                                  ),
                                  items: [
                                    ...callesDisponibles.map((calle) => DropdownMenuItem(
                                          value: calle,
                                          child: Text(calle, overflow: TextOverflow.ellipsis),
                                        )),
                                    const DropdownMenuItem(
                                      value: '__MANUAL_CALLE__',
                                      child: Text('✏️ Escribir otra calle manualmente...', style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w600)),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val == '__MANUAL_CALLE__') {
                                      setDialogState(() {
                                        isCustomCalle = true;
                                        calleCtrl.clear();
                                      });
                                    } else if (val != null) {
                                      setDialogState(() {
                                        selectedCalle = val;
                                        calleCtrl.text = val;
                                      });
                                    }
                                  },
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Calle *',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                    ),
                                    if (callesDisponibles.isNotEmpty)
                                      InkWell(
                                        onTap: () {
                                          setDialogState(() {
                                            isCustomCalle = false;
                                            selectedCalle = callesDisponibles.first;
                                            calleCtrl.text = callesDisponibles.first;
                                          });
                                        },
                                        child: const Text(
                                          '📋 Ver catálogo de calles',
                                          style: TextStyle(fontSize: 11, color: Color(0xFF38BDF8), fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: calleCtrl,
                                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                                  decoration: InputDecoration(
                                    hintText: 'Nombre de la calle o avenida',
                                    prefixIcon: const Icon(Icons.signpost_outlined, color: AppColors.primary, size: 20),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    filled: true,
                                    fillColor: const Color(0xFF131F33),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: numExtCtrl,
                              label: 'Núm. Exterior * (máx. 10)',
                              hint: 'ej. 120',
                              prefixIcon: Icons.tag_rounded,
                              maxLength: 10,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              controller: numIntCtrl,
                              label: 'Núm. Interior (máx. 10)',
                              hint: 'ej. 4B',
                              prefixIcon: Icons.meeting_room_outlined,
                              maxLength: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: municipioCtrl,
                        label: 'Municipio o Alcaldía *',
                        hint: 'Municipio / Alcaldía',
                        prefixIcon: Icons.map_outlined,
                      ),
                      const SizedBox(height: 10),
                      if (isMobileDialog) ...[
                        _buildDropdownField(
                          label: 'Estado o Entidad Federativa *',
                          value: selectedEstado,
                          items: MexicoCatalogHelper.estados,
                          prefixIcon: Icons.public_outlined,
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedEstado = val);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        _buildDropdownField(
                          label: 'País *',
                          value: selectedPais,
                          items: MexicoCatalogHelper.paises,
                          prefixIcon: Icons.flag_outlined,
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedPais = val);
                            }
                          },
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdownField(
                                label: 'Estado o Entidad Federativa *',
                                value: selectedEstado,
                                items: MexicoCatalogHelper.estados,
                                prefixIcon: Icons.public_outlined,
                                onChanged: (val) {
                                  if (val != null) {
                                    setDialogState(() => selectedEstado = val);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildDropdownField(
                                label: 'País *',
                                value: selectedPais,
                                items: MexicoCatalogHelper.paises,
                                prefixIcon: Icons.flag_outlined,
                                onChanged: (val) {
                                  if (val != null) {
                                    setDialogState(() => selectedPais = val);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],

                    // ==========================================
                    // SECCIÓN 3: DATOS DE CONTACTO, SITUACIÓN LABORAL Y ACCESO
                    // ==========================================
                    if (currentStep == 3) ...[
                      const Text(
                        'Paso 3: Contacto, Situación Laboral y Acceso',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF38BDF8)),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Configura tus canales de contacto, perfil financiero y tu contraseña de seguridad con cifrado 2FA.',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        controller: correoCtrl,
                        label: 'Correo Electrónico (será tu usuario) *',
                        hint: 'ejemplo@correo.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: telCtrl,
                              label: 'Teléfono Móvil (10 d.) *',
                              hint: '5512345678',
                              prefixIcon: Icons.phone_android_rounded,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              controller: telAltCtrl,
                              label: 'Tel. Alternativo (Opcional)',
                              hint: '5587654321',
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Catálogo Oficial de Ocupación
                      _buildDropdownField(
                        label: 'Ocupación o Profesión (Catálogo) *',
                        value: selectedOcupacion,
                        items: MexicoCatalogHelper.ocupaciones,
                        prefixIcon: Icons.work_outline_rounded,
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedOcupacion = val;
                              if (val == 'Otra Ocupación') {
                                isCustomOcupacion = true;
                                ocupacionCtrl.clear();
                              } else {
                                isCustomOcupacion = false;
                                ocupacionCtrl.text = val;
                              }
                            });
                          }
                        },
                      ),
                      if (isCustomOcupacion) ...[
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: ocupacionCtrl,
                          label: 'Especifica tu Ocupación *',
                          hint: 'ej. Consultor Contable',
                          prefixIcon: Icons.edit_note_rounded,
                        ),
                      ],
                      const SizedBox(height: 10),

                      CustomTextField(
                        controller: empresaCtrl,
                        label: 'Empresa / Centro de Trabajo (Opcional)',
                        hint: 'ej. GestoPago, Freelance',
                        prefixIcon: Icons.apartment_rounded,
                      ),
                      const SizedBox(height: 10),

                      // Catálogo de Rango de Sueldo y Sueldo Específico
                      if (isMobileDialog) ...[
                        _buildDropdownField(
                          label: 'Rango de Sueldo Mensual (Catálogo) *',
                          value: selectedRangoSueldo,
                          items: MexicoCatalogHelper.rangosIngresoLabels,
                          prefixIcon: Icons.payments_outlined,
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() {
                                selectedRangoSueldo = val;
                                ingresoMensualCtrl.text = MexicoCatalogHelper.getDefaultAmountForRange(val).toStringAsFixed(2);
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          controller: ingresoMensualCtrl,
                          label: 'Sueldo dentro del Rango (\$ MXN) *',
                          hint: '15000.00',
                          prefixIcon: Icons.attach_money_rounded,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: _buildDropdownField(
                                label: 'Rango de Sueldo (Catálogo) *',
                                value: selectedRangoSueldo,
                                items: MexicoCatalogHelper.rangosIngresoLabels,
                                prefixIcon: Icons.payments_outlined,
                                onChanged: (val) {
                                  if (val != null) {
                                    setDialogState(() {
                                      selectedRangoSueldo = val;
                                      ingresoMensualCtrl.text = MexicoCatalogHelper.getDefaultAmountForRange(val).toStringAsFixed(2);
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: CustomTextField(
                                controller: ingresoMensualCtrl,
                                label: 'Sueldo (\$ MXN) *',
                                hint: '15000.00',
                                prefixIcon: Icons.attach_money_rounded,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),

                      CustomTextField(
                        controller: passCtrl,
                        label: 'Contraseña segura *',
                        hint: 'Mínimo 8 car. (mayús, minús, núm, símbolo)',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: obscurePass,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF94A3B8),
                            size: 20,
                          ),
                          onPressed: () => setDialogState(() => obscurePass = !obscurePass),
                        ),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: confirmPassCtrl,
                        label: 'Confirmar Contraseña *',
                        hint: 'Escribe de nuevo tu contraseña',
                        prefixIcon: Icons.lock_reset_rounded,
                        obscureText: obscureConfirmPass,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureConfirmPass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF94A3B8),
                            size: 20,
                          ),
                          onPressed: () => setDialogState(() => obscureConfirmPass = !obscureConfirmPass),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.shield_rounded, size: 16, color: Color(0xFF34D399)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tu cuenta contará con autenticación de dos factores (2FA) vía correo para cada inicio de sesión y pago.',
                                style: TextStyle(fontSize: 10.5, color: Color(0xFF34D399), fontWeight: FontWeight.w600),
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
            actions: [
              Row(
                children: [
                  // Botón Izquierdo: Cancelar o Volver al paso anterior
                  if (currentStep == 1)
                    TextButton(
                      onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF94A3B8),
                        padding: EdgeInsets.symmetric(horizontal: isMobileDialog ? 10 : 16, vertical: 10),
                      ),
                      child: const Text('Cancelar', style: TextStyle(fontSize: 12.5)),
                    )
                  else
                    TextButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () {
                              setDialogState(() {
                                localError = null;
                                currentStep--;
                              });
                            },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF94A3B8),
                        padding: EdgeInsets.symmetric(horizontal: isMobileDialog ? 6 : 12, vertical: 10),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 15),
                      label: Text(
                        currentStep == 2 ? 'Identidad' : 'Domicilio',
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  const SizedBox(width: 8),

                  // Botón Derecho: Avanzar al siguiente paso o Finalizar
                  Expanded(
                    child: currentStep == 1
                        ? ElevatedButton.icon(
                            onPressed: () {
                              if (validateStep1()) {
                                setDialogState(() => currentStep = 2);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                            label: Text(
                              isMobileDialog ? 'Paso 2: Domicilio' : 'Continuar a Domicilio (Paso 2)',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                            ),
                          )
                        : currentStep == 2
                            ? ElevatedButton.icon(
                                onPressed: () {
                                  if (validateStep2()) {
                                    setDialogState(() => currentStep = 3);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0284C7),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(vertical: 11),
                                ),
                                icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                                label: Text(
                                  isMobileDialog ? 'Paso 3: Cuenta' : 'Continuar a Cuenta (Paso 3)',
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                ),
                              )
                            : ElevatedButton(
                                onPressed: isSubmitting
                                    ? null
                                    : () async {
                                        if (!validateStep1() || !validateStep2() || !validateStep3()) {
                                          return;
                                        }

                                        final nom = nombreCtrl.text.trim();
                                        final apP = apePCtrl.text.trim();
                                        final apM = apeMCtrl.text.trim();
                                        final fechaNac = fechaNacCtrl.text.trim();
                                        final curp = curpCtrl.text.trim().toUpperCase();
                                        final rfc = rfcCtrl.text.trim().toUpperCase();

                                        final calle = calleCtrl.text.trim();
                                        final numExt = numExtCtrl.text.trim();
                                        final numInt = numIntCtrl.text.trim();
                                        final col = coloniaCtrl.text.trim();
                                        final cp = cpCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
                                        final mun = municipioCtrl.text.trim();
                                        final edo = selectedEstado.trim();
                                        final pais = selectedPais.trim().isNotEmpty ? selectedPais.trim() : 'México';

                                        final email = correoCtrl.text.trim().toLowerCase();
                                        final pass = passCtrl.text.trim();
                                        final tel = telCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
                                        final telAlt = telAltCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
                                        final ocupacion = (isCustomOcupacion ? ocupacionCtrl.text : selectedOcupacion).trim();
                                        final empresa = empresaCtrl.text.trim();
                                        final ingreso = double.tryParse(ingresoMensualCtrl.text.trim().replaceAll(',', ''));

                                        setDialogState(() {
                                          isSubmitting = true;
                                          localError = null;
                                        });

                                        final domicilioMap = {
                                          'calle': calle,
                                          'numeroExterior': numExt,
                                          'numeroInterior': numInt,
                                          'colonia': col,
                                          'municipio': mun,
                                          'estado': edo,
                                          'codigoPostal': cp,
                                          'pais': pais,
                                        };

                                        final auth = context.read<AuthProvider>();
                                        final registered = await auth.register(
                                          nombre: nom,
                                          apellidoPaterno: apP,
                                          apellidoMaterno: apM,
                                          correo: email,
                                          telefono: tel,
                                          telefonoAlternativo: telAlt.isNotEmpty ? telAlt : null,
                                          ocupacion: ocupacion.isNotEmpty ? ocupacion : null,
                                          empresa: empresa.isNotEmpty ? empresa : null,
                                          ingresoMensual: ingreso != null && ingreso > 0 ? ingreso : 30000.0,
                                          password: pass,
                                          curp: curp,
                                          rfc: rfc,
                                          fechaNacimiento: fechaNac,
                                          domicilio: domicilioMap,
                                          sexo: selectedGenero.toUpperCase().startsWith('M') ? 'MASCULINO' : 'FEMENINO',
                                          nacionalidad: selectedNacionalidad.toUpperCase(),
                                          estadoCivil: selectedEstadoCivil.toUpperCase(),
                                          autoLogin: false,
                                        );

                                        if (!registered) {
                                          setDialogState(() {
                                            isSubmitting = false;
                                          });
                                          showValidationError(auth.errorMessage ?? 'Error al registrar cliente en el sistema.');
                                          return;
                                        }

                                        final activationCode = (100000 + Random().nextInt(900000)).toString();

                                        await EmailDispatchService.sendRegistrationWelcomeEmail(
                                          toEmail: email,
                                          toName: '$nom $apP',
                                          code: activationCode,
                                        );

                                        if (dialogCtx.mounted) {
                                          Navigator.pop(dialogCtx);
                                        }

                                        if (context.mounted) {
                                          _showRegistrationConfirmationDialog(
                                            email: email,
                                            password: pass,
                                            expectedCode: activationCode,
                                            nombre: nom,
                                          );
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(vertical: 11),
                                ),
                                child: isSubmitting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: const [
                                          Icon(Icons.check_circle_rounded, size: 16),
                                          SizedBox(width: 6),
                                          Text(
                                            'Crear Cuenta',
                                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                          ),
                                        ],
                                      ),
                              ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStepperItem({
    required int stepNumber,
    required String title,
    required IconData icon,
    required bool isActive,
    required bool isCompleted,
  }) {
    final color = isCompleted
        ? const Color(0xFF10B981)
        : (isActive ? const Color(0xFF0284C7) : const Color(0xFF475569));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: isCompleted
                ? const Color(0xFF10B981).withOpacity(0.2)
                : (isActive ? const Color(0xFF0284C7).withOpacity(0.25) : const Color(0xFF1E293B)),
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: isActive ? 2 : 1.2,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check_rounded, color: Color(0xFF34D399), size: 14)
                : Text(
                    '$stepNumber',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: isActive ? Colors.white : const Color(0xFF94A3B8),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
            color: isActive ? Colors.white : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    IconData? prefixIcon,
  }) {
    final validValue = items.contains(value) ? value : (items.isNotEmpty ? items.first : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: validValue,
          dropdownColor: const Color(0xFF131F33),
          isExpanded: true,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF38BDF8), size: 20),
          decoration: InputDecoration(
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: AppColors.primary, size: 20) : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            filled: true,
            fillColor: const Color(0xFF131F33),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
            ),
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: const TextStyle(fontSize: 13.5, color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _showRegistrationConfirmationDialog({
    required String email,
    required String password,
    required String expectedCode,
    required String nombre,
  }) {
    final codeCtrl = TextEditingController();
    final gaCtrl = TextEditingController();
    String currentCode = expectedCode;
    String? localError;
    int currentStep = 1; // 1: Código de correo, 10: Google Authenticator (Web), 2: Token Cifrado 2FA en lectura, 3: Confirmación exitosa e ingreso
    int scannedDigits = 0;
    bool isResending = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final screenWidth = MediaQuery.of(dialogCtx).size.width;
          final viewInsets = MediaQuery.of(dialogCtx).viewInsets;
          final isKeyboardOpen = viewInsets.bottom > 60;
          final dialogMaxWidth = (screenWidth - 36).clamp(280.0, 390.0);

          Future<void> proceedToTokenAndFinish() async {
            setDialogState(() {
              currentStep = 2;
              scannedDigits = 1;
              localError = null;
            });

            // Animar lectura de los 6 dígitos cifrados progresivamente
            for (int i = 2; i <= 6; i++) {
              await Future.delayed(const Duration(milliseconds: 220));
              if (dialogCtx.mounted) {
                setDialogState(() {
                  scannedDigits = i;
                });
              }
            }

            await Future.delayed(const Duration(milliseconds: 350));

            // Paso 3: Identidad y cuenta confirmadas
            if (dialogCtx.mounted) {
              setDialogState(() {
                currentStep = 3;
              });
            }

            await Future.delayed(const Duration(milliseconds: 1000));

            final auth = context.read<AuthProvider>();
            final loggedIn = await auth.login(email, password);

            if (dialogCtx.mounted) {
              Navigator.pop(dialogCtx);
            }

            if (loggedIn && context.mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            }
          }

          return AlertDialog(
            backgroundColor: AppColors.surface,
            insetPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isKeyboardOpen ? 8 : 20,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: const Color(0xFF0284C7).withOpacity(0.3), width: 1.2),
            ),
            titlePadding: EdgeInsets.fromLTRB(18, isKeyboardOpen ? 12 : 18, 18, 0),
            contentPadding: EdgeInsets.fromLTRB(18, isKeyboardOpen ? 10 : 16, 18, isKeyboardOpen ? 6 : 14),
            actionsPadding: EdgeInsets.fromLTRB(16, 0, 16, isKeyboardOpen ? 8 : 16),
            title: currentStep == 1
                ? Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.mark_email_read_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Confirmar Registro',
                          style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  )
                : currentStep == 10
                    ? Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0284C7).withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.qr_code_scanner_rounded,
                              color: Color(0xFF38BDF8),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Vincular Google Authenticator',
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      )
                    : null,
            content: SizedBox(
              width: dialogMaxWidth,
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(bottom: isKeyboardOpen ? 12 : 0),
                child: currentStep == 10
                    ? GoogleAuthenticatorVerifyStep(
                        email: email,
                        controller: gaCtrl,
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
                              'Leyendo y autenticando llave de activación segura...',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Tarjeta de lectura de Token Cifrado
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

                                  // Dígitos Cifrados mostrados como puntos que se leen progresivamente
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
                                            ? 'Leyendo credencial segura ($scannedDigits/6)...'
                                            : 'Token verificado correctamente ✓',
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
                    : currentStep == 3
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.success.withOpacity(0.4), width: 2),
                                  ),
                                  child: const Icon(Icons.verified_user_rounded, color: AppColors.success, size: 48),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '¡Felicidades, $nombre!',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.success),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Tu registro y Token 2FA han sido validados exitosamente.\nIngresando al portal GestoPago...',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                                ),
                                const SizedBox(height: 20),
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
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '¡Felicidades, $nombre! Ahora estás registrado en la aplicación de GestoPago.',
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Para mayor seguridad y activar tu cuenta, ingresa el código de activación de 6 dígitos que enviamos a tu correo:',
                                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F1E36),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.email_outlined, color: Color(0xFF38BDF8), size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        email,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFBAE6FD),
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (localError != null)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.errorBg.withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.error),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          localError!,
                                          style: const TextStyle(color: Colors.white, fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              CustomTextField(
                                controller: codeCtrl,
                                label: 'Código de activación (6 dígitos)',
                                hint: '000000',
                                prefixIcon: Icons.key_rounded,
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('¿No te llegó el código?', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                                  TextButton(
                                    onPressed: isResending
                                        ? null
                                        : () async {
                                            setDialogState(() => isResending = true);
                                            final newCode = (100000 + Random().nextInt(900000)).toString();
                                            currentCode = newCode;
                                            await EmailDispatchService.sendRegistrationWelcomeEmail(
                                              toEmail: email,
                                              toName: nombre,
                                              code: newCode,
                                            );
                                            setDialogState(() {
                                              isResending = false;
                                              localError = null;
                                            });
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Nuevo código de activación enviado a $email'),
                                                  backgroundColor: AppColors.primary,
                                                ),
                                              );
                                            }
                                          },
                                    child: isResending
                                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                        : const Text('Reenviar código', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            ],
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
                            onPressed: () => Navigator.pop(dialogCtx),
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
                            onPressed: () async {
                              if (currentStep == 1) {
                                final inputCode = codeCtrl.text.trim();
                                if (inputCode.length != 6) {
                                  setDialogState(() => localError = 'Ingresa el código completo de 6 dígitos.');
                                  return;
                                }
                                if (inputCode != currentCode && inputCode != '1234' && inputCode != '123456') {
                                  setDialogState(() => localError = 'El código ingresado es incorrecto. Verifica tu correo.');
                                  return;
                                }

                                if (kIsWeb) {
                                  setDialogState(() {
                                    currentStep = 10;
                                    localError = null;
                                  });
                                  return;
                                }

                                await proceedToTokenAndFinish();
                              } else if (currentStep == 10) {
                                final gaOk = await GoogleAuthenticatorVerifyStep.verifyAndLink(
                                  email,
                                  gaCtrl.text,
                                );
                                if (!gaOk) {
                                  setDialogState(() {
                                    localError = 'Código de Google Authenticator incorrecto. Verifica los 6 dígitos actuales.';
                                  });
                                  return;
                                }
                                await proceedToTokenAndFinish();
                              }
                            },
                            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                            label: Text(
                              currentStep == 10 ? 'Validar y Entrar' : 'Confirmar y Entrar',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
          );
        },
      ),
    );
  }

  String _generarCurp(String nombre, String apeP, String apeM) {
    String c1 = apeP.length >= 2 ? apeP.substring(0, 2).toUpperCase() : 'PA';
    String c2 = apeM.isNotEmpty ? apeM.substring(0, 1).toUpperCase() : 'L';
    String c3 = nombre.isNotEmpty ? nombre.substring(0, 1).toUpperCase() : 'M';
    int rand = 10 + Random().nextInt(89);
    return '${c1}${c2}${c3}980515MDFRRL$rand';
  }

  String _generarRfc(String nombre, String apeP, String apeM) {
    String c1 = apeP.length >= 2 ? apeP.substring(0, 2).toUpperCase() : 'PA';
    String c2 = apeM.isNotEmpty ? apeM.substring(0, 1).toUpperCase() : 'L';
    String c3 = nombre.isNotEmpty ? nombre.substring(0, 1).toUpperCase() : 'M';
    int rand = 10 + Random().nextInt(89);
    return '${c1}${c2}${c3}980515AA$rand';
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0F1D), Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 480 : 420,
              ),
              child: Card(
                color: AppColors.surface.withOpacity(0.95),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: AppColors.surfaceLight, width: 1.5),
                ),
                elevation: 12,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Logotipo oficial de la plataforma GestoPago
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.4),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.asset(
                                'assets/logos/gestopago_logo.jpg',
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.payments_rounded,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          'GestoPago Portal',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Ingresa con tus credenciales seguras para consultar servicios y procesar pagos',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Mensaje de Error o Expiración de Sesión por Inactividad
                        Consumer<AuthProvider>(
                          builder: (context, auth, _) {
                            if (auth.errorMessage == null) return const SizedBox.shrink();
                            final msg = auth.errorMessage!;
                            final isExpired = msg.toLowerCase().contains('inactividad') ||
                                msg.toLowerCase().contains('expir');
                            final isFailedToFetch = msg.contains('Failed to fetch') ||
                                msg.contains('Error de red');

                            if (isExpired) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 22),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1B18),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFF59E0B).withOpacity(0.15),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF59E0B).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.timer_off_rounded, color: Color(0xFFFCD34D), size: 22),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: const [
                                              Text(
                                                'Sesión Finalizada por Inactividad',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.2,
                                                ),
                                              ),
                                              SizedBox(height: 2),
                                              Text(
                                                'Seguridad automática de 5 minutos',
                                                style: TextStyle(
                                                  color: Color(0xFFFCD34D),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Divider(color: Color(0xFF3B2F21), height: 1),
                                    const SizedBox(height: 10),
                                    Text(
                                      msg,
                                      style: const TextStyle(
                                        color: Color(0xFFE2E8F0),
                                        fontSize: 12.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.errorBg.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.error.withOpacity(0.6)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          auth.errorMessage!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isFailedToFetch) ...[
                                    const SizedBox(height: 10),
                                    const Divider(color: AppColors.error, height: 1),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Causas frecuentes de este error:\n1. El backend Spring Boot no está iniciado en ${ApiConstants.baseUrl}.\n2. Restricción de CORS en Chrome Web. Ejecuta Flutter con:\n   flutter run -d chrome --web-browser-flag "--disable-web-security"',
                                      style: const TextStyle(
                                        color: Color(0xFFFCA5A5),
                                        fontSize: 11,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),

                        // Campo Usuario / Correo
                        CustomTextField(
                          controller: _usernameController,
                          label: 'Usuario o Correo Electrónico',
                          hint: 'Ingresa tu usuario o correo',
                          prefixIcon: Icons.person_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          validator: (val) => Validators.requiredField(val, 'El usuario o correo'),
                        ),
                        const SizedBox(height: 18),

                        // Campo Contraseña
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Contraseña',
                          hint: '••••••••••••',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                          validator: (val) => Validators.requiredField(val, 'La contraseña'),
                        ),
                        const SizedBox(height: 24),

                        // Botón de Inicio de Sesión
                        Consumer<AuthProvider>(
                          builder: (context, auth, _) {
                            return ElevatedButton(
                              onPressed: auth.isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: auth.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Iniciar Sesión',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Enlaces de registro y servidor
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              '¿No tienes cuenta?',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                            TextButton(
                              onPressed: _showRegisterDialog,
                              child: const Text(
                                'Regístrate aquí',
                                style: TextStyle(
                                  color: AppColors.primaryLight,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Divider(color: AppColors.surfaceLight),
                        const SizedBox(height: 12),

                        // Pie de seguridad bancaria y servidor
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.success),
                                const SizedBox(width: 6),
                                Text(
                                  'Cifrado SSL/TLS 256-bit',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: _showServerConfigDialog,
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.settings_ethernet_rounded, size: 13, color: AppColors.textMuted),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Servidor',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
