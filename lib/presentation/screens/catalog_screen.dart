import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/provider_logos.dart';
import '../../data/models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../widgets/product_detail_modal.dart';
import '../widgets/provider_logo_widget.dart';
import '../widgets/responsive_layout.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  void _onSelectProduct(BuildContext context, ProductModel product) {
    ProductDetailModal.show(context, product);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) {
      return 'Buenos días';
    } else if (hour >= 12 && hour < 19) {
      return 'Buenas tardes';
    } else {
      return 'Buenas noches';
    }
  }

  Color _getCategoryAccent(String category, String name) {
    final lower = '${category.toLowerCase()} ${name.toLowerCase()}';
    if (lower.contains('luz') || lower.contains('cfe') || lower.contains('electricidad')) {
      return const Color(0xFFF59E0B);
    }
    if (lower.contains('agua') || lower.contains('sacmex') || lower.contains('drenaje')) {
      return const Color(0xFF06B6D4);
    }
    if (lower.contains('recarga') || lower.contains('telcel') || lower.contains('movil') || lower.contains('at&t') || lower.contains('movistar') || lower.contains('unefon') || lower.contains('bait')) {
      return const Color(0xFF10B981);
    }
    if (lower.contains('afore') || lower.contains('sar') || lower.contains('finanz') || lower.contains('banco')) {
      return const Color(0xFF8B5CF6);
    }
    if (lower.contains('gas') || lower.contains('naturgy')) {
      return const Color(0xFFF97316);
    }
    if (lower.contains('tv') || lower.contains('cable') || lower.contains('internet') || lower.contains('izzi') || lower.contains('totalplay') || lower.contains('sky') || lower.contains('dish')) {
      return const Color(0xFF38BDF8);
    }
    return const Color(0xFF0284C7);
  }

  IconData _getCategoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('luz') || lower.contains('cfe') || lower.contains('electricidad')) {
      return Icons.bolt_rounded;
    }
    if (lower.contains('agua') || lower.contains('sacmex')) {
      return Icons.water_drop_rounded;
    }
    if (lower.contains('telef') || lower.contains('recarga') || lower.contains('movil') || lower.contains('telcel')) {
      return Icons.phone_android_rounded;
    }
    if (lower.contains('afore') || lower.contains('sar') || lower.contains('finan')) {
      return Icons.account_balance_rounded;
    }
    if (lower.contains('tv') || lower.contains('cable') || lower.contains('internet')) {
      return Icons.wifi_rounded;
    }
    if (lower.contains('gas')) {
      return Icons.local_fire_department_rounded;
    }
    if (lower.contains('tienda') || lower.contains('departamental') || lower.contains('coppel')) {
      return Icons.shopping_bag_rounded;
    }
    if (lower.contains('entreten') || lower.contains('streaming') || lower.contains('spotify')) {
      return Icons.play_circle_fill_rounded;
    }
    return Icons.apps_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final account = auth.currentAccount;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    int crossAxisCount = 1;
    if (isDesktop) {
      crossAxisCount = 3;
    } else if (isTablet) {
      crossAxisCount = 2;
    }

    final hasActiveFilter = catalog.selectedCategory != 'Todos' ||
        catalog.selectedCompany != 'Todas' ||
        catalog.searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF090E17),
      body: RefreshIndicator(
        onRefresh: () async {
          final token = auth.currentUser?.token;
          await catalog.loadCatalog(token: token, forceRefresh: true);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Hero Banner Dinámico Fintech Ultra-Profesional
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(isDesktop ? 20 : 12, 14, isDesktop ? 20 : 12, 10),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D1829), Color(0xFF13243C), Color(0xFF1A3356)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF0284C7).withOpacity(0.4),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0284C7).withOpacity(0.16),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        // Círculo de luz decorativo de fondo
                        Positioned(
                          right: -30,
                          top: -30,
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFF0284C7).withOpacity(0.22),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),

                        Padding(
                          padding: EdgeInsets.all(isDesktop ? 22 : 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Fila Superior: Saludo y Titular
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Logo corporativo GestoPago
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF0284C7).withOpacity(0.45),
                                          blurRadius: 12,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.asset(
                                        'assets/logos/gestopago_logo.jpg',
                                        width: 44,
                                        height: 44,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                                            ),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: const Icon(Icons.payment_rounded, color: Colors.white, size: 24),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Saludo y Titular
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          spacing: 8,
                                          runSpacing: 4,
                                          children: [
                                            Text(
                                              '${_getGreeting()}, ${auth.currentUser?.nombreCliente.split(' ').first ?? 'Paola'} 👋',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w900,
                                                color: Colors.white,
                                                letterSpacing: -0.4,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF10B981).withOpacity(0.18),
                                                borderRadius: BorderRadius.circular(20),
                                                border: Border.all(color: const Color(0xFF10B981).withOpacity(0.5)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: const [
                                                  Icon(Icons.shield_rounded, size: 12, color: Color(0xFF34D399)),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    '2FA ACTIVO',
                                                    style: TextStyle(
                                                      fontSize: 9.5,
                                                      fontWeight: FontWeight.w900,
                                                      color: Color(0xFF34D399),
                                                      letterSpacing: 0.5,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        const Text(
                                          'Portal Transaccional Corporativo • Pasarela Oficial GestoPago México',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFF93C5FD),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // 3 Tarjetas de Garantías y Estado Transaccional distribuidas equitativamente
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final isWide = constraints.maxWidth >= 700;
                                  final card1 = _buildFintechMetricCapsule(
                                    icon: Icons.bolt_rounded,
                                    iconColor: const Color(0xFF38BDF8),
                                    title: 'ACREDITACIÓN 24/7',
                                    value: 'Tiempo Real (0s - 2min)',
                                    valueColor: Colors.white,
                                    badge: 'INSTANTÁNEA',
                                    subtitle: 'Sin comisiones ocultas',
                                  );

                                  final card2 = _buildFintechMetricCapsule(
                                    icon: Icons.verified_user_rounded,
                                    iconColor: const Color(0xFF10B981),
                                    title: 'SEGURIDAD BANCARIA',
                                    value: 'Protección OTP 2FA',
                                    valueColor: const Color(0xFF34D399),
                                    badge: 'VERIFICADA',
                                    subtitle: 'Cifrado de extremo a extremo',
                                  );

                                  final card3 = _buildFintechMetricCapsule(
                                    icon: Icons.domain_rounded,
                                    iconColor: const Color(0xFFA78BFA),
                                    title: 'RED OFICIAL MÉXICO',
                                    value: '${catalog.allProducts.length} Servicios Conectados',
                                    valueColor: const Color(0xFFC4B5FD),
                                    badge: 'OFICIALES',
                                    subtitle: 'CFE, Telcel, Izzi, SACMEX...',
                                  );

                                  if (isWide) {
                                    return Row(
                                      children: [
                                        Expanded(child: card1),
                                        const SizedBox(width: 12),
                                        Expanded(child: card2),
                                        const SizedBox(width: 12),
                                        Expanded(child: card3),
                                      ],
                                    );
                                  } else {
                                    return Column(
                                      children: [
                                        card1,
                                        const SizedBox(height: 8),
                                        card2,
                                        const SizedBox(height: 8),
                                        card3,
                                      ],
                                    );
                                  }
                                },
                              ),

                              const SizedBox(height: 16),
                              Divider(color: Colors.white.withOpacity(0.08), height: 1),
                              const SizedBox(height: 14),

                              // Accesos Rápidos Populares (1-Click Shortcut)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.flash_on_rounded, size: 14, color: Color(0xFFF59E0B)),
                                      SizedBox(width: 6),
                                      Text(
                                        'SERVICIOS MÁS SOLICITADOS:',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF94A3B8),
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        _buildQuickAccessChip(
                                          title: 'CFE Luz',
                                          icon: Icons.bolt_rounded,
                                          color: const Color(0xFF006847),
                                          isSelected: catalog.selectedCompany == 'CFE',
                                          onTap: () => catalog.setCompany(catalog.selectedCompany == 'CFE' ? 'Todas' : 'CFE'),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildQuickAccessChip(
                                          title: 'Telcel',
                                          icon: Icons.phone_android_rounded,
                                          color: const Color(0xFF002F6C),
                                          isSelected: catalog.selectedCompany == 'Telcel',
                                          onTap: () => catalog.setCompany(catalog.selectedCompany == 'Telcel' ? 'Todas' : 'Telcel'),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildQuickAccessChip(
                                          title: 'Movistar',
                                          icon: Icons.cell_tower_rounded,
                                          color: const Color(0xFF019BDE),
                                          isSelected: catalog.selectedCompany == 'Movistar',
                                          onTap: () => catalog.setCompany(catalog.selectedCompany == 'Movistar' ? 'Todas' : 'Movistar'),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildQuickAccessChip(
                                          title: 'Agua Potable (SACMEX)',
                                          icon: Icons.water_drop_rounded,
                                          color: const Color(0xFF0891B2),
                                          isSelected: catalog.selectedCompany == 'Agua Potable',
                                          onTap: () => catalog.setCompany(catalog.selectedCompany == 'Agua Potable' ? 'Todas' : 'Agua Potable'),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildQuickAccessChip(
                                          title: 'Internet & TV (Izzi/Telmex)',
                                          icon: Icons.wifi_rounded,
                                          color: const Color(0xFFE20074),
                                          isSelected: catalog.selectedCategory == 'Internet & TV',
                                          onTap: () => catalog.setCategory(catalog.selectedCategory == 'Internet & TV' ? 'Todos' : 'Internet & TV'),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildQuickAccessChip(
                                          title: 'Naturgy Gas',
                                          icon: Icons.local_fire_department_rounded,
                                          color: const Color(0xFFEA580C),
                                          isSelected: catalog.selectedCompany == 'Gas Natural',
                                          onTap: () => catalog.setCompany(catalog.selectedCompany == 'Gas Natural' ? 'Todas' : 'Gas Natural'),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildQuickAccessChip(
                                          title: 'AFORE Aportaciones',
                                          icon: Icons.account_balance_rounded,
                                          color: const Color(0xFF7C3AED),
                                          isSelected: catalog.selectedCategory == 'AFORE',
                                          onTap: () => catalog.setCategory(catalog.selectedCategory == 'AFORE' ? 'Todos' : 'AFORE'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 2. Buscador y Filtros Inteligentes
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 20 : 12, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Barra de búsqueda Glassmorphic con contador en vivo
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F1A2C),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: catalog.searchQuery.isNotEmpty
                              ? const Color(0xFF0284C7)
                              : Colors.white.withOpacity(0.12),
                          width: 1.3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: catalog.searchQuery.isNotEmpty
                                ? const Color(0xFF0284C7).withOpacity(0.2)
                                : Colors.black.withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Contenedor iluminado de la lupa
                          Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0284C7).withOpacity(0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.search_rounded,
                              color: Color(0xFF38BDF8),
                              size: 18,
                            ),
                          ),

                          // Campo de entrada de texto
                          Expanded(
                            child: TextField(
                              onChanged: (val) => catalog.setSearchQuery(val),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Buscar por servicio, empresa o recarga (ej. Telcel, CFE, Izzi, SACMEX, Megacable)...',
                                hintStyle: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),

                          // Contador en tiempo real y botón de limpiar
                          if (catalog.searchQuery.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${catalog.products.length} encontrados',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF38BDF8),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                              tooltip: 'Borrar búsqueda',
                              onPressed: () => catalog.setSearchQuery(''),
                            ),
                          ] else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${catalog.allProducts.length} servicios',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Carrusel de Categorías con Conteo en Tiempo Real
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: catalog.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = catalog.categories[index];
                          final isSelected = cat == catalog.selectedCategory;
                          final icon = _getCategoryIcon(cat);
                          final count = catalog.getCountForCategory(cat);

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => catalog.setCategory(cat),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF0284C7) : const Color(0xFF0F1728),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF38BDF8) : Colors.white.withOpacity(0.12),
                                    width: isSelected ? 1.4 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      icon,
                                      size: 14,
                                      color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      cat,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.white.withOpacity(0.25)
                                            : Colors.white.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Fila de Compañías / Proveedores Oficiales
                    Row(
                      children: [
                        const Icon(Icons.apartment_rounded, size: 14, color: Color(0xFF38BDF8)),
                        const SizedBox(width: 6),
                        const Text(
                          'Filtrar por Empresa Proveedora:',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF38BDF8),
                            letterSpacing: 0.3,
                          ),
                        ),
                        if (catalog.selectedCompany != 'Todas') ...[
                          const Spacer(),
                          InkWell(
                            onTap: () => catalog.setCompany('Todas'),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              child: Row(
                                children: const [
                                  Icon(Icons.clear_rounded, size: 12, color: Color(0xFFF87171)),
                                  SizedBox(width: 4),
                                  Text(
                                    'Ver todas las empresas',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFF87171),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Carrusel de Proveedor / Compañía con insignias de color
                    SizedBox(
                      height: 35,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: catalog.companies.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final comp = catalog.companies[index];
                          final isSelected = comp == catalog.selectedCompany;
                          final brandColor = ProviderLogos.getBrandColor(comp);
                          final count = catalog.getCountForCompany(comp);

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => catalog.setCompany(comp),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isSelected ? brandColor : const Color(0xFF0F1728),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected ? Colors.white.withOpacity(0.4) : brandColor.withOpacity(0.35),
                                    width: isSelected ? 1.4 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 13,
                                      color: isSelected ? Colors.white : brandColor,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      comp,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '($count)',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected ? Colors.white.withOpacity(0.85) : const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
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

            // 3. Encabezado de Sección de Resultados con Filtro Activo
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'SERVICIOS Y RECARGAS OFICIALES (${catalog.products.length})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFE2E8F0),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (hasActiveFilter)
                      InkWell(
                        onTap: () => catalog.resetFilters(),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.filter_alt_off_rounded, size: 13, color: Color(0xFFF87171)),
                              SizedBox(width: 5),
                              Text(
                                'Restablecer Filtros',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFF87171),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 4. Grid de Tarjetas de Productos (Diseño Compacto y Profesional)
            if (catalog.isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: AppColors.primary),
                      SizedBox(height: 16),
                      Text(
                        'Cargando servicios oficiales de GestoPago...',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              )
            else if (catalog.products.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off_rounded, size: 48, color: Color(0xFF64748B)),
                      const SizedBox(height: 12),
                      const Text(
                        'No se encontraron servicios con esos filtros',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Intenta restablecer los filtros para ver todos los servicios disponibles.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => catalog.resetFilters(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Restablecer Filtros'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(isDesktop ? 20 : 12, 8, isDesktop ? 20 : 12, 32),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    // Altura fija perfecta calculada para evitar RenderFlex overflow en cualquier pantalla móvil
                    mainAxisExtent: isDesktop ? 195 : (isTablet ? 190 : 185),
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = catalog.products[index];
                      return _buildProductCard(context, product);
                    },
                    childCount: catalog.products.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Tarjeta de Producto Ultra-Profesional y Compacta
  Widget _buildProductCard(BuildContext context, ProductModel product) {
    final brandColor = ProviderLogos.getBrandColor(product.nombre);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF10192A), Color(0xFF16233B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: brandColor.withOpacity(0.38),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: brandColor.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onSelectProduct(context, product),
            splashColor: brandColor.withOpacity(0.15),
            highlightColor: brandColor.withOpacity(0.08),
            child: Stack(
              children: [
                // Línea superior de acento con color oficial de la marca
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          brandColor.withOpacity(0.1),
                          brandColor,
                          brandColor.withOpacity(0.1),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Encabezado: Logotipo + Marca + Título
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Logotipo Nítido y Proporcionado
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: brandColor.withOpacity(0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ProviderLogoWidget(
                              productName: product.nombre,
                              logoUrl: product.logoUrl,
                              category: product.categoria,
                              size: 50,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Información del Proveedor y Título
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                      decoration: BoxDecoration(
                                        color: brandColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: brandColor.withOpacity(0.4)),
                                      ),
                                      child: Text(
                                        product.companiaDetectada.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                          color: brandColor,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        product.categoria,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF94A3B8),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  product.nombre,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Descripción informativa limpia
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          product.descripcion?.isNotEmpty == true
                              ? product.descripcion!
                              : 'Acreditación instantánea 24/7 y confirmación por 2FA.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                            height: 1.25,
                          ),
                        ),
                      ),

                      // Micro-Garantías Transaccionales
                      Row(
                        children: [
                          _buildMicroBadge(
                            icon: Icons.bolt_rounded,
                            label: 'Inmediato',
                            color: const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 6),
                          _buildMicroBadge(
                            icon: Icons.shield_rounded,
                            label: 'Seguridad 2FA',
                            color: const Color(0xFF38BDF8),
                          ),
                          const SizedBox(width: 6),
                          _buildMicroBadge(
                            icon: Icons.verified_rounded,
                            label: 'Oficial',
                            color: const Color(0xFFA855F7),
                          ),
                        ],
                      ),

                      // Pie: Importe y Botón de Acción
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'IMPORTE',
                                style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 0.6,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                product.precio > 0
                                    ? Formatters.formatCurrency(product.precio)
                                    : 'Monto Abierto',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w900,
                                  color: product.precio > 0
                                      ? const Color(0xFF34D399)
                                      : const Color(0xFF38BDF8),
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),

                          // Botón Pill Moderno
                          Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0284C7).withOpacity(0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _onSelectProduct(context, product),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Text(
                                        'Ver / Pagar',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFintechMetricCapsule({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required Color valueColor,
    required String badge,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.28),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: iconColor.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 7.5,
                          fontWeight: FontWeight.w900,
                          color: iconColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: valueColor,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessChip({
    required String title,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.3) : const Color(0xFF0F1A2C),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.white.withOpacity(0.1),
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: isSelected ? Colors.white : color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFFE2E8F0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMicroBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
