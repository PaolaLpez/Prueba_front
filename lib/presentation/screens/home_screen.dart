import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/history_provider.dart';
import '../widgets/recharge_balance_modal.dart';
import 'catalog_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'admin_users_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;
  bool _isBalanceVisible = true;

  List<Widget> _getScreens(bool isAdmin) {
    if (isAdmin) {
      return const [
        CatalogScreen(),
        AdminUsersScreen(),
        HistoryScreen(),
        ProfileScreen(),
      ];
    }
    return const [
      CatalogScreen(),
      HistoryScreen(),
      ProfileScreen(),
    ];
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      final token = auth.currentUser?.token;
      final clienteId = auth.currentUser?.clienteId ?? 3;

      await auth.loadClientProfile();
      await auth.refreshAccountBalance();

      if (mounted) {
        context.read<CatalogProvider>().loadCatalog(token: token, forceRefresh: true);
        context.read<HistoryProvider>().loadHistory(
          clienteId,
          token: token,
          accountNumber: auth.currentAccount?.numeroCuenta,
        );
      }
    });
  }

  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
    final auth = context.read<AuthProvider>();
    auth.refreshAccountBalance();
    final isAdmin = auth.isAdmin;
    final clienteId = auth.currentUser?.clienteId ?? (isAdmin ? 99 : 3);
    final accNum = auth.currentAccount?.numeroCuenta ?? auth.currentUser?.numeroCuenta;

    if (isAdmin) {
      if (index == 0) {
        context.read<CatalogProvider>().loadCatalog(token: auth.currentUser?.token);
      } else if (index == 1) {
        auth.fetchAllUsers();
      } else if (index == 2) {
        context.read<HistoryProvider>().loadHistory(
          clienteId,
          token: auth.currentUser?.token,
          accountNumber: accNum,
        );
      }
    } else {
      if (index == 0) {
        context.read<CatalogProvider>().loadCatalog(token: auth.currentUser?.token);
      } else if (index == 1) {
        context.read<HistoryProvider>().loadHistory(
          clienteId,
          token: auth.currentUser?.token,
          accountNumber: accNum,
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131D2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        title: Row(
          children: const [
            Icon(Icons.logout_rounded, color: Color(0xFFF87171), size: 22),
            SizedBox(width: 10),
            Text('Cerrar Sesión', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          '¿Estás segura de que deseas salir del portal transaccional?',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Sí, Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<HistoryProvider>().clearHistory();
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final showSidebar = screenWidth >= 768;
    final auth = context.watch<AuthProvider>();

    // Si la sesión caducó o no está autenticado, redirigir de inmediato al Login sin mostrar pantallas previas
    if (!auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AuthProvider.navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });
      return const Scaffold(
        backgroundColor: Color(0xFF090E17),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF0284C7)),
        ),
      );
    }

    final account = auth.currentAccount;
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF090E17),
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: const Color(0xFF0D1424),
        elevation: 0,
        titleSpacing: showSidebar ? 24 : 10,
        title: Row(
          children: [
            // Logo de marca GestoPago oficial
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/logos/gestopago_logo.jpg',
                width: showSidebar ? 36 : 32,
                height: showSidebar ? 36 : 32,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                    ),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.payment_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Flexible(
                        child: Text(
                          'GestoPago',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.3),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.verified_rounded, size: 13, color: Color(0xFF38BDF8)),
                      if (auth.isAdmin) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFF59E0B), width: 0.8),
                          ),
                          child: const Text(
                            'ADMIN',
                            style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: Color(0xFFFCD34D)),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const Text(
                    'Portal Transaccional',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 9.5, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            if (screenWidth >= 950) ...[
              const SizedBox(width: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.circle, size: 8, color: Color(0xFF34D399)),
                    SizedBox(width: 6),
                    Text(
                      'Sistema en Línea • Acreditación Activa',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF34D399),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          // Saldo disponible compacto visible en móvil (tocar para recargar saldo)
          if (!showSidebar)
            InkWell(
              onTap: !auth.isAdmin ? () => showRechargeBalanceModal(context) : null,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 2),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF10B981).withOpacity(0.35)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF34D399), size: 12),
                    const SizedBox(width: 4),
                    Text(
                      auth.isAdmin
                          ? Formatters.formatCurrency(
                              (account != null && account.numeroCuenta.startsWith('9999'))
                                  ? account.saldoDisponible
                                  : 100000.00,
                            )
                          : (account != null ? Formatters.formatCurrency(account.saldoDisponible) : '\$0.00'),
                      style: const TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                    if (!auth.isAdmin) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.add_circle_rounded, color: Color(0xFF34D399), size: 13),
                    ],
                  ],
                ),
              ),
            ),

          // Botón de sincronización rápida del catálogo
          IconButton(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: const EdgeInsets.all(6),
            icon: const Icon(Icons.sync_rounded, color: Color(0xFF38BDF8), size: 19),
            tooltip: 'Sincronizar Catálogo y Estado',
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final token = auth.currentUser?.token;
              final isAdmin = auth.isAdmin;
              final clienteId = auth.currentUser?.clienteId ?? (isAdmin ? 99 : 3);
              final accNum = auth.currentAccount?.numeroCuenta ?? auth.currentUser?.numeroCuenta;
              await auth.refreshAccountBalance();
              if (context.mounted) {
                await context.read<HistoryProvider>().loadHistory(clienteId, token: token, accountNumber: accNum);
                await context.read<CatalogProvider>().loadCatalog(token: token, forceRefresh: true);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: const [
                        Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 22),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Catálogo y servicios actualizados en tiempo real',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: const Color(0xFF064E3B),
                    behavior: SnackBarBehavior.floating,
                    elevation: 10,
                    duration: const Duration(seconds: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFF34D399), width: 1.5),
                    ),
                  ),
                );
              }
            },
          ),

          // Botón de Cerrar Sesión
          IconButton(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: const EdgeInsets.all(6),
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF94A3B8), size: 19),
            tooltip: 'Cerrar Sesión',
            onPressed: _handleLogout,
          ),
          SizedBox(width: showSidebar ? 12 : 6),
        ],
      ),
      body: Row(
        children: [
          // Sidebar Premium de Escritorio
          if (showSidebar)
            _buildCustomSidebar(context, auth, account, user, screenWidth),

          // Pantalla activa seleccionada
          Expanded(
            child: _getScreens(auth.isAdmin)[_currentIndex.clamp(0, _getScreens(auth.isAdmin).length - 1)],
          ),
        ],
      ),
      bottomNavigationBar: showSidebar
          ? null
          : NavigationBar(
              selectedIndex: _currentIndex.clamp(0, (auth.isAdmin ? 4 : 3) - 1),
              onDestinationSelected: _onTabChanged,
              backgroundColor: const Color(0xFF0F172A),
              indicatorColor: const Color(0xFF0284C7).withOpacity(0.25),
              destinations: auth.isAdmin
                  ? const [
                      NavigationDestination(
                        icon: Icon(Icons.grid_view_rounded, color: Color(0xFF94A3B8)),
                        selectedIcon: Icon(Icons.grid_view_rounded, color: Color(0xFF38BDF8)),
                        label: 'Catálogo',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF94A3B8)),
                        selectedIcon: Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF38BDF8)),
                        label: 'Usuarios',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.history_rounded, color: Color(0xFF94A3B8)),
                        selectedIcon: Icon(Icons.history_rounded, color: Color(0xFF38BDF8)),
                        label: 'Historial',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.account_balance_rounded, color: Color(0xFF94A3B8)),
                        selectedIcon: Icon(Icons.account_balance_rounded, color: Color(0xFF38BDF8)),
                        label: 'Mi Cuenta',
                      ),
                    ]
                  : const [
                      NavigationDestination(
                        icon: Icon(Icons.grid_view_rounded, color: Color(0xFF94A3B8)),
                        selectedIcon: Icon(Icons.grid_view_rounded, color: Color(0xFF38BDF8)),
                        label: 'Catálogo',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.history_rounded, color: Color(0xFF94A3B8)),
                        selectedIcon: Icon(Icons.history_rounded, color: Color(0xFF38BDF8)),
                        label: 'Historial',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.account_balance_rounded, color: Color(0xFF94A3B8)),
                        selectedIcon: Icon(Icons.account_balance_rounded, color: Color(0xFF38BDF8)),
                        label: 'Mi Cuenta',
                      ),
                    ],
            ),
    );
  }

  /// Barra lateral personalizada de alta gama
  Widget _buildCustomSidebar(
    BuildContext context,
    AuthProvider auth,
    dynamic account,
    dynamic user,
    double screenWidth,
  ) {
    final catalog = context.watch<CatalogProvider>();
    final sidebarWidth = screenWidth < 1000 ? 220.0 : 255.0;

    return Container(
      width: sidebarWidth,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1424),
        border: Border(
          right: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // Tarjeta de Saldo y Cuenta rápida dentro del Sidebar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF132035), Color(0xFF1A2B45)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF0284C7).withOpacity(0.3), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CUENTA PRINCIPAL',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 0.5,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ACTIVA',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF34D399),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isBalanceVisible
                        ? Formatters.formatCurrency(auth.isAdmin
                            ? ((account != null && account.numeroCuenta.startsWith('9999'))
                                ? account.saldoDisponible
                                : 100000.00)
                            : (account?.saldoDisponible ?? 0.00))
                        : '••••••••',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF10B981),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'No. ${auth.isAdmin ? (account?.numeroCuenta.startsWith('9999') == true ? account!.numeroCuenta : '9999000001') : (account?.numeroCuenta ?? '5730094736')}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Icon(Icons.copy_rounded, size: 12, color: Color(0xFF38BDF8)),
                    ],
                  ),
                  if (!auth.isAdmin) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => showRechargeBalanceModal(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
                          minimumSize: const Size(0, 32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 15),
                        label: const Text(
                          'Recargar Saldo',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Menú de Navegación Principal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'NAVEGACIÓN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withOpacity(0.35),
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          _buildNavItem(
            icon: Icons.grid_view_rounded,
            title: 'Catálogo de Servicios',
            badge: '${catalog.products.length}',
            index: 0,
          ),
          if (auth.isAdmin)
            _buildNavItem(
              icon: Icons.admin_panel_settings_rounded,
              title: 'Gestión Usuarios',
              badge: '${auth.allUsers.where((u) => !u.correo.toLowerCase().contains("mariajacke") && u.numeroCuenta != "9999000002").length}',
              index: 1,
            ),
          _buildNavItem(
            icon: Icons.history_rounded,
            title: 'Historial de Pagos',
            badge: null,
            index: auth.isAdmin ? 2 : 1,
          ),
          _buildNavItem(
            icon: Icons.manage_accounts_rounded,
            title: 'Mi Perfil y Cuenta',
            badge: null,
            index: auth.isAdmin ? 3 : 2,
          ),

          const Spacer(),

          // Banner de Seguridad Transaccional
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1A2C),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.lock_rounded, size: 13, color: Color(0xFF10B981)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cifrado Bancario SSL 256-bit • 2FA Protegido',
                      style: TextStyle(fontSize: 9.5, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tarjeta de Usuario en la base del Sidebar
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0284C7), Color(0xFF0EA5E9)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        (user?.nombreCliente != null && user!.nombreCliente.length >= 2)
                            ? user.nombreCliente.substring(0, 2).toUpperCase()
                            : (auth.isAdmin ? 'AD' : 'PL'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.nombreCliente ?? (auth.isAdmin ? 'Administrador' : 'Paola López'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          user?.correo ?? (auth.isAdmin ? 'mariajacke.mata@gmail.com' : 'lopezpao869@gmail.com'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, size: 16, color: Color(0xFF94A3B8)),
                    tooltip: 'Salir',
                    onPressed: _handleLogout,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required String? badge,
    required int index,
  }) {
    final isSelected = _currentIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onTabChanged(index),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                    )
                  : null,
              color: isSelected ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0284C7).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                      color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white.withOpacity(0.25) : const Color(0xFF0284C7).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : const Color(0xFF38BDF8),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
