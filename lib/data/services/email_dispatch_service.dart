import 'dart:convert';
import 'package:http/http.dart' as http;

/// Servicio de despacho directo de correos transaccionales 2FA y comprobantes
class EmailDispatchService {
  static const String serviceId = 'service_4zael1q';
  static const String templateId = 'template_yh10hxp';
  static const String publicKey = 'ZjPucxuAvvaAsyfFi';

  /// Despacha correo de felicitaciones por nuevo registro y código de confirmación de cuenta
  static Future<bool> sendRegistrationWelcomeEmail({
    required String toEmail,
    required String toName,
    required String code,
  }) async {
    if (toEmail.trim().isEmpty || code.trim().isEmpty) return false;

    final nameClean = toName.trim().isNotEmpty ? toName.trim() : 'Usuario';
    final subject = '¡Felicidades! Ahora estás registrado en la aplicación de GestoPago';

    final html = '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>¡Felicidades por tu registro en GestoPago!</title>
</head>
<body style="margin:0; padding:0; background-color:#f1f5f9; font-family:-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color:#1e293b;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#f1f5f9; padding:30px 15px;">
    <tr>
      <td align="center">
        <table width="100%" style="max-width:540px; background:#ffffff; border-radius:16px; overflow:hidden; box-shadow:0 10px 25px -5px rgba(0,0,0,0.06), 0 8px 10px -6px rgba(0,0,0,0.04); border:1px solid #e2e8f0;">
          <!-- Encabezado con degradado bancario -->
          <tr>
            <td style="background:linear-gradient(135deg, #0284c7 0%, #0369a1 100%); border-top:4px solid #38bdf8; padding:32px 24px; text-align:center; color:#ffffff;">
              <div style="display:inline-block; width:52px; height:52px; line-height:52px; background:rgba(255, 255, 255, 0.2); border:1px solid rgba(255, 255, 255, 0.4); border-radius:50%; font-size:26px; margin-bottom:12px;">
                🎉
              </div>
              <h1 style="margin:0; font-size:22px; font-weight:800; letter-spacing:0.5px; color:#ffffff;">¡Bienvenido a GestoPago!</h1>
              <p style="margin:6px 0 0; font-size:12px; font-weight:700; color:#e0f2fe; letter-spacing:1px; text-transform:uppercase;">Activación Segura de Cuenta Digital</p>
            </td>
          </tr>

          <!-- Cuerpo principal -->
          <tr>
            <td style="padding:32px 28px;">
              <h2 style="font-size:18px; font-weight:700; margin:0 0 14px; color:#0f172a;">¡Felicidades, $nameClean! 👏</h2>
              <p style="font-size:14px; line-height:1.6; color:#475569; margin:0 0 18px;">
                Felicidades, ahora estás registrado en la aplicación de <strong>GestoPago</strong>. Tu cuenta digital ha sido creada con éxito.
              </p>
              <p style="font-size:14px; line-height:1.6; color:#475569; margin:0 0 22px;">
                Para mayor seguridad y activar tu cuenta de inmediato, ingresa el siguiente <strong>código de confirmación</strong> en tu pantalla:
              </p>

              <!-- Tarjeta destacada con el código de activación -->
              <div style="background:#f0f9ff; border:2px dashed #0284c7; border-radius:14px; padding:22px 16px; text-align:center; margin:24px 0;">
                <div style="font-size:11px; font-weight:700; color:#0369a1; letter-spacing:1.5px; text-transform:uppercase; margin-bottom:8px;">
                  CÓDIGO DE ACTIVACIÓN Y CONFIRMACIÓN
                </div>
                <div style="font-size:38px; font-weight:800; letter-spacing:10px; color:#0f172a; font-family:'Consolas', 'Courier New', Courier, monospace; margin:8px 0 10px 10px;">
                  $code
                </div>
                <div style="display:inline-block; background:#dcfce7; color:#15803d; font-size:11.5px; font-weight:700; padding:4px 14px; border-radius:20px;">
                  ✓ Uso Único • Válido por 10 minutos
                </div>
              </div>

              <!-- Ficha de detalles del nuevo usuario -->
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; margin:22px 0; font-size:13px;">
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600;">Titular Registrado:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#0f172a;">$nameClean</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Correo / Usuario:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:600; color:#0f172a; border-top:1px solid #e2e8f0;">$toEmail</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Estado de la Cuenta:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#0284c7; border-top:1px solid #e2e8f0;">Confirmación Pendiente ⏱️</td>
                </tr>
              </table>

              <!-- Aviso de seguridad -->
              <div style="background:#fffbeb; border-left:4px solid #f59e0b; padding:12px 14px; border-radius:0 8px 8px 0; font-size:12px; color:#92400e; line-height:1.5; margin-top:24px;">
                <strong>🛡️ Mayor Seguridad:</strong> Este paso de confirmación garantiza que solo tú tienes acceso a tu correo registrado y protege tus operaciones financieras.
              </div>
            </td>
          </tr>

          <!-- Pie de página institucional -->
          <tr>
            <td style="background:#f8fafc; padding:18px 24px; text-align:center; font-size:11.5px; color:#94a3b8; border-top:1px solid #e2e8f0; line-height:1.5;">
              <strong>GestoPago México S.A. de C.V.</strong> • Portal Transaccional de Servicios<br>
              Notificación automática oficial. No responder a este mensaje.
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';

    return _sendEmail(
      toEmail: toEmail.trim(),
      toName: nameClean,
      subject: subject,
      message: html,
      code: code,
      amount: '',
      reference: 'ACTIVACION-REGISTRO',
    );
  }

  /// Despacha código 2FA exclusivo para Inicio de Sesión y Verificación de Identidad con diseño profesional HTML
  static Future<bool> sendLogin2FAEmail({
    required String toEmail,
    required String toName,
    required String code,
  }) async {
    if (toEmail.trim().isEmpty || code.trim().isEmpty) return false;

    final nameClean = toName.trim().isNotEmpty ? toName.trim() : 'Paola López';
    final subject = 'Código de Seguridad - Verificación de Inicio de Sesión';

    final html = '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Verificación de Inicio de Sesión</title>
</head>
<body style="margin:0; padding:0; background-color:#f1f5f9; font-family:-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color:#1e293b;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#f1f5f9; padding:30px 15px;">
    <tr>
      <td align="center">
        <table width="100%" style="max-width:540px; background:#ffffff; border-radius:16px; overflow:hidden; box-shadow:0 10px 25px -5px rgba(0,0,0,0.06), 0 8px 10px -6px rgba(0,0,0,0.04); border:1px solid #e2e8f0;">
          <!-- Encabezado con degradado bancario -->
          <tr>
            <td style="background:linear-gradient(135deg, #0f172a 0%, #1e293b 100%); border-top:4px solid #0ea5e9; padding:28px 24px; text-align:center; color:#ffffff;">
              <div style="display:inline-block; width:44px; height:44px; line-height:44px; background:rgba(14, 165, 233, 0.18); border:1px solid rgba(14, 165, 233, 0.4); border-radius:50%; font-size:22px; margin-bottom:10px;">
                🛡️
              </div>
              <h1 style="margin:0; font-size:20px; font-weight:800; letter-spacing:1px; color:#ffffff;">GESTOPAGO</h1>
              <p style="margin:5px 0 0; font-size:11px; font-weight:700; color:#38bdf8; letter-spacing:1.5px; text-transform:uppercase;">Portal Transaccional • Seguridad 2FA</p>
            </td>
          </tr>

          <!-- Cuerpo principal -->
          <tr>
            <td style="padding:32px 28px;">
              <h2 style="font-size:18px; font-weight:700; margin:0 0 14px; color:#0f172a;">Hola, $nameClean 👋</h2>
              <p style="font-size:14px; line-height:1.6; color:#475569; margin:0 0 22px;">
                Has solicitado iniciar sesión en tu cuenta. Para verificar tu identidad y proteger tu información, ingresa el siguiente código de seguridad en tu pantalla de acceso:
              </p>

              <!-- Tarjeta destacada con el código OTP -->
              <div style="background:#f8fafc; border:2px dashed #0284c7; border-radius:14px; padding:22px 16px; text-align:center; margin:24px 0;">
                <div style="font-size:11px; font-weight:700; color:#0284c7; letter-spacing:1.5px; text-transform:uppercase; margin-bottom:8px;">
                  CÓDIGO DE VERIFICACIÓN SEGURO
                </div>
                <div style="font-size:38px; font-weight:800; letter-spacing:10px; color:#0f172a; font-family:'Consolas', 'Courier New', Courier, monospace; margin:8px 0 10px 10px;">
                  $code
                </div>
                <div style="display:inline-block; background:#fee2e2; color:#b91c1c; font-size:11.5px; font-weight:700; padding:4px 14px; border-radius:20px;">
                  ⏱️ Válido por 5 minutos
                </div>
              </div>

              <!-- Ficha de detalles del intento de acceso -->
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; margin:22px 0; font-size:13px;">
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600;">Operación:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#0f172a;">Inicio de Sesión Seguro</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Usuario / Correo:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:600; color:#0f172a; border-top:1px solid #e2e8f0;">$toEmail</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Seguridad:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#16a34a; border-top:1px solid #e2e8f0;">Cifrado Bancario SSL/TLS ✓</td>
                </tr>
              </table>

              <!-- Aviso de seguridad -->
              <div style="background:#fffbeb; border-left:4px solid #f59e0b; padding:12px 14px; border-radius:0 8px 8px 0; font-size:12px; color:#92400e; line-height:1.5; margin-top:24px;">
                <strong>🛡️ Aviso de Protección:</strong> Por tu seguridad, nunca compartas este código con ninguna persona. El equipo de soporte jamás te solicitará tu código por teléfono ni mensajes. Si tú no realizaste esta solicitud, cambia tu contraseña de inmediato.
              </div>
            </td>
          </tr>

          <!-- Pie de página institucional -->
          <tr>
            <td style="background:#f8fafc; padding:18px 24px; text-align:center; font-size:11.5px; color:#94a3b8; border-top:1px solid #e2e8f0; line-height:1.5;">
              <strong>GestoPago México S.A. de C.V.</strong> • Soluciones Transaccionales Seguras<br>
              Este correo es una notificación automatizada de seguridad. Por favor, no respondas a este mensaje.
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';

    return _sendEmail(
      toEmail: toEmail.trim(),
      toName: nameClean,
      subject: subject,
      message: html,
      code: code,
      amount: '',
      reference: 'VERIFICACION-ACCESO',
    );
  }

  /// Despacha código 2FA para Autorización de Cambio de Contraseña en Perfil
  static Future<bool> sendPasswordReset2FAEmail({
    required String toEmail,
    required String toName,
    required String code,
  }) async {
    if (toEmail.trim().isEmpty || code.trim().isEmpty) return false;

    final nameClean = toName.trim().isNotEmpty ? toName.trim() : 'Usuario';
    final subject = 'Código de Verificación 2FA - Cambio de Contraseña GestoPago';

    final html = '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cambio de Contraseña 2FA</title>
</head>
<body style="margin:0; padding:0; background-color:#f1f5f9; font-family:-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color:#1e293b;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#f1f5f9; padding:30px 15px;">
    <tr>
      <td align="center">
        <table width="100%" style="max-width:540px; background:#ffffff; border-radius:16px; overflow:hidden; box-shadow:0 10px 25px -5px rgba(0,0,0,0.06), 0 8px 10px -6px rgba(0,0,0,0.04); border:1px solid #e2e8f0;">
          <!-- Encabezado de Seguridad -->
          <tr>
            <td style="background:linear-gradient(135deg, #0f172a 0%, #1e293b 100%); border-top:4px solid #0284c7; padding:32px 24px; text-align:center; color:#ffffff;">
              <div style="display:inline-block; width:52px; height:52px; line-height:52px; background:rgba(2, 132, 199, 0.2); border:1px solid rgba(56, 189, 248, 0.5); border-radius:50%; font-size:26px; margin-bottom:12px;">
                🔑
              </div>
              <h1 style="margin:0; font-size:22px; font-weight:800; letter-spacing:0.5px; color:#ffffff;">Cambio de Contraseña</h1>
              <p style="margin:6px 0 0; font-size:12px; font-weight:700; color:#38bdf8; letter-spacing:1px; text-transform:uppercase;">Verificación de Seguridad Bancaria 2FA</p>
            </td>
          </tr>

          <!-- Cuerpo principal -->
          <tr>
            <td style="padding:32px 28px;">
              <h2 style="font-size:18px; font-weight:700; margin:0 0 14px; color:#0f172a;">Hola, $nameClean 👋</h2>
              <p style="font-size:14px; line-height:1.6; color:#475569; margin:0 0 18px;">
                Hemos recibido una solicitud para cambiar la contraseña de acceso de tu cuenta <strong>GestoPago</strong>.
              </p>
              <p style="font-size:14px; line-height:1.6; color:#475569; margin:0 0 22px;">
                Para autorizar este cambio y proteger la seguridad de tus fondos, ingresa el siguiente <strong>código de seguridad de 6 dígitos</strong>:
              </p>

              <!-- Tarjeta destacada con el código OTP -->
              <div style="background:#f0f9ff; border:2px dashed #0284c7; border-radius:14px; padding:22px 16px; text-align:center; margin:24px 0;">
                <div style="font-size:11px; font-weight:700; color:#0369a1; letter-spacing:1.5px; text-transform:uppercase; margin-bottom:8px;">
                  CÓDIGO DE AUTORIZACIÓN 2FA
                </div>
                <div style="font-size:38px; font-weight:800; letter-spacing:10px; color:#0f172a; font-family:'Consolas', 'Courier New', Courier, monospace; margin:8px 0 10px 10px;">
                  $code
                </div>
                <div style="display:inline-block; background:#e0f2fe; color:#0369a1; font-size:11.5px; font-weight:700; padding:4px 14px; border-radius:20px;">
                  ⏱️ Válido por 10 minutos • Uso Único
                </div>
              </div>

              <!-- Ficha de detalles -->
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; margin:22px 0; font-size:13px;">
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600;">Operación:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#0f172a;">Actualización de Contraseña</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Cuenta / Usuario:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:600; color:#0f172a; border-top:1px solid #e2e8f0;">$toEmail</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Seguridad:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#16a34a; border-top:1px solid #e2e8f0;">Protección OTP Verificada ✓</td>
                </tr>
              </table>

              <!-- Aviso de seguridad -->
              <div style="background:#fffbeb; border-left:4px solid #f59e0b; padding:12px 14px; border-radius:0 8px 8px 0; font-size:12px; color:#92400e; line-height:1.5; margin-top:24px;">
                <strong>🛡️ Aviso Importante:</strong> Si tú no solicitaste este cambio de contraseña, ignora este mensaje. Nadie puede modificar tu acceso sin este código.
              </div>
            </td>
          </tr>

          <!-- Pie de página institucional -->
          <tr>
            <td style="background:#f8fafc; padding:18px 24px; text-align:center; font-size:11.5px; color:#94a3b8; border-top:1px solid #e2e8f0; line-height:1.5;">
              <strong>GestoPago México S.A. de C.V.</strong> • Soluciones Transaccionales Seguras<br>
              Notificación automática oficial. No responder a este mensaje.
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';

    return _sendEmail(
      toEmail: toEmail.trim(),
      toName: nameClean,
      subject: subject,
      message: html,
      code: code,
      amount: '',
      reference: 'CAMBIO-PASSWORD',
    );
  }

  /// Despacha código 2FA para Autorización de Pago de Servicios con diseño profesional HTML
  static Future<bool> sendPayment2FAEmail({
    required String toEmail,
    required String toName,
    required String code,
    required double amount,
    required String reference,
    String? productName,
  }) async {
    if (toEmail.trim().isEmpty || code.trim().isEmpty) return false;

    final nameClean = toName.trim().isNotEmpty ? toName.trim() : 'Paola López';
    final subject = 'Código de Autorización 2FA - Pago de Servicio ($reference)';
    final serviceTitle = productName ?? 'Servicio GestoPago';

    final html = '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Autorización de Pago 2FA</title>
</head>
<body style="margin:0; padding:0; background-color:#f1f5f9; font-family:-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color:#1e293b;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#f1f5f9; padding:30px 15px;">
    <tr>
      <td align="center">
        <table width="100%" style="max-width:540px; background:#ffffff; border-radius:16px; overflow:hidden; box-shadow:0 10px 25px -5px rgba(0,0,0,0.06), 0 8px 10px -6px rgba(0,0,0,0.04); border:1px solid #e2e8f0;">
          <!-- Encabezado con degradado bancario -->
          <tr>
            <td style="background:linear-gradient(135deg, #1e3a8a 0%, #2563eb 100%); border-top:4px solid #38bdf8; padding:28px 24px; text-align:center; color:#ffffff;">
              <div style="display:inline-block; width:44px; height:44px; line-height:44px; background:rgba(255, 255, 255, 0.2); border:1px solid rgba(255, 255, 255, 0.35); border-radius:50%; font-size:22px; margin-bottom:10px;">
                💳
              </div>
              <h1 style="margin:0; font-size:20px; font-weight:800; letter-spacing:1px; color:#ffffff;">AUTORIZACIÓN DE PAGO</h1>
              <p style="margin:5px 0 0; font-size:11px; font-weight:700; color:#bae6fd; letter-spacing:1.5px; text-transform:uppercase;">GestoPago • Transacción Segura 2FA</p>
            </td>
          </tr>

          <!-- Cuerpo principal -->
          <tr>
            <td style="padding:32px 28px;">
              <h2 style="font-size:18px; font-weight:700; margin:0 0 14px; color:#0f172a;">Hola, $nameClean 👋</h2>
              <p style="font-size:14px; line-height:1.6; color:#475569; margin:0 0 20px;">
                Has solicitado realizar el pago de un servicio desde tu cuenta. Para autorizar la transacción e iniciar el procesamiento bancario, ingresa el siguiente código 2FA:
              </p>

              <!-- Resumen de la operación a pagar -->
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; margin:18px 0; font-size:13.5px;">
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600;">Servicio:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#0f172a;">$serviceTitle</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Referencia:</td>
                  <td style="padding:11px 14px; text-align:right; font-family:monospace; font-weight:700; color:#0f172a; border-top:1px solid #e2e8f0;">$reference</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; font-weight:600; border-top:1px solid #e2e8f0;">Importe a Debitar:</td>
                  <td style="padding:11px 14px; text-align:right; font-size:16px; font-weight:800; color:#0284c7; border-top:1px solid #e2e8f0;">\$${amount.toStringAsFixed(2)} MXN</td>
                </tr>
              </table>

              <!-- Tarjeta destacada con el código OTP -->
              <div style="background:#f0fdf4; border:2px dashed #16a34a; border-radius:14px; padding:22px 16px; text-align:center; margin:24px 0;">
                <div style="font-size:11px; font-weight:700; color:#15803d; letter-spacing:1.5px; text-transform:uppercase; margin-bottom:8px;">
                  CÓDIGO DE AUTORIZACIÓN TRANSACCIONAL
                </div>
                <div style="font-size:38px; font-weight:800; letter-spacing:10px; color:#0f172a; font-family:'Consolas', 'Courier New', Courier, monospace; margin:8px 0 10px 10px;">
                  $code
                </div>
                <div style="display:inline-block; background:#fee2e2; color:#b91c1c; font-size:11.5px; font-weight:700; padding:4px 14px; border-radius:20px;">
                  ⏱️ Válido por 5 minutos
                </div>
              </div>

              <!-- Aviso de seguridad -->
              <div style="background:#fffbeb; border-left:4px solid #f59e0b; padding:12px 14px; border-radius:0 8px 8px 0; font-size:12px; color:#92400e; line-height:1.5; margin-top:20px;">
                <strong>⚠️ Información Importante:</strong> Este código autoriza el débito inmediato en tu saldo. Si no reconoces esta operación, no ingreses el código y contáctanos de inmediato.
              </div>
            </td>
          </tr>

          <!-- Pie de página -->
          <tr>
            <td style="background:#f8fafc; padding:18px 24px; text-align:center; font-size:11.5px; color:#94a3b8; border-top:1px solid #e2e8f0; line-height:1.5;">
              <strong>GestoPago México S.A. de C.V.</strong> • Pasarela de Pagos Seguros<br>
              Este correo es una notificación automatizada. Por favor, no respondas a este mensaje.
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';

    return _sendEmail(
      toEmail: toEmail.trim(),
      toName: nameClean,
      subject: subject,
      message: html,
      code: code,
      amount: '\$${amount.toStringAsFixed(2)}',
      reference: reference,
    );
  }

  /// Método genérico de retrocompatibilidad
  static Future<bool> send2FAEmail({
    required String toEmail,
    required String toName,
    required String code,
    required double amount,
    required String reference,
  }) async {
    if (reference == 'LOGIN-2FA' || reference == 'ACCESO-2FA' || reference.contains('SESION')) {
      return sendLogin2FAEmail(toEmail: toEmail, toName: toName, code: code);
    }
    return sendPayment2FAEmail(
      toEmail: toEmail,
      toName: toName,
      code: code,
      amount: amount,
      reference: reference,
    );
  }

  /// Despacha el comprobante de compra (exitosa o rechazada) al correo con diseño de ticket oficial
  static Future<bool> sendReceiptEmail({
    required String toEmail,
    required String toName,
    required String reference,
    required double amount,
    required String productName,
    required String accountNumber,
    required String transactionId,
    String? folio,
    String? autorizacion,
    Map<String, dynamic>? ticketMap,
    bool isRejected = false,
    String? rejectionReason,
    String? leyenda,
  }) async {
    if (toEmail.trim().isEmpty) return false;

    final nameClean = toName.trim().isNotEmpty ? toName.trim() : 'Paola López';
    final String effectiveLeyenda = (leyenda != null && leyenda.trim().isNotEmpty)
        ? leyenda.trim()
        : 'Para cualquier duda, aclaración o reclamo sobre su servicio $productName, comuníquese directamente al centro de atención a clientes del proveedor o al soporte oficial de GestoPago al 800-GESTOPAGO.';

    // 1. Limpieza y formateo de Folio y Autorización
    String numAuth = isRejected ? 'NO AUTORIZADA' : 'AUTH-${transactionId.replaceAll(RegExp(r'\D'), '').padLeft(6, '0')}';
    if (!isRejected && autorizacion != null && autorizacion.trim().isNotEmpty) {
      final raw = autorizacion.trim();
      if (raw.contains('Por el momento') || raw.contains('carrier') || raw.startsWith('-')) {
        final match = RegExp(r'^(-?\d+)').firstMatch(raw);
        if (match != null) {
          numAuth = 'AUTH-${match.group(1)!.replaceAll('-', '')}';
        } else {
          numAuth = 'AUTH-APROBADA';
        }
      } else {
        numAuth = raw;
      }
    }

    final numVerif = (folio != null && folio.trim().isNotEmpty && !folio.contains('NO EMITIDO'))
        ? folio.trim()
        : (transactionId.isNotEmpty && !transactionId.contains('NO EMITIDO')
            ? transactionId
            : 'GP-${DateTime.now().millisecondsSinceEpoch.toString().substring(3)}');

    final amountStr = '\$${amount.toStringAsFixed(2)} MXN';
    final now = DateTime.now();
    final fechaHora = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} hrs';
    final subject = isRejected
        ? 'Notificación de Transacción Rechazada - $productName (Folio: $numVerif)'
        : 'Comprobante Oficial de Pago - $productName (Ref: $reference)';

    // 2. Tirilla / Ticket en Texto Plano Oficial
    final textTicket = isRejected ? '''
==================================================
           GESTOPAGO SERVICIOS DIGITALES          
         COMPROBANTE DE PAGO NO APLICADO          
==================================================
STATUS:              -1 (RECHAZADA / FALLIDA)
ESTATUS:             RECHAZADA POR GESTOPAGO ✕
MOTIVO DE RECHAZO:   ${rejectionReason ?? 'Operación no autorizada por el proveedor'}
FOLIO / VERIFICACIÓN: $numVerif
NÚMERO AUTORIZACIÓN:  $numAuth
SERVICIO:            $productName
REFERENCIA:          $reference
CUENTA DE DÉBITO:    $accountNumber
IMPORTE SOLICITADO:  $amountStr
SALDO REINTEGRADO:   $amountStr (Sin cargo a tu cuenta)
FECHA Y HORA:        $fechaHora
ID TRANSACCIÓN:      $transactionId
CANAL:               GestoPago Transaccional Seguro
==================================================
Estimado(a) $nameClean: Tu saldo no fue afectado y se encuentra disponible en tu cuenta.
==================================================''' : '''
==================================================
           GESTOPAGO SERVICIOS DIGITALES          
            COMPROBANTE OFICIAL DE PAGO           
==================================================
ESTATUS:             APROBADA Y APLICADA ✓
FOLIO / VERIFICACIÓN: $numVerif
NÚMERO AUTORIZACIÓN:  $numAuth
SERVICIO PAGADO:     $productName
REFERENCIA:          $reference
CUENTA DE DÉBITO:    $accountNumber
IMPORTE TOTAL:       $amountStr
FECHA Y HORA:        $fechaHora
ID TRANSACCIÓN:      $transactionId
CANAL:               GestoPago Transaccional Seguro
==================================================
¡Gracias por tu pago, $nameClean!
Guarda este comprobante como respaldo oficial.
==================================================''';

    // 3. Comprobante / Ticket Oficial en HTML Moderno y Responsivo
    final headerGradient = isRejected
        ? 'linear-gradient(135deg, #b91c1c 0%, #7f1d1d 100%)'
        : 'linear-gradient(135deg, #059669 0%, #0284c7 100%)';
    final headerBorder = isRejected ? '#ef4444' : '#34d399';
    final headerIcon = isRejected ? '✕' : '✓';
    final headerTitle = isRejected ? '¡TRANSACCIÓN RECHAZADA!' : '¡PAGO EXITOSO!';
    final headerSubtitle = isRejected
        ? 'STATUS: -1 (RECHAZADA / FALLIDA) • GESTOPAGO'
        : 'Comprobante Digital Oficial • GestoPago';

    final parrafoIntro = isRejected
        ? 'Tu transacción fue rechazada por la pasarela <strong style="color:#38bdf8;">GestoPago</strong>. Tu saldo se encuentra seguro y <strong style="color:#34d399;">no se realizó ningún cobro a tu cuenta</strong>.'
        : 'Tu transacción ha sido confirmada y aplicada exitosamente a través de la pasarela <strong style="color:#38bdf8;">GestoPago</strong>. A continuación encontrarás el desglose oficial de tu operación:';

    final statusCell = isRejected
        ? '<td style="padding:11px 16px; text-align:right; font-weight:800; color:#ef4444;"><span style="background:rgba(239, 68, 68, 0.25); border:1px solid #ef4444; padding:3px 8px; border-radius:6px; font-size:12px; margin-right:6px; color:#ffffff;">-1</span> RECHAZADA / FALLIDA ✕</td>'
        : '<td style="padding:11px 16px; text-align:right; font-weight:800; color:#10b981;"><span style="background:rgba(16, 185, 129, 0.25); border:1px solid #10b981; padding:3px 8px; border-radius:6px; font-size:12px; margin-right:6px; color:#ffffff;">00</span> APROBADA Y APLICADA ✓</td>';

    final motivoCardHtml = isRejected ? '''
              <div style="background:#450a0a; border:1px solid #dc2626; border-radius:12px; padding:14px 16px; margin:14px 0; color:#fecaca; font-size:12.5px; line-height:1.45;">
                <div style="color:#ffffff; font-weight:800; font-size:13.5px; margin-bottom:6px;">
                  ⚠️ STATUS: -1 (RECHAZADA / FALLIDA)
                </div>
                <div><strong style="color:#ffffff;">Motivo:</strong> ${rejectionReason ?? 'Transacción Rechazada: Por el momento el carrier no responde, favor de intentar mas tarde.'}</div>
                <div style="margin-top:6px; color:#86efac; font-size:11.5px;">✓ Tu saldo ha sido protegido y no se aplicó ningún cobro a tu cuenta bancaria.</div>
              </div>
''' : '';

    final totalBg = isRejected ? '#3f1313' : '#064e3b';
    final totalBorder = isRejected ? '#991b1b' : '#059669';
    final totalLabel = isRejected ? 'Importe Solicitado:' : 'Monto Total Pagado:';
    final totalSubtext = isRejected ? ' <span style="font-size:11.5px; color:#fca5a5;">(Sin cargo)</span>' : '';

    final html = '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$headerTitle</title>
</head>
<body style="margin:0; padding:0; background-color:#0b1329; font-family:-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color:#f8fafc;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#0b1329; padding:32px 15px;">
    <tr>
      <td align="center">
        <table width="100%" style="max-width:540px; background:#131f37; border-radius:20px; overflow:hidden; box-shadow:0 20px 40px -15px rgba(0,0,0,0.6); border:1px solid #1e3a5f;">
          <!-- Encabezado -->
          <tr>
            <td style="background:$headerGradient; border-top:4px solid $headerBorder; padding:28px 24px; text-align:center; color:#ffffff;">
              <div style="display:inline-block; width:52px; height:52px; line-height:52px; background:rgba(255, 255, 255, 0.2); border:2px solid rgba(255, 255, 255, 0.4); border-radius:50%; font-size:26px; margin-bottom:12px;">
                $headerIcon
              </div>
              <h1 style="margin:0; font-size:22px; font-weight:800; letter-spacing:1px; color:#ffffff;">$headerTitle</h1>
              <p style="margin:6px 0 0; font-size:11px; font-weight:700; color:#d1fae5; letter-spacing:2px; text-transform:uppercase;">$headerSubtitle</p>
            </td>
          </tr>

          <!-- Contenido del ticket -->
          <tr>
            <td style="padding:28px 24px; background:#131f37;">
              <h2 style="font-size:17px; font-weight:700; margin:0 0 8px; color:#f8fafc;">¡Hola, $nameClean! 👋</h2>
              <p style="font-size:13.5px; line-height:1.6; color:#94a3b8; margin:0 0 16px;">
                $parrafoIntro
              </p>

              $motivoCardHtml

              <!-- Ticket Digital Estilo Tarjeta Bancaria -->
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#0f172a; border:1px solid #334155; border-radius:14px; overflow:hidden; margin:16px 0; font-size:13px; color:#f1f5f9;">
                <tr style="background:#1e293b;">
                  <td colspan="2" style="padding:12px 16px; font-size:11px; font-weight:800; color:#38bdf8; letter-spacing:1.5px; text-transform:uppercase; border-bottom:1px solid #334155;">
                    📋 DETALLE DEL COMPROBANTE
                  </td>
                </tr>
                <tr>
                  <td style="padding:11px 16px; color:#94a3b8; font-weight:600;">Estatus del Pago:</td>
                  $statusCell
                </tr>
                <tr>
                  <td style="padding:11px 16px; color:#94a3b8; font-weight:600; border-top:1px solid #1e293b;">Número de Autorización:</td>
                  <td style="padding:11px 16px; text-align:right; font-family:'Courier New', monospace; font-weight:800; color:${isRejected ? '#ef4444' : '#34d399'}; background:rgba(${isRejected ? '239, 68, 68, 0.1' : '16, 185, 129, 0.1'}); border-top:1px solid #1e293b;">$numAuth</td>
                </tr>
                <tr>
                  <td style="padding:11px 16px; color:#94a3b8; font-weight:600; border-top:1px solid #1e293b;">Número de Verificación (Folio):</td>
                  <td style="padding:11px 16px; text-align:right; font-family:'Courier New', monospace; font-weight:700; color:#38bdf8; border-top:1px solid #1e293b;">$numVerif</td>
                </tr>
                <tr>
                  <td style="padding:11px 16px; color:#94a3b8; font-weight:600; border-top:1px solid #1e293b;">Servicio Pagado:</td>
                  <td style="padding:11px 16px; text-align:right; font-weight:700; color:#ffffff; border-top:1px solid #1e293b;">$productName</td>
                </tr>
                <tr>
                  <td style="padding:11px 16px; color:#94a3b8; font-weight:600; border-top:1px solid #1e293b;">Referencia:</td>
                  <td style="padding:11px 16px; text-align:right; font-family:'Courier New', monospace; font-weight:700; color:#ffffff; border-top:1px solid #1e293b;">$reference</td>
                </tr>
                <tr>
                  <td style="padding:11px 16px; color:#94a3b8; font-weight:600; border-top:1px solid #1e293b;">Cuenta Bancaria:</td>
                  <td style="padding:11px 16px; text-align:right; font-family:'Courier New', monospace; font-weight:600; color:#cbd5e1; border-top:1px solid #1e293b;">$accountNumber</td>
                </tr>
                <tr>
                  <td style="padding:11px 16px; color:#94a3b8; font-weight:600; border-top:1px solid #1e293b;">Fecha y Hora:</td>
                  <td style="padding:11px 16px; text-align:right; font-weight:600; color:#cbd5e1; border-top:1px solid #1e293b;">$fechaHora</td>
                </tr>
                <tr style="background:$totalBg;">
                  <td style="padding:14px 16px; color:#e2e8f0; font-weight:700; font-size:14px; border-top:1px solid $totalBorder;">$totalLabel</td>
                  <td style="padding:14px 16px; text-align:right; font-size:18px; font-weight:800; color:#ffffff; border-top:1px solid $totalBorder;">$amountStr$totalSubtext</td>
                </tr>
              </table>

              <!-- Cuadro Oficial de Atención y Reclamaciones GestoPago -->
              <div style="background:#1e1b2e; border:1px solid ${isRejected ? '#b91c1c' : '#7c3aed'}; border-radius:12px; padding:14px 16px; margin:16px 0; font-size:12px; line-height:1.5;">
                <div style="color:${isRejected ? '#fca5a5' : '#c084fc'}; font-weight:800; font-size:12.5px; margin-bottom:6px; letter-spacing:0.5px;">
                  🎧 ${isRejected ? 'ATENCIÓN Y RECLAMACIONES POR RECHAZO' : 'ATENCIÓN Y RECLAMACIONES GESTOPAGO'}
                </div>
                <div style="color:#f1f5f9; font-size:12px;">
                  $effectiveLeyenda
                </div>
              </div>

              <!-- Tirilla Digital de Respaldo -->
              <div style="background:#0f172a; border:1px dashed #334155; border-radius:10px; padding:14px 16px; margin:20px 0 10px; font-family:'Courier New', monospace; font-size:11.5px; color:#94a3b8; line-height:1.5;">
                <div style="text-align:center; color:${isRejected ? '#ef4444' : '#38bdf8'}; font-weight:700; margin-bottom:6px;">--- TIRILLA DIGITAL AUTÓNOMA ---</div>
                <div>STATUS:       ${isRejected ? '-1 (RECHAZADA / FALLIDA)' : '00 (APROBADA)'}</div>
                <div>AUTORIZACIÓN: $numAuth</div>
                <div>FOLIO:        $numVerif</div>
                <div>OPERACIÓN:    ${isRejected ? 'RECHAZADA POR PROVEEDOR GESTOPAGO' : 'APROBADA POR RED TRANSACCIONAL'}</div>
                <div style="margin-top:6px; padding-top:6px; border-top:1px dashed #334155; font-size:11px; color:#94a3b8;">
                  RECLAMACIONES: $effectiveLeyenda
                </div>
                <div style="text-align:center; margin-top:6px; color:#64748b;">**********************************</div>
              </div>

              <p style="font-size:12px; color:#64748b; margin:16px 0 0; text-align:center;">
                📄 Guarda este correo electrónico como comprobante de tu operación.
              </p>
            </td>
          </tr>

          <!-- Pie de página institucional -->
          <tr>
            <td style="background:#0f172a; padding:18px 24px; text-align:center; font-size:11.5px; color:#64748b; border-top:1px solid #1e293b; line-height:1.5;">
              <strong style="color:#94a3b8;">GestoPago México S.A. de C.V.</strong> • Pasarela de Pagos Seguros<br>
              Comprobante digital emitido de forma automática. No responder a este correo.
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';

    return _sendEmail(
      toEmail: toEmail.trim(),
      toName: nameClean,
      subject: subject,
      message: html,
      code: numVerif,
      amount: amountStr,
      reference: reference,
      extraParams: {
        'ticket': textTicket,
        'ticket_text': textTicket,
        'ticket_digital': textTicket,
        'tirilla': textTicket,
        'comprobante': textTicket,
        'comprobante_texto': textTicket,
        'comprobante_digital': textTicket,
        'folio': numVerif,
        'folio_verificacion': numVerif,
        'numero_verificacion': numVerif,
        'verificacion': numVerif,
        'autorizacion': numAuth,
        'numero_autorizacion': numAuth,
        'auth': numAuth,
        'codigo_autorizacion': numAuth,
        'servicio': productName,
        'producto': productName,
        'nombre_producto': productName,
        'cuenta': accountNumber,
        'numero_cuenta': accountNumber,
        'monto': amountStr,
        'importe': amountStr,
        'total': amountStr,
        'monto_total': amountStr,
        'fecha': fechaHora,
        'hora': fechaHora,
        'estado': isRejected ? 'RECHAZADA' : 'APROBADA Y APLICADA',
        'estatus': isRejected ? 'RECHAZADA' : 'EXITOSA',
        'motivo': rejectionReason ?? '',
        'motivo_rechazo': rejectionReason ?? '',
      },
    );
  }

  /// Despacha correo 2FA al Administrador para confirmar una transferencia de fondos
  static Future<bool> sendAdminTransfer2FAEmail({
    required String adminEmail,
    required String adminName,
    required String beneficiaryName,
    required String beneficiaryAccount,
    required double amount,
    required String code,
    String concept = 'Transferencia Administrativa',
  }) async {
    if (adminEmail.trim().isEmpty || code.trim().isEmpty) return false;

    final amountStr = '\$${amount.toStringAsFixed(2)} MXN';
    final subject = 'Autorización de Transferencia de Saldo: $code - GestoPago Admin';

    final html = '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>Autorización de Transferencia Bancaria</title>
</head>
<body style="margin:0; padding:0; background-color:#090e17; font-family:-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; color:#e2e8f0;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#090e17; padding:30px 15px;">
    <tr>
      <td align="center">
        <table width="100%" style="max-width:560px; background:#111c2e; border-radius:18px; overflow:hidden; border:1px solid #1e3a5f; box-shadow:0 12px 30px rgba(0,0,0,0.5);">
          <tr>
            <td style="background:linear-gradient(135deg, #0284c7 0%, #0369a1 100%); padding:28px 24px; text-align:center; color:#ffffff;">
              <div style="font-size:32px; margin-bottom:8px;">🔐</div>
              <h1 style="margin:0; font-size:20px; font-weight:800; letter-spacing:0.5px;">CONFIRMACIÓN 2FA DE TRANSFERENCIA</h1>
              <p style="margin:4px 0 0; font-size:12px; color:#e0f2fe; text-transform:uppercase; letter-spacing:1px; font-weight:700;">Panel de Control Administrativo</p>
            </td>
          </tr>
          <tr>
            <td style="padding:28px 24px;">
              <p style="font-size:14px; line-height:1.6; color:#94a3b8; margin:0 0 16px;">
                Hola, <strong style="color:#ffffff;">$adminName</strong>. Se ha solicitado una transferencia de saldo desde tu cuenta maestra hacia el siguiente usuario:
              </p>
              
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#0a121e; border:1px solid #1e2d42; border-radius:12px; margin-bottom:20px; font-size:13px;">
                <tr>
                  <td style="padding:10px 14px; color:#64748b;">Beneficiario:</td>
                  <td style="padding:10px 14px; text-align:right; font-weight:700; color:#38bdf8;">$beneficiaryName</td>
                </tr>
                <tr>
                  <td style="padding:10px 14px; color:#64748b; border-top:1px solid #1e2d42;">Cuenta Destino:</td>
                  <td style="padding:10px 14px; text-align:right; font-weight:600; color:#e2e8f0; border-top:1px solid #1e2d42;">$beneficiaryAccount</td>
                </tr>
                <tr>
                  <td style="padding:10px 14px; color:#64748b; border-top:1px solid #1e2d42;">Monto a Transferir:</td>
                  <td style="padding:10px 14px; text-align:right; font-weight:800; color:#10b981; font-size:15px; border-top:1px solid #1e2d42;">$amountStr</td>
                </tr>
                <tr>
                  <td style="padding:10px 14px; color:#64748b; border-top:1px solid #1e2d42;">Concepto:</td>
                  <td style="padding:10px 14px; text-align:right; color:#e2e8f0; border-top:1px solid #1e2d42;">$concept</td>
                </tr>
              </table>

              <div style="background:#0e2a47; border:2px dashed #0284c7; border-radius:14px; padding:20px; text-align:center; margin:20px 0;">
                <div style="font-size:11px; font-weight:800; color:#38bdf8; letter-spacing:1.5px; text-transform:uppercase; margin-bottom:6px;">
                  CÓDIGO DE AUTORIZACIÓN (2FA)
                </div>
                <div style="font-size:38px; font-weight:800; letter-spacing:8px; color:#ffffff; font-family:'Courier New', monospace; margin:6px 0;">
                  $code
                </div>
                <div style="display:inline-block; background:#064e3b; color:#34d399; font-size:11px; font-weight:700; padding:3px 12px; border-radius:12px;">
                  Válido durante 5 minutos
                </div>
              </div>

              <div style="background:#451a03; border-left:4px solid #f59e0b; padding:12px; border-radius:0 8px 8px 0; font-size:12px; color:#fde68a; line-height:1.5;">
                <strong>Seguridad:</strong> Si tú no solicitaste esta operación, no proporciones este código a nadie.
              </div>
            </td>
          </tr>
          <tr>
            <td style="background:#0a121e; padding:16px; text-align:center; font-size:11px; color:#64748b; border-top:1px solid #1e2d42;">
              GestoPago México S.A. de C.V. • Sistema de Seguridad Transaccional
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';

    return _sendEmail(
      toEmail: adminEmail.trim(),
      toName: adminName,
      subject: subject,
      message: html,
      code: code,
      amount: amountStr,
      reference: beneficiaryAccount,
      extraParams: {
        'beneficiario': beneficiaryName,
        'cuenta_destino': beneficiaryAccount,
        'concepto': concept,
      },
    );
  }

  /// Despacha correo de notificación al Beneficiario tras recibir una transferencia exitosa
  static Future<bool> sendTransferReceivedEmail({
    required String toEmail,
    required String toName,
    required String fromName,
    required double amount,
    required String toAccount,
    required double newBalance,
    String concept = 'Transferencia Administrativa GestoPago',
  }) async {
    if (toEmail.trim().isEmpty) return false;

    final amountStr = '\$${amount.toStringAsFixed(2)} MXN';
    final newBalStr = '\$${newBalance.toStringAsFixed(2)} MXN';
    final subject = '¡Has recibido una transferencia de $amountStr en GestoPago!';

    final html = '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>Transferencia Recibida</title>
</head>
<body style="margin:0; padding:0; background-color:#090e17; font-family:-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; color:#e2e8f0;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#090e17; padding:30px 15px;">
    <tr>
      <td align="center">
        <table width="100%" style="max-width:560px; background:#111c2e; border-radius:18px; overflow:hidden; border:1px solid #1e3a5f; box-shadow:0 12px 30px rgba(0,0,0,0.5);">
          <tr>
            <td style="background:linear-gradient(135deg, #059669 0%, #047857 100%); padding:28px 24px; text-align:center; color:#ffffff;">
              <div style="font-size:36px; margin-bottom:8px;">💰</div>
              <h1 style="margin:0; font-size:22px; font-weight:800; letter-spacing:0.5px;">¡TRANSFERENCIA RECIBIDA CON ÉXITO!</h1>
              <p style="margin:4px 0 0; font-size:12px; color:#d1fae5; text-transform:uppercase; letter-spacing:1px; font-weight:700;">Acreditación Inmediata a tu Cuenta</p>
            </td>
          </tr>
          <tr>
            <td style="padding:28px 24px;">
              <h2 style="font-size:17px; font-weight:700; color:#ffffff; margin:0 0 12px;">¡Hola, $toName! 👋</h2>
              <p style="font-size:14px; line-height:1.6; color:#94a3b8; margin:0 0 20px;">
                Te notificamos que has recibido una transferencia de saldo a tu cuenta digital en <strong style="color:#ffffff;">GestoPago</strong>. Los fondos se encuentran disponibles inmediatamente.
              </p>

              <!-- Tarjeta de Importe Destacado -->
              <div style="background:#064e3b; border:1px solid #10b981; border-radius:14px; padding:20px; text-align:center; margin-bottom:22px;">
                <div style="font-size:11px; font-weight:700; color:#a7f3d0; letter-spacing:1px; text-transform:uppercase;">MONTO RECIBIDO</div>
                <div style="font-size:36px; font-weight:900; color:#34d399; margin:6px 0;">+$amountStr</div>
                <div style="font-size:12px; color:#d1fae5;">Acreditado a cuenta: <strong>$toAccount</strong></div>
              </div>

              <!-- Detalle de la Operación -->
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#0a121e; border:1px solid #1e2d42; border-radius:12px; margin-bottom:20px; font-size:13px;">
                <tr>
                  <td style="padding:11px 14px; color:#64748b;">Enviado por:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:700; color:#ffffff;">$fromName</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; border-top:1px solid #1e2d42;">Concepto:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:600; color:#38bdf8; border-top:1px solid #1e2d42;">$concept</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; border-top:1px solid #1e2d42;">Fecha y Hora:</td>
                  <td style="padding:11px 14px; text-align:right; color:#94a3b8; border-top:1px solid #1e2d42;">${DateTime.now().toLocal().toString().split('.').first}</td>
                </tr>
                <tr>
                  <td style="padding:11px 14px; color:#64748b; border-top:1px solid #1e2d42;">Nuevo Saldo Disponible:</td>
                  <td style="padding:11px 14px; text-align:right; font-weight:800; color:#10b981; font-size:14px; border-top:1px solid #1e2d42;">$newBalStr</td>
                </tr>
              </table>

              <div style="background:#0c4a6e; border-left:4px solid #38bdf8; padding:12px 14px; border-radius:0 8px 8px 0; font-size:12px; color:#e0f2fe; line-height:1.5;">
                💡 Ya puedes utilizar este saldo para pagar tus servicios favoritos (CFE, Telcel, Agua, etc.) desde la aplicación de GestoPago.
              </div>
            </td>
          </tr>
          <tr>
            <td style="background:#0a121e; padding:16px; text-align:center; font-size:11px; color:#64748b; border-top:1px solid #1e2d42;">
              GestoPago México S.A. de C.V. • Notificación Oficial Automática
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';

    return _sendEmail(
      toEmail: toEmail.trim(),
      toName: toName,
      subject: subject,
      message: html,
      code: 'TRANSF',
      amount: amountStr,
      reference: toAccount,
      extraParams: {
        'emisor': fromName,
        'beneficiario': toName,
        'nuevo_saldo': newBalStr,
        'concepto': concept,
      },
    );
  }

  /// Despacha código 2FA para autorizar una Recarga / Fondeo de Saldo (Tarjeta o SPEI)
  static Future<bool> sendRecharge2FAEmail({
    required String toEmail,
    required String toName,
    required String code,
    required double amount,
    required String methodLabel,
    required String reference,
  }) async {
    return sendPayment2FAEmail(
      toEmail: toEmail,
      toName: toName,
      code: code,
      amount: amount,
      reference: reference,
      productName: 'Recarga de Saldo ($methodLabel)',
    );
  }

  /// Despacha correo de confirmación cuando se acredita una Recarga / Depósito SPEI
  static Future<bool> sendRechargeConfirmationEmail({
    required String toEmail,
    required String toName,
    required double amount,
    required String accountNumber,
    required double newBalance,
    required String methodLabel,
    required String reference,
    required String folio,
  }) async {
    return sendTransferReceivedEmail(
      toEmail: toEmail,
      toName: toName,
      fromName: 'Fondeo GestoPago ($methodLabel)',
      amount: amount,
      toAccount: accountNumber,
      newBalance: newBalance,
      concept: '$methodLabel • Ref: $reference • Folio: $folio',
    );
  }

  static Future<bool> _sendEmail({
    required String toEmail,
    required String toName,
    required String subject,
    required String message,
    required String code,
    required String amount,
    required String reference,
    Map<String, dynamic>? extraParams,
  }) async {
    try {
      final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
      final templateParams = <String, dynamic>{
        'to_email': toEmail,
        'email': toEmail,
        'user_email': toEmail,
        'recipient': toEmail,
        'to_name': toName,
        'name': toName,
        'user_name': toName,
        'subject': subject,
        'title': subject,
        'message': message,
        'content': message,
        'body': message,
        'html_message': message,
        'message_html': message,
        'codigo': code,
        'codigo_2fa': code,
        'codigo2fa': code,
        'otp': code,
        'code': code,
        'monto': amount,
        'referencia': reference,
      };

      if (extraParams != null) {
        templateParams.addAll(extraParams);
      }

      final payload = {
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': publicKey,
        'accessToken': 'GhzjVS5fnbAb5WWXBDkgC',
        'template_params': templateParams,
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      }

      // Reintento sin accessToken si falla
      payload.remove('accessToken');
      final retry = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      return retry.statusCode >= 200 && retry.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
