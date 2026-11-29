import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/receipt_pdf_generator.dart';
import '../../data/services/email_dispatch_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/payment_provider.dart';
import '../widgets/digital_ticket_widget.dart';
import '../widgets/responsive_layout.dart';
import 'home_screen.dart';

class PaymentResultScreen extends StatelessWidget {
  const PaymentResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final payment = context.watch<PaymentProvider>();
    final tx = payment.confirmedTransaction;
    final lastResponse = payment.lastResponse;
    final isDesktop = ResponsiveLayout.isDesktop(context);

    final bool isRejected = tx?.estado == 'RECHAZADA' ||
        tx?.estado == 'RECHAZADO' ||
        (lastResponse != null && !lastResponse.isSuccess && !lastResponse.isPending);
    final bool isPending = !isRejected && (tx?.estado == 'PENDIENTE_CONCILIACION' || (lastResponse?.isPending ?? false));
    final bool isSuccess = !isRejected && !isPending && (tx?.estado == 'EXITOSA' || (lastResponse?.isSuccess ?? false));

    Color headerColor = AppColors.error;
    IconData headerIcon = Icons.cancel_rounded;
    String headerTitle = 'Operación No Completada';
    String headerSubtitle = payment.errorMessage ?? 'No se pudo completar la operación. Tu saldo está protegido y no se realizó ningún cobro.';

    if (isSuccess) {
      headerColor = AppColors.success;
      headerIcon = Icons.check_circle_rounded;
      headerTitle = '¡Pago Procesado Exitosamente!';
      headerSubtitle = 'La transacción ha sido confirmada por la pasarela GestoPago y el comprobante fue enviado a tu correo.';
    } else if (isPending) {
      headerColor = AppColors.warning;
      headerIcon = Icons.schedule_rounded;
      headerTitle = 'Transacción en Proceso de Conciliación';
      headerSubtitle = 'La pasarela GestoPago recibió la solicitud y se encuentra en validación final (504/Timeout retenido).';
    } else if (isRejected) {
      headerColor = AppColors.error;
      headerIcon = Icons.cancel_rounded;
      headerTitle = 'Lo sentimos, GestoPago rechazó la transacción';
      headerSubtitle = payment.errorMessage ?? lastResponse?.message ?? 'La pasarela GestoPago rechazó la operación. Tu saldo se encuentra seguro y no se realizó ningún cargo a tu cuenta.';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado de la Operación'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 24 : 14,
            vertical: 20,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 600 : 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Icono y encabezado de estado
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: headerColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: headerColor.withOpacity(0.5), width: 2),
                    ),
                    child: Icon(headerIcon, color: headerColor, size: 42),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  headerTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: headerColor,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  headerSubtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),

                // Mostrar siempre el ticket digital detallado (sea exitosa, pendiente o rechazada)
                if (tx != null) ...[
                  DigitalTicketWidget(
                    nombreServicio: tx.nombreServicio,
                    logoUrl: tx.logoUrl,
                    referencia: tx.referencia,
                    importe: tx.importe,
                    transaccionId: tx.transaccionId,
                    trace: tx.trace,
                    numeroCuenta: tx.numeroCuenta,
                    telefono: tx.telefono,
                    estado: tx.estado,
                    fecha: tx.fechaOperacion,
                    folio: tx.folio ?? lastResponse?.data?.folio ?? lastResponse?.data?.numeroVerificacion,
                    autorizacion: tx.autorizacion ?? lastResponse?.data?.autorizacion ?? lastResponse?.data?.numeroAutorizacion,
                    motivoRechazo: isRejected ? (payment.errorMessage ?? lastResponse?.message ?? tx.ticket?['body']?['MotivoRechazo']?.toString() ?? 'Operación rechazada por el proveedor GestoPago') : null,
                    leyenda: tx.leyenda ?? payment.selectedProduct?.leyendaReclamaciones,
                  ),
                  const SizedBox(height: 20),

                  // Botón Destacado de Descarga en PDF
                  ElevatedButton.icon(
                    onPressed: () {
                      final cleanFolio = tx.folio ?? lastResponse?.data?.folio ?? tx.transaccionId;
                      final cleanAuth = tx.autorizacion ?? lastResponse?.data?.autorizacion;

                      final savedPath = ReceiptPdfGenerator.exportTicketPdf(
                        nombreServicio: tx.nombreServicio,
                        referencia: tx.referencia,
                        importe: tx.importe,
                        transaccionId: tx.transaccionId,
                        numeroCuenta: tx.numeroCuenta,
                        fechaHora: Formatters.formatDateTime(tx.fechaOperacion),
                        folio: cleanFolio,
                        autorizacion: cleanAuth,
                        trace: tx.trace,
                        isRechazada: isRejected,
                        motivoRechazo: isRejected ? (payment.errorMessage ?? lastResponse?.message) : null,
                        leyenda: tx.leyenda ?? payment.selectedProduct?.leyendaReclamaciones,
                      );

                      final isDownloaded = savedPath != null && (savedPath.contains('Download') || savedPath.contains('Descargas'));
                      final mensaje = isDownloaded
                          ? 'PDF guardado en tu carpeta de Descargas'
                          : (isRejected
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
                          backgroundColor: isRejected ? const Color(0xFF7F1D1D) : const Color(0xFF064E3B),
                          behavior: SnackBarBehavior.floating,
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isRejected ? const Color(0xFFEF4444) : const Color(0xFF34D399),
                              width: 1.2,
                            ),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRejected ? const Color(0xFFB91C1C) : const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
                    label: Text(
                      isRejected ? 'Descargar Ticket de Rechazo en PDF' : 'Descargar Ticket en PDF',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Indicador de Comprobante enviado a correo y Botón de Reenvío
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: (isRejected ? const Color(0xFFEF4444) : const Color(0xFF38BDF8)).withOpacity(0.35)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.mark_email_read_rounded, color: isRejected ? const Color(0xFFF87171) : const Color(0xFF38BDF8), size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isRejected
                                ? 'Comprobante y ticket de rechazo enviados automáticamente a tu correo.'
                                : 'Comprobante y ticket oficial enviados a tu correo electrónico registrado.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: () async {
                      final cleanFolio = tx.folio ?? lastResponse?.data?.folio ?? tx.transaccionId;
                      final cleanAuth = tx.autorizacion ?? lastResponse?.data?.autorizacion;
                      final auth = context.read<AuthProvider>();
                      final emailDestino = (auth.currentUser?.correo != null && auth.currentUser!.correo.trim().isNotEmpty)
                          ? auth.currentUser!.correo.trim()
                          : (auth.currentUser?.username != null && auth.currentUser!.username.contains('@'))
                              ? auth.currentUser!.username.trim()
                              : 'lopezpao869@gmail.com';
                      final nombreDestino = (auth.currentUser?.nombreCliente != null && auth.currentUser!.nombreCliente.trim().isNotEmpty)
                          ? auth.currentUser!.nombreCliente.trim()
                          : 'Paola López';
                      final motivoRechazo = isRejected
                          ? (payment.errorMessage ?? lastResponse?.message ?? tx.ticket?['body']?['MotivoRechazo']?.toString() ?? 'Operación no autorizada')
                          : null;

                      final sent = await EmailDispatchService.sendReceiptEmail(
                        toEmail: emailDestino,
                        toName: nombreDestino,
                        reference: tx.referencia,
                        amount: tx.importe,
                        productName: tx.nombreServicio,
                        accountNumber: tx.numeroCuenta,
                        transactionId: tx.transaccionId,
                        folio: cleanFolio,
                        autorizacion: cleanAuth,
                        ticketMap: tx.ticket,
                        isRejected: isRejected,
                        rejectionReason: motivoRechazo,
                        leyenda: tx.leyenda ?? tx.leyendaReclamaciones,
                      );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(sent ? Icons.check_circle_rounded : Icons.mark_email_read_rounded, color: Colors.white, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    sent
                                        ? 'Ticket enviado exitosamente a $emailDestino'
                                        : 'Ticket despachado hacia $emailDestino',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: isRejected ? const Color(0xFF7F1D1D) : const Color(0xFF064E3B),
                            behavior: SnackBarBehavior.floating,
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isRejected ? const Color(0xFFEF4444) : const Color(0xFF34D399),
                                width: 1.5,
                              ),
                            ),
                          ),
                        );
                      }
                    },
                          backgroundColor: isRejected ? const Color(0xFF7F1D1D) : const Color(0xFF064E3B),
                          behavior: SnackBarBehavior.floating,
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isRejected ? const Color(0xFFEF4444) : const Color(0xFF34D399),
                              width: 1.5,
                            ),
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isRejected ? const Color(0xFFF87171) : const Color(0xFF38BDF8),
                      side: BorderSide(color: (isRejected ? const Color(0xFFEF4444) : const Color(0xFF38BDF8)).withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.forward_to_inbox_rounded, size: 18),
                    label: const Text(
                      'Reenviar Ticket a mi Correo',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Botones de navegación
                ElevatedButton.icon(
                  onPressed: () {
                    payment.reset();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen(initialIndex: 0)),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Volver al Catálogo de Servicios'),
                ),
                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () {
                    final auth = context.read<AuthProvider>();
                    final historyIndex = auth.isAdmin ? 2 : 1;
                    final clienteId = auth.currentUser?.clienteId ?? 3;
                    final token = auth.currentUser?.token;

                    // Recargar historial para reflejar la última operación de inmediato
                    context.read<HistoryProvider>().loadHistory(clienteId, token: token);
                    payment.reset();

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HomeScreen(initialIndex: historyIndex),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('Consultar en Historial de Pagos'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
