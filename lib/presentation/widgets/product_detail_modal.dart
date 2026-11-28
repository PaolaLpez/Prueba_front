import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/provider_logos.dart';
import '../../data/models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/payment_provider.dart';
import '../screens/reference_validation_screen.dart';
import 'provider_logo_widget.dart';
import 'responsive_layout.dart';

/// Modal / Diálogo profesional con el detalle completo del producto antes de proceder al pago
class ProductDetailModal extends StatelessWidget {
  final ProductModel product;

  const ProductDetailModal({super.key, required this.product});

  static void show(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => ProductDetailModal(product: product),
    );
  }

  void _proceedToPayment(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final defaultPhone = auth.currentUser?.username.replaceAll(RegExp(r'\D'), '');

    context.read<PaymentProvider>().selectProduct(
      product,
      defaultPhone: (defaultPhone != null && defaultPhone.length == 10) ? defaultPhone : '5512345678',
    );

    Navigator.pop(context); // Cierra el modal de detalle

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReferenceValidationScreen()),
    );
  }

  Color _getBrandColor(String name) {
    return ProviderLogos.getBrandColor(name);
  }

  @override
  Widget build(BuildContext context) {
    final brandColor = _getBrandColor(product.nombre);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isDesktop ? 540 : 440),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF111C2E), Color(0xFF17253D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: brandColor.withOpacity(0.4), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: brandColor.withOpacity(0.15),
                blurRadius: 30,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Botón de cierre superior
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: brandColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: brandColor.withOpacity(0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_rounded, size: 14, color: brandColor),
                            const SizedBox(width: 5),
                            Text(
                              product.companiaDetectada.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: brandColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 22),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Hero: Imagen Grande y Nítida de la Empresa con resplandor
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: brandColor.withOpacity(0.35),
                            blurRadius: 24,
                            spreadRadius: 2,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ProviderLogoWidget(
                        productName: product.nombre,
                        logoUrl: product.logoUrl,
                        category: product.categoria,
                        size: 84, // Imagen grande, visible y destacada
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Título del Producto
                  Text(
                    product.nombre,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Categoría
                  Text(
                    'Categoría: ${product.categoria}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Caja destacada de Tarifa / Importe
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF0F172A),
                          brandColor.withOpacity(0.12),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: brandColor.withOpacity(0.3), width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'IMPORTE A PAGAR',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Sin comisión extra',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          product.precio > 0
                              ? Formatters.formatCurrency(product.precio)
                              : 'Monto Abierto',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: product.precio > 0 ? const Color(0xFF10B981) : AppColors.primaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Descripción y Beneficios del Servicio
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detalles del Servicio',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product.descripcion?.isNotEmpty == true
                              ? product.descripcion!
                              : 'Acreditación y pago de servicio oficial en tiempo real respaldado por la pasarela GestoPago.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFCBD5E1),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildFeatureRow(
                          Icons.bolt_rounded,
                          const Color(0xFFF59E0B),
                          'Acreditación inmediata 24/7 en línea',
                        ),
                        const SizedBox(height: 6),
                        _buildFeatureRow(
                          Icons.shield_rounded,
                          const Color(0xFF10B981),
                          'Pago protegido con doble factor 2FA por correo',
                        ),
                        const SizedBox(height: 6),
                        _buildFeatureRow(
                          Icons.receipt_long_rounded,
                          const Color(0xFF38BDF8),
                          'Emisión automática de comprobante y folio',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botón Principal: Proceder al Pago
                  ElevatedButton(
                    onPressed: () => _proceedToPayment(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: const Color(0xFF10B981).withOpacity(0.4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.payment_rounded, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Proceder al Pago',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Botón Secundario: Cancelar
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Volver al Catálogo',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
