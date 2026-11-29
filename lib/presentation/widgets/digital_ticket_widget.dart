import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/receipt_pdf_generator.dart';
import 'provider_logo_widget.dart';
import 'status_badge.dart';

/// Comprobante / Ticket Digital de Pago estilo financiero de alta gama
class DigitalTicketWidget extends StatelessWidget {
  final String nombreServicio;
  final String? logoUrl;
  final String referencia;
  final double importe;
  final String transaccionId;
  final String? trace;
  final String numeroCuenta;
  final String? telefono;
  final String estado;
  final dynamic fecha;
  final String? folio;
  final String? autorizacion;
  final String? motivoRechazo;
  final String? leyenda;

  const DigitalTicketWidget({
    super.key,
    required this.nombreServicio,
    this.logoUrl,
    required this.referencia,
    required this.importe,
    required this.transaccionId,
    this.trace,
    required this.numeroCuenta,
    this.telefono,
    required this.estado,
    required this.fecha,
    this.folio,
    this.autorizacion,
    this.motivoRechazo,
    this.leyenda,
  });

  @override
  Widget build(BuildContext context) {
    final bool isRechazada = estado == 'RECHAZADA' || estado == 'RECHAZADO';

    // 1. Limpieza y formateo de la autorización para evitar desbordamientos
    String cleanAuth = isRechazada ? 'NO AUTORIZADA' : 'AUTH-${(trace ?? transaccionId).replaceAll(RegExp(r'\D'), '').padLeft(6, '0')}';
    String? carrierNote;

    final raw = (autorizacion ?? motivoRechazo ?? '').trim();
    if (raw.contains('Por el momento') || raw.contains('carrier') || raw.startsWith('-')) {
      final match = RegExp(r'^(-?\d+)').firstMatch(raw);
      if (match != null) {
        final code = match.group(1)!;
        cleanAuth = isRechazada ? 'RECHAZADA ($code)' : 'AUTH-${code.replaceAll('-', '')}';
        carrierNote = raw.substring(match.end).trim();
      } else {
        cleanAuth = isRechazada ? 'RECHAZADA' : 'AUTH-APROBADA';
        carrierNote = raw;
      }
    } else if (raw.isNotEmpty) {
      cleanAuth = raw;
    }

    if (carrierNote == null && motivoRechazo != null && motivoRechazo!.trim().isNotEmpty) {
      carrierNote = motivoRechazo!.trim();
    }

    // 2. Limpieza del folio real: siempre debe existir y mostrarse aunque sea rechazada
    final String cleanFolio;
    if (folio != null && folio!.trim().isNotEmpty && !folio!.contains('NO EMITIDO')) {
      cleanFolio = folio!.trim();
    } else if (transaccionId.trim().isNotEmpty && !transaccionId.contains('NO EMITIDO')) {
      cleanFolio = transaccionId.trim();
    } else {
      cleanFolio = 'GP-${fecha.millisecondsSinceEpoch.toString().substring(3)}';
    }

    final fechaFormateada = Formatters.formatDateTime(fecha);

    final String effectiveLeyenda = (leyenda != null && leyenda!.trim().isNotEmpty)
        ? leyenda!.trim()
        : (isRechazada
            ? 'Para aclaraciones o reclamos sobre esta transacción no autorizada o rechazada de $nombreServicio, comuníquese directamente al soporte oficial de GestoPago al 800-GESTOPAGO con su folio de operación. Su saldo permanece protegido y sin cargos.'
            : 'Para cualquier duda, aclaración o reclamo sobre su servicio $nombreServicio, comuníquese directamente al centro de atención a clientes del proveedor o al soporte oficial de GestoPago al 800-GESTOPAGO.');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF131F33),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Encabezado del Ticket con diseño de Comprobante Oficial
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isRechazada
                    ? const [Color(0xFF3B0707), Color(0xFF7F1D1D)]
                    : const [Color(0xFF0F1E36), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: (isRechazada ? AppColors.error : AppColors.primary).withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: (isRechazada ? AppColors.error : AppColors.primary).withOpacity(0.4)),
                        ),
                        child: Icon(
                          isRechazada ? Icons.cancel_rounded : Icons.verified_user_rounded,
                          color: isRechazada ? const Color(0xFFFCA5A5) : AppColors.primaryLight,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          isRechazada ? 'COMPROBANTE DE RECHAZO' : 'COMPROBANTE OFICIAL',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: isRechazada ? const Color(0xFFFECACA) : const Color(0xFFBAE6FD),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                StatusBadge(status: isRechazada ? 'RECHAZADA' : estado),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                // 2. Logotipo y Nombre del Servicio
                ProviderLogoWidget(
                  productName: nombreServicio,
                  logoUrl: logoUrl,
                  size: 60,
                ),
                const SizedBox(height: 12),
                Text(
                  nombreServicio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'GestoPago Servicios Transaccionales S.A. de C.V.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),

                // 3. Monto Destacado
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isRechazada
                          ? const [Color(0xFF2B0B0B), Color(0xFF451111)]
                          : const [Color(0xFF0D1B2E), Color(0xFF142845)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (isRechazada ? AppColors.error : AppColors.primary).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          isRechazada ? 'Importe Solicitado:' : 'Total Pagado:',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isRechazada
                            ? '${Formatters.formatCurrency(importe)} (Sin cargo)'
                            : Formatters.formatCurrency(importe),
                        style: TextStyle(
                          fontSize: isRechazada ? 17 : 22,
                          fontWeight: FontWeight.w900,
                          color: isRechazada ? const Color(0xFFFCA5A5) : AppColors.success,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // 3.1 Banner de Motivo del Rechazo
                if (isRechazada) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF450A0A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.error_outline_rounded, color: Color(0xFFF87171), size: 18),
                            SizedBox(width: 8),
                            Text(
                              'STATUS: -1 (RECHAZADA / FALLIDA)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFECACA),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Motivo: ${motivoRechazo != null && motivoRechazo!.isNotEmpty ? motivoRechazo : "Operación no autorizada por el proveedor GestoPago"}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '✓ Tu saldo ha sido protegido y no se aplicó ningún cobro a tu cuenta bancaria.',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF86EFAC),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),

                // 4. Tarjetas Separadas de AUTORIZACIÓN y VERIFICACIÓN (Sin desbordamiento)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B1626),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: Column(
                    children: [
                      // Fila de Autorización con ajuste elástico
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isRechazada ? Icons.cancel_rounded : Icons.shield_rounded,
                                color: isRechazada ? AppColors.error : AppColors.success,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'AUTORIZACIÓN:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (isRechazada ? AppColors.error : AppColors.success).withOpacity(0.18),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: (isRechazada ? AppColors.error : AppColors.success).withOpacity(0.4)),
                              ),
                              child: Text(
                                cleanAuth,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isRechazada ? const Color(0xFFFCA5A5) : AppColors.success,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (carrierNote != null && carrierNote.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            carrierNote,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textMuted,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 10),

                      // Fila de Verificación (Folio) con ajuste elástico
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.verified_rounded, color: AppColors.primaryLight, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'NÚMERO VERIFICACIÓN:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                cleanFolio,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryLight,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 5. Divisor estilo ticket con muescas laterales
                _buildTicketDivider(),

                const SizedBox(height: 18),

                // 6. Lista de Detalles Transaccionales
                _buildRow('Folio Transaccional:', cleanFolio),
                _buildRow('Número de Autorización:', cleanAuth),
                if (trace != null && trace!.isNotEmpty)
                  _buildRow('Código Trace (Rastreo):', trace!),
                _buildRow('Referencia de Servicio:', referencia),
                if (telefono != null && telefono!.isNotEmpty)
                  _buildRow('Teléfono Asociado:', telefono!),
                _buildRow('Cuenta Debitada:', Formatters.maskAccount(numeroCuenta)),
                _buildRow('Fecha y Hora:', fechaFormateada),
                _buildRow('Estatus de la Operación:', isRechazada ? '-1' : '00 (Aprobada)'),
                _buildRow('Pasarela / Gateway:', isRechazada ? 'GestoPago API v1 (Status: -1)' : 'GestoPago API v1 (Status: 00)'),

                const SizedBox(height: 16),

                // 6.1 Leyenda Oficial de Reclamaciones y Aclaraciones GestoPago (Responsiva)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isRechazada
                        ? const Color(0xFF450A0A).withOpacity(0.5)
                        : const Color(0xFF0C243B).withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isRechazada
                          ? const Color(0xFFEF4444).withOpacity(0.35)
                          : const Color(0xFF38BDF8).withOpacity(0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isRechazada
                            ? Icons.support_agent_rounded
                            : Icons.verified_user_rounded,
                        color: isRechazada
                            ? const Color(0xFFF87171)
                            : const Color(0xFF38BDF8),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isRechazada
                                  ? 'ATENCIÓN Y RECLAMACIONES POR RECHAZO'
                                  : 'CENTRO DE ACLARACIONES Y RECLAMACIONES',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: isRechazada
                                    ? const Color(0xFFFECACA)
                                    : const Color(0xFFBAE6FD),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              effectiveLeyenda,
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.35,
                                color: isRechazada
                                    ? const Color(0xFFFCA5A5)
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 7. Botón de Exportación a PDF directo en el Ticket
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isRechazada
                          ? const [Color(0xFF991B1B), Color(0xFFDC2626)]
                          : const [Color(0xFF047857), Color(0xFF10B981)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: (isRechazada ? const Color(0xFFDC2626) : const Color(0xFF10B981)).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        final savedPath = ReceiptPdfGenerator.exportTicketPdf(
                          nombreServicio: nombreServicio,
                          referencia: referencia,
                          importe: importe,
                          transaccionId: transaccionId,
                          numeroCuenta: numeroCuenta,
                          fechaHora: fechaFormateada,
                          folio: cleanFolio,
                          autorizacion: cleanAuth,
                          trace: trace,
                          isRechazada: isRechazada,
                          motivoRechazo: motivoRechazo,
                          leyenda: effectiveLeyenda,
                        );

                        final isDownloaded = savedPath != null && (savedPath.contains('Download') || savedPath.contains('Descargas'));
                        final mensaje = isDownloaded
                            ? 'PDF guardado en tu carpeta de Descargas'
                            : (isRechazada
                                ? 'Comprobante de rechazo descargado en PDF'
                                : 'Comprobante oficial descargado en PDF');

                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    mensaje,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: isRechazada ? const Color(0xFF7F1D1D) : const Color(0xFF064E3B),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isRechazada ? const Color(0xFFEF4444) : const Color(0xFF34D399),
                                width: 1.2,
                              ),
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              isRechazada ? 'Descargar Ticket de Rechazo en PDF' : 'Descargar Comprobante PDF',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 8. Código de barras decorativo
                Column(
                  children: [
                    Container(
                      height: 36,
                      width: 220,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(
                          32,
                          (index) => Container(
                            width: (index % 4 == 0 || index % 7 == 0) ? 4 : 2,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'AUT-GP-${cleanFolio.replaceAll(RegExp(r'\D'), '').padLeft(8, '0')}',
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 2,
                        color: AppColors.textMuted,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketDivider() {
    return Row(
      children: [
        // Muesca lateral izquierda
        Container(
          width: 14,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: List.generate(
              32,
              (index) => Expanded(
                child: Container(
                  color: index % 2 == 0 ? Colors.transparent : const Color(0xFF334155),
                  height: 1.5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Muesca lateral derecha
        Container(
          width: 14,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              bottomLeft: Radius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}
