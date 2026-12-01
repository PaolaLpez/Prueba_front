import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/qr_code_widget.dart';
import '../../data/services/google_authenticator_service.dart';

/// Panel reutilizable de verificación de Google Authenticator (Solo Web).
/// Permite vincular mediante código QR la primera vez y validar códigos TOTP de 6 dígitos.
class GoogleAuthenticatorVerifyStep extends StatefulWidget {
  final String email;
  final TextEditingController controller;
  final String? errorText;
  final VoidCallback? onSubmit;

  const GoogleAuthenticatorVerifyStep({
    super.key,
    required this.email,
    required this.controller,
    this.errorText,
    this.onSubmit,
  });

  /// Valida el código TOTP ingresado para [email] y marca el autenticador como vinculado si es válido
  static Future<bool> verifyAndLink(String email, String code) async {
    final secret = await GoogleAuthenticatorService.getOrCreateSecret(email);
    final isValid = GoogleAuthenticatorService.verifyCode(secret, code);
    if (isValid) {
      await GoogleAuthenticatorService.setLinked(email, true);
    }
    return isValid;
  }

  @override
  State<GoogleAuthenticatorVerifyStep> createState() => _GoogleAuthenticatorVerifyStepState();
}

class _GoogleAuthenticatorVerifyStepState extends State<GoogleAuthenticatorVerifyStep> {
  String? _secret;
  bool _isLinked = false;
  bool _showQrPanel = false;
  bool _isLoading = true;
  int _secondsLeft = GoogleAuthenticatorService.secondsRemaining();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _secondsLeft = GoogleAuthenticatorService.secondsRemaining();
        });
      }
    });
  }

  Future<void> _loadState() async {
    final secret = await GoogleAuthenticatorService.getOrCreateSecret(widget.email);
    final linked = await GoogleAuthenticatorService.isLinked(widget.email);
    if (mounted) {
      setState(() {
        _secret = secret;
        _isLinked = linked;
        _showQrPanel = !linked; // Si no está vinculado, mostrar el QR automáticamente
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatSecretGroups(String secret) {
    final buffer = StringBuffer();
    for (int i = 0; i < secret.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(secret[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _secret == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF38BDF8)),
        ),
      );
    }

    final uri = GoogleAuthenticatorService.buildOtpAuthUri(
      email: widget.email,
      secret: _secret!,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Banner de estado Google Authenticator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0F253E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF38BDF8), size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Google Authenticator (Web)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      _isLinked
                          ? 'Dispositivo vinculado • Verificación TOTP'
                          : 'Primera vinculación • Escanea el QR',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: _isLinked ? const Color(0xFF34D399) : const Color(0xFFBAE6FD),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: _secondsLeft <= 5
                      ? const Color(0xFFEF4444).withOpacity(0.2)
                      : const Color(0xFF0284C7).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${_secondsLeft}s',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                    color: _secondsLeft <= 5 ? const Color(0xFFFCA5A5) : const Color(0xFF38BDF8),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        if (widget.errorText != null)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFF450A0A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEF4444)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: Color(0xFFF87171), size: 15),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.errorText!,
                    style: const TextStyle(color: Color(0xFFFECACA), fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

        if (_showQrPanel) ...[
          Text(
            _isLinked
                ? 'Escanea este código QR si cambiaste de teléfono o deseas volver a agregar la cuenta:'
                : '1. Abre Google Authenticator en tu celular y escanea este código QR:',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
          ),
          const SizedBox(height: 10),
          Center(
            child: QrCodeWidget(
              data: uri,
              size: 168,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1726),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clave secreta manual:',
                        style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 2),
                      SelectableText(
                        _formatSecretGroups(_secret!),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFBAE6FD),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Copiar clave',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _secret!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Clave secreta copiada al portapapeles'),
                        duration: Duration(seconds: 2),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17, color: Color(0xFF38BDF8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '2. Ingresa el código de 6 dígitos que aparece en Google Authenticator:',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
          ),
        ] else ...[
          Text(
            'Ingresa el código dinámico de 6 dígitos de tu app Google Authenticator para ${widget.email}:',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
          ),
        ],
        const SizedBox(height: 10),

        TextFormField(
          controller: widget.controller,
          keyboardType: TextInputType.number,
          maxLength: 6,
          autofocus: true,
          onFieldSubmitted: (_) => widget.onSubmit?.call(),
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
            hintStyle: TextStyle(
              fontSize: 20,
              letterSpacing: 6,
              color: Colors.white.withOpacity(0.28),
            ),
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            filled: true,
            fillColor: const Color(0xFF131F33),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.14)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.14)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 6),

        // Barra de tiempo restante TOTP (30s)
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _secondsLeft / GoogleAuthenticatorService.periodSeconds,
            minHeight: 3.5,
            backgroundColor: const Color(0xFF131F33),
            valueColor: AlwaysStoppedAnimation<Color>(
              _secondsLeft <= 5 ? const Color(0xFFEF4444) : const Color(0xFF38BDF8),
            ),
          ),
        ),

        if (_isLinked) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _showQrPanel = !_showQrPanel),
              icon: Icon(
                _showQrPanel ? Icons.visibility_off_rounded : Icons.qr_code_2_rounded,
                size: 14,
                color: const Color(0xFF38BDF8),
              ),
              label: Text(
                _showQrPanel ? 'Ocultar QR' : '¿Cambiaste de teléfono? Ver QR',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF38BDF8), fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Abre un diálogo de configuración y prueba de Google Authenticator desde Perfil (Solo Web)
Future<void> showGoogleAuthenticatorSetupDialog(
  BuildContext context, {
  required String email,
  VoidCallback? onStatusChanged,
}) async {
  if (!kIsWeb) return;

  final codeCtrl = TextEditingController();
  String secret = await GoogleAuthenticatorService.getOrCreateSecret(email);
  bool isLinked = await GoogleAuthenticatorService.isLinked(email);
  String? errorMsg;
  String? successMsg;

  if (!context.mounted) return;

  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (dialogCtx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final uri = GoogleAuthenticatorService.buildOtpAuthUri(
          email: email,
          secret: secret,
        );

        return AlertDialog(
          backgroundColor: const Color(0xFF10192A),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: const Color(0xFF38BDF8).withOpacity(0.35), width: 1.4),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.qr_code_2_rounded, color: Color(0xFF38BDF8), size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Google Authenticator (Web)',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    Text(
                      isLinked ? 'Estado: Vinculado ✓' : 'Estado: Pendiente de vincular',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isLinked ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 390,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Escanea este código QR desde la aplicación Google Authenticator en tu teléfono para vincular tu cuenta web:',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8), height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: QrCodeWidget(data: uri, size: 185),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1726),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Clave manual (Base32):', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                              const SizedBox(height: 2),
                              SelectableText(
                                secret,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFBAE6FD),
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copiar clave',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: secret));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Clave copiada al portapapeles'),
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
                  const SizedBox(height: 14),

                  if (errorMsg != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: const Color(0xFF450A0A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFEF4444)),
                      ),
                      child: Text(
                        errorMsg!,
                        style: const TextStyle(color: Color(0xFFFECACA), fontSize: 11.5),
                      ),
                    ),

                  if (successMsg != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: const Color(0xFF064E3B),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF10B981)),
                      ),
                      child: Text(
                        successMsg!,
                        style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ),

                  TextFormField(
                    controller: codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      color: Colors.white,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: 'Código de prueba (6 dígitos)',
                      hintText: '000000',
                      counterText: '',
                      filled: true,
                      fillColor: const Color(0xFF131F33),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 6),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final newSecret = await GoogleAuthenticatorService.regenerateSecret(email);
                        setDialogState(() {
                          secret = newSecret;
                          isLinked = false;
                          errorMsg = null;
                          successMsg = 'Nueva clave generada. Escanea el nuevo código QR.';
                          codeCtrl.clear();
                        });
                        onStatusChanged?.call();
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 15, color: Color(0xFFFBBF24)),
                      label: const Text(
                        'Generar nueva clave QR',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFFFBBF24)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cerrar', style: TextStyle(color: Color(0xFF94A3B8))),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final ok = GoogleAuthenticatorService.verifyCode(secret, codeCtrl.text);
                if (!ok) {
                  setDialogState(() {
                    errorMsg = 'Código incorrecto. Verifica los 6 dígitos actuales de Google Authenticator.';
                    successMsg = null;
                  });
                  return;
                }
                await GoogleAuthenticatorService.setLinked(email, true);
                setDialogState(() {
                  isLinked = true;
                  errorMsg = null;
                  successMsg = '¡Google Authenticator vinculado y verificado correctamente!';
                });
                onStatusChanged?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.verified_user_rounded, size: 16),
              label: const Text('Verificar y Vincular'),
            ),
          ],
        );
      },
    ),
  );
  codeCtrl.dispose();
}
