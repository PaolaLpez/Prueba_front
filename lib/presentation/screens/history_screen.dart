import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/provider_logos.dart';
import '../../data/models/transaction_record_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../widgets/digital_ticket_widget.dart';
import '../widgets/provider_logo_widget.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/status_badge.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final auth = context.read<AuthProvider>();
        final clienteId = auth.currentUser?.clienteId ?? (auth.isAdmin ? 99 : 3);
        final accNum = auth.currentAccount?.numeroCuenta ?? auth.currentUser?.numeroCuenta;
        final correo = auth.currentUser?.correo;
        context.read<HistoryProvider>().loadHistory(
          clienteId,
          token: auth.currentUser?.token,
          accountNumber: accNum,
          correo: correo,
        );
      }
    });
  }

  void _showTransactionDetails(BuildContext context, TransactionRecordModel tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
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
                  folio: tx.folio,
                  autorizacion: tx.autorizacion,
                  leyenda: tx.leyenda ?? tx.leyendaReclamaciones,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: AppColors.surfaceLight,
                  ),
                  child: const Text('Cerrar Detalle'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final auth = context.watch<AuthProvider>();
    final isDesktop = ResponsiveLayout.isDesktop(context);

    final filters = ['Todas', 'Exitosa', 'Pendiente', 'Rechazada'];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          final clienteId = auth.currentUser?.clienteId ?? (auth.isAdmin ? 99 : 3);
          final accNum = auth.currentAccount?.numeroCuenta ?? auth.currentUser?.numeroCuenta;
          final correo = auth.currentUser?.correo;
          await history.loadHistory(clienteId, token: auth.currentUser?.token, accountNumber: accNum, correo: correo);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Historial de Transacciones',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Consulta las operaciones y comprobantes generados para ${auth.currentUser?.nombreCliente ?? 'tu usuario'}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Filtros por estado
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final f = filters[index];
                          final isSelected = history.selectedFilter.toLowerCase() == f.toLowerCase();
                          return ChoiceChip(
                            label: Text(f),
                            selected: isSelected,
                            onSelected: (_) => history.filterByStatus(f),
                            backgroundColor: AppColors.surface,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 12.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: isSelected ? AppColors.primary : AppColors.surfaceLight,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (history.isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (history.transactions.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 54, color: AppColors.textMuted),
                        const SizedBox(height: 16),
                        const Text(
                          'No hay transacciones registradas',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tus pagos confirmados aparecerán en este listado con su folio y comprobante digital.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final tx = history.transactions[index];
                      return Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: isDesktop ? 800 : double.infinity),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF142033), Color(0xFF1B2B44)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.surfaceLight.withOpacity(0.8), width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _showTransactionDetails(context, tx),
                                borderRadius: BorderRadius.circular(18),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      // Logotipo del Proveedor
                                      ProviderLogoWidget(
                                        productName: tx.nombreServicio,
                                        logoUrl: tx.logoUrl.isNotEmpty ? tx.logoUrl : ProviderLogos.getLogoUrl(tx.nombreServicio),
                                        size: 48,
                                      ),
                                      const SizedBox(width: 14),

                                      // Datos de la Operación
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              tx.nombreServicio,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Ref: ${tx.referencia}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            if (tx.autorizacion != null &&
                                                tx.autorizacion!.isNotEmpty &&
                                                !tx.autorizacion!.toUpperCase().contains('NO') &&
                                                tx.estado.toUpperCase() != 'RECHAZADA' &&
                                                !tx.estado.toUpperCase().contains('RECHAZ'))
                                              Padding(
                                                padding: const EdgeInsets.only(top: 3, bottom: 2),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.success.withOpacity(0.15),
                                                    borderRadius: BorderRadius.circular(6),
                                                    border: Border.all(color: AppColors.success.withOpacity(0.3)),
                                                  ),
                                                  child: Text(
                                                    'AUT: ${tx.autorizacion}',
                                                    style: const TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight: FontWeight.w800,
                                                      color: AppColors.success,
                                                      fontFamily: 'monospace',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            const SizedBox(height: 3),
                                            Text(
                                              Formatters.formatDateTime(tx.fechaOperacion),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Importe y Estado
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            Formatters.formatCurrency(tx.importe),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          StatusBadge(status: tx.estado),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: history.transactions.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
