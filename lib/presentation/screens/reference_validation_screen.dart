import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/provider_logos.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/payment_provider.dart';
import '../widgets/provider_logo_widget.dart';
import '../widgets/responsive_layout.dart';
import 'payment_confirmation_screen.dart';

class ReferenceValidationScreen extends StatefulWidget {
  const ReferenceValidationScreen({super.key});

  @override
  State<ReferenceValidationScreen> createState() => _ReferenceValidationScreenState();
}

class _ReferenceValidationScreenState extends State<ReferenceValidationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _referenceController;
  late final TextEditingController _phoneController;
  late final TextEditingController _amountController;

  bool _isValidating = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final payment = context.read<PaymentProvider>();
    final auth = context.read<AuthProvider>();
    final userPhone = auth.currentUser?.username.replaceAll(RegExp(r'\D'), '') ?? '5512345678';

    _referenceController = TextEditingController(text: payment.reference);
    _phoneController = TextEditingController(
      text: payment.phoneNumber.isNotEmpty ? payment.phoneNumber : userPhone,
    );
    _amountController = TextEditingController(
      text: payment.amount > 0 ? payment.amount.toStringAsFixed(2) : '20.00',
    );
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleValidateAndProceed() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isValidating = true;
      _validationError = null;
    });

    final payment = context.read<PaymentProvider>();
    final ref = _referenceController.text.trim();
    final phone = _phoneController.text.trim();
    final parsedAmount = double.tryParse(_amountController.text.trim()) ?? payment.amount;

    await Future.delayed(const Duration(milliseconds: 350));

    final isTelefonia = payment.selectedProduct?.categoria.toLowerCase().contains('telef') == true ||
        payment.selectedProduct?.nombre.toLowerCase().contains('telcel') == true ||
        payment.selectedProduct?.nombre.toLowerCase().contains('recarga') == true ||
        payment.selectedProduct?.nombre.toLowerCase().contains('movistar') == true ||
        payment.selectedProduct?.nombre.toLowerCase().contains('at&t') == true;

    if (isTelefonia && ref.replaceAll(RegExp(r'\D'), '').length != 10) {
      if (mounted) {
        setState(() {
          _isValidating = false;
          _validationError = 'Para este servicio ingresa el número móvil a 10 dígitos (ej. 5512345678).';
        });
      }
      return;
    }

    if (ref.length < 5) {
      if (mounted) {
        setState(() {
          _isValidating = false;
          _validationError = 'La referencia de pago ingresada debe tener al menos 5 caracteres válidos.';
        });
      }
      return;
    }

    payment.validateReference(
      ref,
      phone: phone,
      customAmount: parsedAmount,
    );

    if (mounted) {
      setState(() => _isValidating = false);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaymentConfirmationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final payment = context.watch<PaymentProvider>();
    final auth = context.watch<AuthProvider>();
    final product = payment.selectedProduct;
    final isDesktop = ResponsiveLayout.isDesktop(context);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Datos para el Pago')),
        body: const Center(child: Text('No hay servicio seleccionado')),
      );
    }

    final brandColor = ProviderLogos.getBrandColor(product.nombre);
    final isTelefonia = product.categoria.toLowerCase().contains('telef') ||
        product.nombre.toLowerCase().contains('telcel') ||
        product.nombre.toLowerCase().contains('recarga') ||
        product.nombre.toLowerCase().contains('movistar') ||
        product.nombre.toLowerCase().contains('at&t');

    final userPhone = auth.currentUser?.username.replaceAll(RegExp(r'\D'), '') ?? '5512345678';

    return Scaffold(
      backgroundColor: const Color(0xFF090E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Regresar al Catálogo',
        ),
        title: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Portal Transaccional',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                ),
                Text(
                  'Datos de Pago • ${product.companiaDetectada}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.shield_rounded, size: 13, color: Color(0xFF34D399)),
                  SizedBox(width: 5),
                  Text(
                    '2FA Activo',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF34D399)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Luces ambientales de fondo estilo fintech (Aura de luz)
          Positioned(
            top: -100,
            left: MediaQuery.of(context).size.width * 0.2,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: brandColor.withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: MediaQuery.of(context).size.width * 0.2,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981).withOpacity(0.08),
              ),
            ),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isDesktop ? 600 : 500),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF111C2E), Color(0xFF17243B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: brandColor.withOpacity(0.38), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.55),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                      BoxShadow(
                        color: brandColor.withOpacity(0.15),
                        blurRadius: 35,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isDesktop ? 28 : 18),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Barra de Pasos Conectados Ultra-Moderna
                          _buildStepIndicator(brandColor),
                          const SizedBox(height: 22),

                          // 2. Tarjeta Hero del Producto Seleccionado (Diseño Premium)
                          _buildHeroProductCard(product, brandColor),
                          const SizedBox(height: 26),

                          // 3. Título de Sección con Icono
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: brandColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: brandColor.withOpacity(0.4)),
                                ),
                                child: Icon(Icons.edit_note_rounded, size: 18, color: brandColor),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Datos del Destinatario',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    Text(
                                      isTelefonia
                                          ? 'Verifica los 10 dígitos del celular a recargar'
                                          : 'Verifica la referencia o contrato de tu recibo',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // 4. Campo 1: Referencia o Número de Teléfono
                          _buildCustomInput(
                            controller: _referenceController,
                            label: isTelefonia
                                ? 'Número Celular a Recargar (10 dígitos)'
                                : 'Referencia / Código de Servicio / Contrato',
                            hint: isTelefonia ? 'ej. 5512345678' : 'ej. 019283746501',
                            prefixIcon: isTelefonia ? Icons.phone_android_rounded : Icons.qr_code_rounded,
                            keyboardType: isTelefonia ? TextInputType.phone : TextInputType.text,
                            brandColor: brandColor,
                            maxLength: isTelefonia ? 10 : null,
                            inputFormatters: isTelefonia
                                ? [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ]
                                : null,
                            validator: (val) => Validators.reference(
                              val,
                              tipoReferencia: isTelefonia ? 'TELEFONIA' : null,
                              productName: product.nombre,
                            ),
                            extraAction: isTelefonia
                                ? InkWell(
                                    onTap: () {
                                      final cleanPhone = userPhone.length > 10
                                          ? userPhone.substring(0, 10)
                                          : userPhone;
                                      _referenceController.text = cleanPhone;
                                      setState(() {});
                                    },
                                    borderRadius: BorderRadius.circular(6),
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: brandColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: brandColor.withOpacity(0.35)),
                                      ),
                                      child: Text(
                                        'Mi número',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: brandColor,
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 16),

                          // 5. Campo 2: Teléfono de Notificación y Comprobante SMS
                          _buildCustomInput(
                            controller: _phoneController,
                            label: 'Teléfono para Recibir Comprobante y SMS',
                            hint: '5512345678',
                            prefixIcon: Icons.mark_email_read_rounded,
                            keyboardType: TextInputType.phone,
                            brandColor: brandColor,
                            maxLength: 10,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            validator: Validators.phone,
                          ),
                          const SizedBox(height: 16),

                          // 6. Campo 3: Monto
                          _buildCustomInput(
                            controller: _amountController,
                            label: 'Importe del Pago (\$ MXN)',
                            hint: '20.00',
                            prefixIcon: Icons.attach_money_rounded,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            readOnly: product.precio > 0,
                            brandColor: brandColor,
                            validator: Validators.amount,
                            suffixText: 'Tarifa Fija Oficial',
                          ),
                          const SizedBox(height: 20),

                          // 7. Desglose Financiero Transparente
                          _buildFinancialBreakdown(product, brandColor),
                          const SizedBox(height: 22),

                          // 8. Mensaje de Error si la validación falla
                          if (_validationError != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded, color: Color(0xFFF87171), size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _validationError!,
                                      style: const TextStyle(
                                        color: Color(0xFFFCA5A5),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],

                          // 9. Botón Principal con Efecto Shimmer Fintech
                          Container(
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF10B981), Color(0xFF059669)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF10B981).withOpacity(0.35),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _isValidating ? null : _handleValidateAndProceed,
                                borderRadius: BorderRadius.circular(16),
                                child: Center(
                                  child: _isValidating
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                        )
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.lock_rounded, size: 18, color: Colors.white),
                                            const SizedBox(width: 8),
                                            Text(
                                              product.precio > 0
                                                  ? 'Continuar al Pago (${Formatters.formatCurrency(product.precio)})'
                                                  : 'Continuar al Proceso de Pago',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 10. Botón Cancelar
                          Center(
                            child: TextButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_rounded, size: 14, color: AppColors.textMuted),
                              label: const Text(
                                'Regresar al Catálogo',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 11. Insignias de Confianza GestoPago
                          _buildTrustFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Conector de pasos interactivo
  Widget _buildStepIndicator(Color brandColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1828).withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          // Paso 1: Activo
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [brandColor, brandColor.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.edit_rounded, size: 12, color: Colors.white),
                SizedBox(width: 4),
                Text(
                  '1. Datos',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Línea conectora
          Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [brandColor, Colors.white.withOpacity(0.15)],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Paso 2: Pendiente
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.security_rounded, size: 12, color: Color(0xFF94A3B8)),
                SizedBox(width: 4),
                Text(
                  '2. 2FA y Pago',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Tarjeta del producto de diseño superior
  Widget _buildHeroProductCard(dynamic product, Color brandColor) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F1829),
            brandColor.withOpacity(0.16),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: brandColor.withOpacity(0.45), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: brandColor.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Logotipo Grande
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: brandColor.withOpacity(0.4),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ProviderLogoWidget(
              productName: product.nombre,
              logoUrl: product.logoUrl,
              category: product.categoria,
              size: 68,
            ),
          ),
          const SizedBox(width: 16),

          // Detalles y Precio
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: brandColor.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: brandColor.withOpacity(0.45)),
                      ),
                      child: Text(
                        product.companiaDetectada.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: brandColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        product.categoria,
                        style: const TextStyle(fontSize: 10, color: Color(0xFFCBD5E1), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  product.nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded, size: 14, color: Color(0xFF10B981)),
                    const SizedBox(width: 4),
                    const Text(
                      'Acreditación inmediata 24/7',
                      style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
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

  /// Entrada de texto estilizada con glassmorphism
  Widget _buildCustomInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    required TextInputType keyboardType,
    required Color brandColor,
    String? Function(String?)? validator,
    bool readOnly = false,
    Widget? extraAction,
    String? suffixText,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFE2E8F0),
                ),
              ),
            ),
            if (extraAction != null) ...[
              const SizedBox(width: 8),
              extraAction,
            ],
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F1728).withOpacity(0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.2),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            buildCounter: maxLength != null
                ? (_, {required currentLength, required isFocused, maxLength}) => null
                : null,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: readOnly ? const Color(0xFF34D399) : Colors.white,
            ),
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              prefixIcon: Container(
                margin: const EdgeInsets.only(left: 10, right: 10),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: brandColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(prefixIcon, color: brandColor, size: 18),
              ),
              suffixIcon: suffixText != null
                  ? Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          suffixText,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            ),
          ),
        ),
      ],
    );
  }

  /// Desglose financiero transparente
  Widget _buildFinancialBreakdown(dynamic product, Color brandColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Subtotal del servicio',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                product.precio > 0 ? Formatters.formatCurrency(product.precio) : 'Monto abierto',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Expanded(
                child: Text(
                  'Comisión por servicio GestoPago',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ),
              SizedBox(width: 8),
              Text(
                '\$0.00 (Gratis)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF10B981)),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Colors.white12, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total a Debitar',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              Text(
                product.precio > 0 ? Formatters.formatCurrency(product.precio) : 'Monto abierto',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Insignias de confianza en el pie
  Widget _buildTrustFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: const [
          _FooterBadge(icon: Icons.shield_rounded, title: 'Cifrado SSL 256-bit'),
          _FooterBadge(icon: Icons.bolt_rounded, title: 'Acreditación 24/7'),
          _FooterBadge(icon: Icons.receipt_long_rounded, title: 'Folio Oficial'),
        ],
      ),
    );
  }
}

class _FooterBadge extends StatelessWidget {
  final IconData icon;
  final String title;

  const _FooterBadge({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF38BDF8)),
        const SizedBox(width: 5),
        Text(
          title,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }
}
