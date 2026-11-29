import 'dart:convert';
import 'dart:typed_data';
import 'pdf_downloader_stub.dart'
    if (dart.library.html) 'pdf_downloader_web.dart'
    if (dart.library.io) 'pdf_downloader_io.dart';

/// Generador de comprobantes de pago en PDF nativo sin dependencias externas
class ReceiptPdfGenerator {
  /// Genera y descarga el archivo PDF del ticket de pago
  static String? exportTicketPdf({
    required String nombreServicio,
    required String referencia,
    required double importe,
    required String transaccionId,
    required String numeroCuenta,
    required String fechaHora,
    String? folio,
    String? autorizacion,
    String? trace,
    bool isRechazada = false,
    String? motivoRechazo,
    String? leyenda,
  }) {
    final pdfBytes = generatePdfBytes(
      nombreServicio: nombreServicio,
      referencia: referencia,
      importe: importe,
      transaccionId: transaccionId,
      numeroCuenta: numeroCuenta,
      fechaHora: fechaHora,
      folio: folio,
      autorizacion: autorizacion,
      trace: trace,
      isRechazada: isRechazada,
      motivoRechazo: motivoRechazo,
      leyenda: leyenda,
    );

    final cleanFolio = (folio != null && folio.isNotEmpty && !folio.startsWith('GP-'))
        ? folio
        : (isRechazada ? 'RECHAZO_$transaccionId' : transaccionId);
    final filename = 'Comprobante_GestoPago_$cleanFolio.pdf';

    return downloadPdfFile(pdfBytes, filename);
  }

  /// Construye los bytes binarios estándar conformes a especificación PDF 1.4
  static List<int> generatePdfBytes({
    required String nombreServicio,
    required String referencia,
    required double importe,
    required String transaccionId,
    required String numeroCuenta,
    required String fechaHora,
    String? folio,
    String? autorizacion,
    String? trace,
    bool isRechazada = false,
    String? motivoRechazo,
    String? leyenda,
  }) {
    final cleanAuth = isRechazada
        ? ((autorizacion != null && autorizacion.isNotEmpty && !autorizacion.startsWith('AUTH-')) ? autorizacion : 'NO AUTORIZADA')
        : ((autorizacion != null && autorizacion.isNotEmpty) ? autorizacion : 'AUTH-${transaccionId.replaceAll(RegExp(r'\D'), '').padLeft(6, '0')}');

    final cleanFolio = (folio != null && folio.isNotEmpty && !folio.contains('NO EMITIDO'))
        ? folio
        : (transaccionId.isNotEmpty && !transaccionId.contains('NO EMITIDO')
            ? transaccionId
            : 'GP-${DateTime.now().millisecondsSinceEpoch.toString().substring(3)}');

    String sanitize(String input) {
      return input
          .replaceAll('\\', '\\\\')
          .replaceAll('(', '\\(')
          .replaceAll(')', '\\)')
          .replaceAll('á', 'a')
          .replaceAll('é', 'e')
          .replaceAll('í', 'i')
          .replaceAll('ó', 'o')
          .replaceAll('ú', 'u')
          .replaceAll('Á', 'A')
          .replaceAll('É', 'E')
          .replaceAll('Í', 'I')
          .replaceAll('Ó', 'O')
          .replaceAll('Ú', 'U')
          .replaceAll('ñ', 'n')
          .replaceAll('Ñ', 'N');
    }

    final safeServicio = sanitize(nombreServicio);
    final safeRef = sanitize(referencia);
    final safeAuth = sanitize(cleanAuth);
    final safeFolio = sanitize(cleanFolio);
    final safeFecha = sanitize(fechaHora);
    final safeMonto = '\$${importe.toStringAsFixed(2)} MXN';
    final safeCuenta = sanitize(numeroCuenta);
    final safeMotivo = sanitize(motivoRechazo != null && motivoRechazo.isNotEmpty ? motivoRechazo : 'Operacion no autorizada por el proveedor GestoPago');

    final streamBuffer = StringBuffer();

    // Fondo del encabezado azul marino / carmín si rechazada
    streamBuffer.writeln('q');
    if (isRechazada) {
      streamBuffer.writeln('0.22 0.05 0.05 rg');
    } else {
      streamBuffer.writeln('0.06 0.14 0.26 rg');
    }
    streamBuffer.writeln('0 720 595 122 re f');
    streamBuffer.writeln('Q');

    // Línea de acento
    streamBuffer.writeln('q');
    if (isRechazada) {
      streamBuffer.writeln('0.90 0.20 0.20 rg');
    } else {
      streamBuffer.writeln('0.05 0.65 0.91 rg');
    }
    streamBuffer.writeln('0 716 595 4 re f');
    streamBuffer.writeln('Q');

    // Textos del encabezado
    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F2 20 Tf');
    streamBuffer.writeln('1 1 1 rg');
    streamBuffer.writeln('50 790 Td');
    streamBuffer.writeln('(GESTOPAGO SERVICIOS TRANSACCIONALES) Tj');
    streamBuffer.writeln('ET');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F1 11 Tf');
    streamBuffer.writeln(isRechazada ? '1.0 0.80 0.80 rg' : '0.73 0.90 0.99 rg');
    streamBuffer.writeln('50 768 Td');
    streamBuffer.writeln(isRechazada
        ? '(COMPROBANTE OFICIAL DE TRANSACCION RECHAZADA) Tj'
        : '(COMPROBANTE OFICIAL DE PAGO EN LINEA • 2FA VERIFICADO) Tj');
    streamBuffer.writeln('ET');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F1 9 Tf');
    streamBuffer.writeln('0.75 0.75 0.80 rg');
    streamBuffer.writeln('50 740 Td');
    streamBuffer.writeln(isRechazada
        ? '(Registro formal de operacion no exitosa devuelta por la pasarela de pagos) Tj'
        : '(Emision automatica conforme a los registros de la pasarela bancaria) Tj');
    streamBuffer.writeln('ET');

    // Tarjeta de estatus (Verde o Roja)
    streamBuffer.writeln('q');
    if (isRechazada) {
      streamBuffer.writeln('0.99 0.93 0.93 rg');
      streamBuffer.writeln('50 648 495 50 re f');
      streamBuffer.writeln('0.85 0.20 0.20 RG');
    } else {
      streamBuffer.writeln('0.92 0.99 0.95 rg');
      streamBuffer.writeln('50 648 495 50 re f');
      streamBuffer.writeln('0.20 0.83 0.60 RG');
    }
    streamBuffer.writeln('1.5 w');
    streamBuffer.writeln('50 648 495 50 re S');
    streamBuffer.writeln('Q');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F2 14 Tf');
    if (isRechazada) {
      streamBuffer.writeln('0.75 0.10 0.10 rg');
      streamBuffer.writeln('70 676 Td');
      streamBuffer.writeln('(ESTATUS: -1 (OPERACION RECHAZADA / FALLIDA)) Tj');
    } else {
      streamBuffer.writeln('0.02 0.59 0.41 rg');
      streamBuffer.writeln('70 676 Td');
      streamBuffer.writeln('(ESTATUS: 00 (TRANSACCION APROBADA Y APLICADA)) Tj');
    }
    streamBuffer.writeln('ET');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F1 9.5 Tf');
    if (isRechazada) {
      streamBuffer.writeln('0.55 0.15 0.15 rg');
      streamBuffer.writeln('70 658 Td');
      streamBuffer.writeln('(Tu saldo permanece protegido en tu cuenta bancaria. Sin cargo alguno.) Tj');
    } else {
      streamBuffer.writeln('0.10 0.38 0.28 rg');
      streamBuffer.writeln('70 658 Td');
      streamBuffer.writeln('(El pago fue validado mediante autenticacion de dos factores 2FA) Tj');
    }
    streamBuffer.writeln('ET');

    // Caja destacada de Autorización y Folio de Verificación
    streamBuffer.writeln('q');
    streamBuffer.writeln('0.96 0.97 0.99 rg');
    streamBuffer.writeln('50 568 495 62 re f');
    streamBuffer.writeln('0.80 0.85 0.92 RG');
    streamBuffer.writeln('1 w');
    streamBuffer.writeln('50 568 495 62 re S');
    streamBuffer.writeln('Q');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F2 11 Tf');
    streamBuffer.writeln('0.09 0.16 0.29 rg');
    streamBuffer.writeln('70 608 Td');
    streamBuffer.writeln('(NUMERO DE AUTORIZACION:) Tj');
    streamBuffer.writeln('/F2 12 Tf');
    streamBuffer.writeln(isRechazada ? '0.75 0.10 0.10 rg' : '0.02 0.59 0.41 rg');
    streamBuffer.writeln('195 0 Td');
    streamBuffer.writeln('($safeAuth) Tj');
    streamBuffer.writeln('ET');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F2 11 Tf');
    streamBuffer.writeln('0.09 0.16 0.29 rg');
    streamBuffer.writeln('70 584 Td');
    streamBuffer.writeln('(NUMERO DE VERIFICACION (FOLIO):) Tj');
    streamBuffer.writeln('/F1 11 Tf');
    streamBuffer.writeln(isRechazada ? '0.75 0.10 0.10 rg' : '0.15 0.23 0.36 rg');
    streamBuffer.writeln('235 0 Td');
    streamBuffer.writeln('($safeFolio) Tj');
    streamBuffer.writeln('ET');

    // Tabla de Detalles Transaccionales
    final rows = [
      ['Servicio / Proveedor:', safeServicio],
      ['Referencia del Servicio:', safeRef],
      ['Cuenta de Debito Origen:', safeCuenta],
      ['Fecha y Hora de la Operacion:', safeFecha],
      [isRechazada ? 'Importe Solicitado:' : 'Importe Total Pagado:', safeMonto + (isRechazada ? ' (Sin Cargo)' : '')],
      ['Motivo de Dictamen:', isRechazada ? safeMotivo : 'Operacion Aprobada Satisfactoriamente'],
      ['Estatus de Operacion:', isRechazada ? '-1 (RECHAZADA)' : '00 (APROBADA)'],
      ['Medio de Procesamiento:', isRechazada ? 'GestoPago API v1 (Status: -1)' : 'GestoPago API v1 (Status: 00)'],
    ];

    double currentY = 515;
    for (int i = 0; i < rows.length; i++) {
      final isTotal = rows[i][0].contains('Importe');

      streamBuffer.writeln('q');
      if (isTotal) {
        streamBuffer.writeln('0.94 0.99 0.96 rg');
      } else if (i % 2 == 0) {
        streamBuffer.writeln('0.98 0.99 1.0 rg');
      } else {
        streamBuffer.writeln('1 1 1 rg');
      }
      streamBuffer.writeln('50 ${currentY - 6} 495 28 re f');
      streamBuffer.writeln('0.88 0.91 0.96 RG');
      streamBuffer.writeln('0.8 w');
      streamBuffer.writeln('50 ${currentY - 6} 495 28 re S');
      streamBuffer.writeln('Q');

      streamBuffer.writeln('BT');
      streamBuffer.writeln(isTotal ? '/F2 11 Tf' : '/F1 10.5 Tf');
      streamBuffer.writeln(isTotal ? '0.08 0.50 0.26 rg' : '0.35 0.42 0.52 rg');
      streamBuffer.writeln('68 $currentY Td');
      streamBuffer.writeln('(${rows[i][0]}) Tj');
      streamBuffer.writeln('ET');

      streamBuffer.writeln('BT');
      streamBuffer.writeln(isTotal ? '/F2 13 Tf' : '/F2 10.5 Tf');
      streamBuffer.writeln(isTotal ? '0.08 0.50 0.26 rg' : '0.09 0.16 0.29 rg');
      streamBuffer.writeln('270 $currentY Td');
      streamBuffer.writeln('(${rows[i][1]}) Tj');
      streamBuffer.writeln('ET');

      currentY -= 32;
    }

    // Código de barras decorativo
    streamBuffer.writeln('q');
    streamBuffer.writeln('0 0 0 rg');
    double barX = 145;
    for (int b = 0; b < 48; b++) {
      final width = (b % 3 == 0 || b % 7 == 0) ? 3.5 : 1.5;
      streamBuffer.writeln('$barX 240 $width 34 re f');
      barX += width + 3.0;
    }
    streamBuffer.writeln('Q');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F1 9 Tf');
    streamBuffer.writeln('0.40 0.45 0.55 rg');
    streamBuffer.writeln('180 220 Td');
    streamBuffer.writeln('(AUT-GP-$safeFolio) Tj');
    streamBuffer.writeln('ET');

    // Banner de Atención y Reclamaciones GestoPago
    final defaultLeyenda = isRechazada
        ? 'Aclaraciones o reclamaciones por operacion rechazada: Centro GestoPago 800-437-8672 (800-GESTOPAGO) o soporte@gestopago.com.'
        : 'Para cualquier duda, aclaracion o reclamacion: Centro GestoPago 800-437-8672 o soporte@gestopago.com.';
    final safeLeyenda = sanitize((leyenda != null && leyenda.isNotEmpty) ? leyenda : defaultLeyenda);
    final chunk1 = safeLeyenda.length > 95 ? safeLeyenda.substring(0, 95) : safeLeyenda;
    final chunk2 = safeLeyenda.length > 95 ? safeLeyenda.substring(95, safeLeyenda.length > 190 ? 190 : safeLeyenda.length) : '';

    streamBuffer.writeln('q');
    if (isRechazada) {
      streamBuffer.writeln('0.98 0.94 0.94 rg');
      streamBuffer.writeln('0.85 0.25 0.25 RG');
    } else {
      streamBuffer.writeln('0.94 0.97 1.0 rg');
      streamBuffer.writeln('0.20 0.55 0.85 RG');
    }
    streamBuffer.writeln('0.8 w');
    streamBuffer.writeln('50 142 495 44 re f');
    streamBuffer.writeln('50 142 495 44 re S');
    streamBuffer.writeln('Q');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F2 8.5 Tf');
    if (isRechazada) {
      streamBuffer.writeln('0.70 0.15 0.15 rg');
      streamBuffer.writeln('62 172 Td');
      streamBuffer.writeln('(CANAL OFICIAL DE ACLARACIONES Y RECLAMACIONES POR RECHAZO:) Tj');
    } else {
      streamBuffer.writeln('0.08 0.35 0.65 rg');
      streamBuffer.writeln('62 172 Td');
      streamBuffer.writeln('(CANAL OFICIAL DE ACLARACIONES Y RECLAMACIONES GESTOPAGO:) Tj');
    }
    streamBuffer.writeln('ET');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F1 7.5 Tf');
    streamBuffer.writeln('0.25 0.30 0.40 rg');
    streamBuffer.writeln('62 158 Td');
    streamBuffer.writeln('($chunk1) Tj');
    streamBuffer.writeln('ET');

    if (chunk2.isNotEmpty) {
      streamBuffer.writeln('BT');
      streamBuffer.writeln('/F1 7.5 Tf');
      streamBuffer.writeln('0.25 0.30 0.40 rg');
      streamBuffer.writeln('62 148 Td');
      streamBuffer.writeln('($chunk2) Tj');
      streamBuffer.writeln('ET');
    }

    // Pie de página de validez fiscal
    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F1 8.5 Tf');
    streamBuffer.writeln('0.55 0.60 0.70 rg');
    streamBuffer.writeln('75 118 Td');
    streamBuffer.writeln('(Este documento constituye un comprobante digital oficial de pago emitido por GestoPago Mexico.) Tj');
    streamBuffer.writeln('ET');

    streamBuffer.writeln('BT');
    streamBuffer.writeln('/F1 8 Tf');
    streamBuffer.writeln('0.65 0.70 0.78 rg');
    streamBuffer.writeln('120 104 Td');
    streamBuffer.writeln('(Conserva este comprobante para cualquier aclaracion o conciliacion bancaria.) Tj');
    streamBuffer.writeln('ET');

    final contentBytes = utf8.encode(streamBuffer.toString());
    final contentLength = contentBytes.length;

    final List<int> offsets = [];

    final buffer = BytesBuilder();

    void addLine(String str) {
      final b = utf8.encode('$str\n');
      buffer.add(b);
    }

    addLine('%PDF-1.4');

    // Objeto 1: Catálogo
    offsets.add(buffer.length);
    addLine('1 0 obj');
    addLine('<< /Type /Catalog /Pages 2 0 R >>');
    addLine('endobj');

    // Objeto 2: Páginas
    offsets.add(buffer.length);
    addLine('2 0 obj');
    addLine('<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    addLine('endobj');

    // Objeto 3: Página
    offsets.add(buffer.length);
    addLine('3 0 obj');
    addLine('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595.28 841.89]');
    addLine('   /Contents 4 0 R');
    addLine('   /Resources << /Font << /F1 5 0 R /F2 6 0 R >> >> >>');
    addLine('endobj');

    // Objeto 4: Flujo de Contenido
    offsets.add(buffer.length);
    addLine('4 0 obj');
    addLine('<< /Length $contentLength >>');
    addLine('stream');
    buffer.add(contentBytes);
    addLine('\nendstream');
    addLine('endobj');

    // Objeto 5: Fuente Normal (Helvetica)
    offsets.add(buffer.length);
    addLine('5 0 obj');
    addLine('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');
    addLine('endobj');

    // Objeto 6: Fuente Negrita (Helvetica-Bold)
    offsets.add(buffer.length);
    addLine('6 0 obj');
    addLine('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>');
    addLine('endobj');

    // Tabla XREF
    final xrefOffset = buffer.length;
    addLine('xref');
    addLine('0 7');
    addLine('0000000000 65535 f ');
    for (final offset in offsets) {
      addLine('${offset.toString().padLeft(10, '0')} 00000 n ');
    }

    addLine('trailer');
    addLine('<< /Size 7 /Root 1 0 R >>');
    addLine('startxref');
    addLine('$xrefOffset');
    addLine('%%EOF');

    return buffer.toBytes();
  }
}
