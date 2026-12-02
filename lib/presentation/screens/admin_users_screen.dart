import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/mexico_catalog_helper.dart';
import '../../data/models/client_profile_model.dart';
import '../../data/models/transaction_record_model.dart';
import '../../data/services/email_dispatch_service.dart';
import '../../data/services/storage_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/digital_ticket_widget.dart';
import '../widgets/google_authenticator_modal.dart';
import '../widgets/responsive_layout.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'TODOS'; // 'TODOS', 'ACTIVOS', 'INACTIVOS'
  bool _isInitLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      await auth.fetchAllUsers();
      if (mounted) {
        setState(() => _isInitLoaded = true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ClientProfileModel> _filterUsers(List<ClientProfileModel> users) {
    final query = _searchController.text.trim().toLowerCase();
    return users.where((u) {
      final email = u.correo.toLowerCase();
      // El perfil del Administrador (María / mariajacke.mata@gmail.com) no debe salir como usuario ni duplicarse
      if (email == 'mariajacke.mata@gmail.com' ||
          email.contains('mariajacke') ||
          u.numeroCuenta == '9999000002') {
        return false;
      }

      final matchesFilter = _selectedFilter == 'TODOS' ||
          (_selectedFilter == 'ACTIVOS' && u.activo) ||
          (_selectedFilter == 'INACTIVOS' && !u.activo);

      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      final name = u.nombreCompleto.toLowerCase();
      final curp = u.curp.toLowerCase();
      final cuenta = (u.numeroCuenta ?? '').toLowerCase();

      return name.contains(query) ||
          email.contains(query) ||
          curp.contains(query) ||
          cuenta.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    // Excluir de la lista al administrador (María Jackeline Mata) para que no figure como usuario gestionable
    final allUsers = auth.allUsers.where((u) {
      final email = u.correo.toLowerCase();
      if (email == 'mariajacke.mata@gmail.com' ||
          email.contains('mariajacke') ||
          u.numeroCuenta == '9999000002') {
        return false;
      }
      return true;
    }).toList();
    final filteredUsers = _filterUsers(allUsers);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    final totalUsers = allUsers.length;
    final activeUsers = allUsers.where((u) => u.activo).length;
    final inactiveUsers = allUsers.where((u) => !u.activo).length;
    final adminBalance = (auth.currentAccount != null && auth.currentAccount!.numeroCuenta.startsWith('9999'))
        ? auth.currentAccount!.saldoDisponible
        : 100000.0;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await auth.fetchAllUsers();
          await auth.refreshAccountBalance();
        },
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 32 : 16,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Encabezado principal del panel
                _buildHeader(isDesktop),
                const SizedBox(height: 20),

                // 2. Tarjetas de resumen métrico
                _buildStatsCards(
                  totalUsers: totalUsers,
                  activeUsers: activeUsers,
                  inactiveUsers: inactiveUsers,
                  adminBalance: adminBalance,
                  isDesktop: isDesktop,
                ),
                const SizedBox(height: 24),

                // 3. Barra de búsqueda y botón de acción de alta
                _buildSearchAndActions(isDesktop),
                const SizedBox(height: 20),

                // 4. Lista de usuarios
                if (auth.isLoading && !_isInitLoaded)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                else if (filteredUsers.isEmpty)
                  _buildEmptyState()
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredUsers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (ctx, index) {
                      final user = filteredUsers[index];
                      return _buildUserCard(user, isDesktop);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F1E36), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight.withOpacity(0.4)),
            ),
            child: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.primaryLight, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    const Text(
                      'Panel de Control de Administrador',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFF59E0B)),
                      ),
                      child: const Text(
                        'ROL: ADMIN',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFFCD34D)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Gestión de usuarios registrados, altas, bajas lógicas y dispersión de transferencias bancarias en tiempo real.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards({
    required int totalUsers,
    required int activeUsers,
    required int inactiveUsers,
    required double adminBalance,
    required bool isDesktop,
  }) {
    final cards = [
      _buildStatCard('Total Usuarios', '$totalUsers', Icons.people_alt_rounded, const Color(0xFF38BDF8)),
      _buildStatCard('Usuarios Activos', '$activeUsers', Icons.check_circle_rounded, const Color(0xFF10B981)),
      _buildStatCard('Dados de Baja', '$inactiveUsers', Icons.cancel_rounded, const Color(0xFFEF4444)),
      _buildStatCard('Saldo Maestro Admin', Formatters.formatCurrency(adminBalance), Icons.account_balance_wallet_rounded, const Color(0xFFF59E0B)),
    ];

    if (isDesktop) {
      return Row(
        children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: c))).toList(),
      );
    }

    return Column(
      children: [
        Row(children: [Expanded(child: cards[0]), const SizedBox(width: 10), Expanded(child: cards[1])]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: cards[2]), const SizedBox(width: 10), Expanded(child: cards[3])]),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, color: color, size: 17),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndActions(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, correo, CURP o cuenta...',
                    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppColors.textMuted, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFF0F172A),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _showRegisterUserModal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Dar de Alta Usuario', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Chips de filtro
          Row(
            children: [
              const Text('Filtrar:', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              _buildFilterChip('TODOS', 'Todos'),
              const SizedBox(width: 8),
              _buildFilterChip('ACTIVOS', 'Activos'),
              const SizedBox(width: 8),
              _buildFilterChip('INACTIVOS', 'Dados de Baja'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedFilter == value;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white.withOpacity(0.12),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.primaryLight : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(ClientProfileModel user, bool isDesktop) {
    final isActivo = user.activo;
    final initials = (user.nombre.isNotEmpty ? user.nombre[0] : 'U') +
        (user.apellidoPaterno.isNotEmpty ? user.apellidoPaterno[0] : '');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showUserDetailModal(user),
        borderRadius: BorderRadius.circular(18),
        splashColor: AppColors.primary.withOpacity(0.12),
        highlightColor: AppColors.primary.withOpacity(0.06),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF131D2E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isActivo ? const Color(0xFF38BDF8).withOpacity(0.2) : const Color(0xFFEF4444).withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: (isActivo ? AppColors.primary : AppColors.error).withOpacity(0.2),
                    child: Text(
                      initials.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isActivo ? AppColors.primaryLight : const Color(0xFFFCA5A5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Datos del usuario
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user.nombreCompleto,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: (isActivo ? AppColors.success : AppColors.error).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isActivo ? AppColors.success : AppColors.error,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isActivo ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                    size: 10,
                                    color: isActivo ? AppColors.success : AppColors.error,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isActivo ? 'ACTIVO' : 'DADO DE BAJA',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: isActivo ? AppColors.success : const Color(0xFFFCA5A5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.correo} • Tel: ${user.telefonoMovil.isNotEmpty ? user.telefonoMovil : "No registrado"}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'CURP: ${user.curp} • RFC: ${user.rfc}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'monospace'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Saldo de la cuenta del usuario
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Saldo Cuenta', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Formatters.formatCurrency(user.saldoDisponible ?? 0.0),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isActivo ? AppColors.success : AppColors.textMuted,
                          ),
                        ),
                      ),
                      Text(
                        'Cta: ${user.numeroCuenta != null && user.numeroCuenta!.isNotEmpty ? user.numeroCuenta : "Sin cuenta"}',
                        style: const TextStyle(fontSize: 10.5, color: AppColors.primaryLight, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),
              // Pista interactiva para tocar y ver detalles (100% responsiva con Expanded)
              Row(
                children: const [
                  Icon(Icons.touch_app_rounded, size: 14, color: AppColors.primaryLight),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Toca para ver perfil, editar datos o consultar historial',
                      style: TextStyle(fontSize: 11, color: AppColors.primaryLight, fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.primaryLight),
                ],
              ),

              const SizedBox(height: 10),
              const Divider(color: Color(0xFF1E293B), height: 1),
              const SizedBox(height: 12),

              // Botones de acción directa: Dar de Alta / Dar de Baja y Transferir
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _toggleUserStatusDialog(user),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isActivo ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                      side: BorderSide(color: isActivo ? const Color(0xFFEF4444) : const Color(0xFF10B981)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    icon: Icon(isActivo ? Icons.person_off_rounded : Icons.person_add_alt_1_rounded, size: 16),
                    label: Text(
                      isActivo ? 'Dar de Baja' : 'Dar de Alta',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),

                  ElevatedButton.icon(
                    onPressed: isActivo ? () => _showAssignBalanceModal(user) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isActivo ? const Color(0xFF10B981) : Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    icon: const Icon(Icons.add_card_rounded, size: 16),
                    label: const Text('Agregar Saldo', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ),

                  ElevatedButton.icon(
                    onPressed: isActivo ? () => _showTransferModal(user) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isActivo ? const Color(0xFF0284C7) : Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: const Text('Transferir Saldo', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: const [
          Icon(Icons.person_search_rounded, size: 48, color: AppColors.textMuted),
          SizedBox(height: 14),
          Text(
            'No se encontraron usuarios',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          SizedBox(height: 6),
          Text(
            'Prueba modificando los términos de búsqueda o el filtro seleccionado.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Diálogo para Dar de Baja o Dar de Alta a un usuario
  Future<void> _toggleUserStatusDialog(ClientProfileModel user) async {
    final isActivo = user.activo;
    final actionName = isActivo ? 'Dar de Baja' : 'Dar de Alta';
    final actionColor = isActivo ? const Color(0xFFEF4444) : const Color(0xFF10B981);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131D2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: actionColor.withOpacity(0.4)),
        ),
        title: Row(
          children: [
            Icon(isActivo ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded, color: actionColor, size: 24),
            const SizedBox(width: 10),
            Text('$actionName a Usuario', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isActivo
                  ? '¿Estás seguro de que deseas dar de baja a ${user.nombreCompleto}?'
                  : '¿Estás seguro de que deseas reactivar (dar de alta) a ${user.nombreCompleto}?',
              style: const TextStyle(fontSize: 13.5, color: Colors.white, height: 1.4),
            ),
            const SizedBox(height: 10),
            Text(
              isActivo
                  ? '• El usuario no podrá iniciar sesión en la aplicación.\n• Sus cuentas bancarias quedarán en estatus inactivo.\n• Podrás reactivarlo en cualquier momento.'
                  : '• El usuario podrá volver a acceder con sus credenciales.\n• Sus cuentas asociadas se reactivarán para pagos y transferencias.',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: actionColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Confirmar $actionName'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final auth = context.read<AuthProvider>();
      final success = await auth.toggleUserStatus(user.id, !isActivo);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                  color: success ? const Color(0xFF34D399) : const Color(0xFFF87171),
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    success
                        ? '${user.nombreCompleto} ha sido ${isActivo ? "dado de baja exitosamente" : "dado de alta y reactivado"}.'
                        : 'No se pudo actualizar el estatus del usuario.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: success
                ? (isActivo ? const Color(0xFF7F1D1D) : const Color(0xFF064E3B))
                : const Color(0xFF7F1D1D),
            behavior: SnackBarBehavior.floating,
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: success ? (isActivo ? const Color(0xFFEF4444) : const Color(0xFF34D399)) : const Color(0xFFEF4444),
                width: 1.5,
              ),
            ),
          ),
        );
      }
    }
  }

  // Modal para asignar / agregar saldo directamente a un usuario desde el Administrador
  void _showAssignBalanceModal(ClientProfileModel user) {
    final amountController = TextEditingController();
    final conceptController = TextEditingController(text: 'Asignación de saldo por Administrador');
    String? localError;
    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final auth = context.read<AuthProvider>();
          final userAccount = user.numeroCuenta ?? '';
          final currentBal = user.saldoDisponible ?? 0.0;

          return Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.add_card_rounded, color: Color(0xFF10B981), size: 22),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Agregar Saldo a Usuario',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(modalCtx),
                        icon: const Icon(Icons.close, color: AppColors.textMuted),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tarjeta informativa de usuario destino
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFF10B981).withOpacity(0.2),
                          child: const Icon(Icons.person, color: Color(0xFF34D399), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.nombreCompleto, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                              Text(
                                'Cta: ${userAccount.isNotEmpty ? userAccount : "Sin cuenta"} • Saldo actual: ${Formatters.formatCurrency(currentBal)}',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: amountController,
                    label: 'Monto a Agregar (\$ MXN)',
                    hint: '0.00',
                    prefixIcon: Icons.attach_money_rounded,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [100.0, 250.0, 500.0, 1000.0, 2500.0, 5000.0].map((amt) {
                      return InkWell(
                        onTap: () {
                          amountController.text = amt.toStringAsFixed(2);
                          setModalState(() {});
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.35)),
                          ),
                          child: Text(
                            '+ \$${amt.toInt()}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF34D399)),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: conceptController,
                    label: 'Concepto / Motivo',
                    hint: 'ej. Asignación inicial de saldo',
                    prefixIcon: Icons.description_outlined,
                  ),
                  const SizedBox(height: 16),

                  if (localError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Text(localError!, style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12)),
                    ),
                    const SizedBox(height: 16),
                  ],

                  ElevatedButton(
                    onPressed: isProcessing
                        ? null
                        : () async {
                            if (userAccount.isEmpty) {
                              setModalState(() => localError = 'Este usuario no tiene un número de cuenta asignado.');
                              return;
                            }
                            final rawAmount = double.tryParse(amountController.text.trim()) ?? 0.0;
                            if (rawAmount <= 0) {
                              setModalState(() => localError = 'Ingresa un monto válido mayor a \$0.00');
                              return;
                            }

                            setModalState(() {
                              isProcessing = true;
                              localError = null;
                            });

                            final concept = conceptController.text.trim().isNotEmpty
                                ? conceptController.text.trim()
                                : 'Asignación de saldo por Administrador';

                            final result = await auth.assignBalanceToUser(
                              toAccount: userAccount,
                              amount: rawAmount,
                              concept: concept,
                            );

                            if (result != null) {
                              final newBal = (result['nuevoSaldo'] as num?)?.toDouble() ?? (currentBal + rawAmount);
                              final folio = result['folio']?.toString() ?? 'ASIG-${DateTime.now().millisecondsSinceEpoch}';
                              final adminName = auth.currentUser?.nombreCliente ?? 'Administrador GestoPago';

                              final userTx = TransactionRecordModel(
                                id: 'TRX-ASIG-${DateTime.now().millisecondsSinceEpoch}',
                                transaccionId: 'TRX-ASIG-${DateTime.now().millisecondsSinceEpoch}',
                                trace: 'GP-ASIG-${DateTime.now().millisecondsSinceEpoch % 100000}',
                                nombreServicio: 'Abono de Saldo (Admin)',
                                logoUrl: '',
                                fechaOperacion: DateTime.now(),
                                referencia: concept,
                                importe: rawAmount,
                                numeroCuenta: userAccount,
                                estado: 'EXITOSA',
                                telefono: user.telefonoMovil,
                                clienteId: user.id,
                                folio: folio,
                                autorizacion: 'AUT-${(DateTime.now().millisecondsSinceEpoch % 900000) + 100000}',
                                ticket: {
                                  'header': {
                                    'Tipo': 'ASIGNACIÓN DE SALDO ADMINISTRATIVA',
                                    'Emisor': adminName,
                                    'Fecha': DateTime.now().toIso8601String(),
                                  },
                                  'body': {
                                    'Cuenta': userAccount,
                                    'Monto': Formatters.formatCurrency(rawAmount),
                                    'Concepto': concept,
                                    'Folio': folio,
                                    'Estado': 'ACREDITADA',
                                  }
                                },
                              );
                              await StorageService().saveTransaction(userTx);

                              if (mounted) {
                                context.read<HistoryProvider>().addTransactionLocally(userTx, currentIsAdmin: auth.isAdmin);
                              }

                              try {
                                await EmailDispatchService.sendTransferReceivedEmail(
                                  toEmail: user.correo,
                                  toName: user.nombreCompleto,
                                  fromName: adminName,
                                  amount: rawAmount,
                                  toAccount: userAccount,
                                  newBalance: newBal,
                                  concept: concept,
                                );
                              } catch (_) {}

                              if (modalCtx.mounted) {
                                Navigator.pop(modalCtx);
                                _showTransferSuccessDialog(user, rawAmount, {
                                  ...result,
                                  'folioTransferencia': folio,
                                });
                              }
                            } else {
                              setModalState(() {
                                isProcessing = false;
                                localError = auth.errorMessage ?? 'No se pudo asignar el saldo en el servidor.';
                              });
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isProcessing
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 18),
                              SizedBox(width: 8),
                              Text('Agregar Saldo al Usuario', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Modal para realizar transferencia bancaria hacia el usuario con verificación 2FA
  void _showTransferModal(ClientProfileModel user) {
    final amountController = TextEditingController();
    final conceptController = TextEditingController(text: 'Transferencia administrativa');
    String? localError;
    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final auth = context.watch<AuthProvider>();
          final adminBalance = (auth.currentAccount != null && auth.currentAccount!.numeroCuenta.startsWith('9999'))
              ? auth.currentAccount!.saldoDisponible
              : 100000.0;
          final userAccount = user.numeroCuenta ?? '5730094736';

          return Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.send_rounded, color: AppColors.primary, size: 22),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Transferir Saldo a Usuario',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(modalCtx),
                        icon: const Icon(Icons.close, color: AppColors.textMuted),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tarjeta informativa de destino
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary.withOpacity(0.2),
                          child: const Icon(Icons.person, color: AppColors.primaryLight, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.nombreCompleto, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14)),
                              Text('Cuenta: $userAccount • Correo: ${user.correo}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Saldo del Administrador
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tu Saldo Disponible (Admin):', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                      Text(
                        Formatters.formatCurrency(adminBalance),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.success),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Campo Monto
                  CustomTextField(
                    controller: amountController,
                    label: 'Monto a Transferir (\$ MXN)',
                    hint: '0.00',
                    prefixIcon: Icons.attach_money_rounded,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 10),

                  // Botones rápidos de importe
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [100.0, 250.0, 500.0, 1000.0, 2500.0].map((amt) {
                      return InkWell(
                        onTap: () {
                          amountController.text = amt.toStringAsFixed(2);
                          setModalState(() {});
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                          ),
                          child: Text(
                            '+ \$${amt.toInt()}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryLight),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Campo Concepto
                  CustomTextField(
                    controller: conceptController,
                    label: 'Concepto / Motivo de Transferencia',
                    hint: 'ej. Asignación de fondos',
                    prefixIcon: Icons.description_outlined,
                  ),
                  const SizedBox(height: 16),

                  if (localError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Text(localError!, style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12)),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Botón de Continuar hacia Verificación 2FA
                  ElevatedButton(
                    onPressed: isProcessing
                        ? null
                        : () async {
                            final rawAmount = double.tryParse(amountController.text.trim()) ?? 0.0;
                            if (rawAmount <= 0) {
                              setModalState(() => localError = 'Ingresa un monto válido mayor a \$0.00');
                              return;
                            }
                            if (rawAmount > adminBalance) {
                              setModalState(() => localError = 'Saldo insuficiente en tu cuenta de administrador');
                              return;
                            }

                            setModalState(() {
                              isProcessing = true;
                              localError = null;
                            });

                            final adminEmail = auth.currentUser?.correo ?? 'mariajacke.mata@gmail.com';
                            final adminName = auth.currentUser?.nombreCliente ?? 'Maria Jackeline Mata';
                            final concept = conceptController.text.trim().isNotEmpty
                                ? conceptController.text.trim()
                                : 'Transferencia administrativa';

                            // 1. Generar código OTP 2FA de 6 dígitos
                            final otp = (100000 + Random().nextInt(900000)).toString();

                            // 2. Despachar correo de confirmación 2FA al administrador
                            await EmailDispatchService.sendAdminTransfer2FAEmail(
                              adminEmail: adminEmail,
                              adminName: adminName,
                              beneficiaryName: user.nombreCompleto,
                              beneficiaryAccount: userAccount,
                              amount: rawAmount,
                              code: otp,
                              concept: concept,
                            );

                            setModalState(() => isProcessing = false);

                            if (modalCtx.mounted) {
                              Navigator.pop(modalCtx);
                              _showTransfer2FADialog(
                                user: user,
                                amount: rawAmount,
                                concept: concept,
                                expectedOtp: otp,
                                adminEmail: adminEmail,
                                adminName: adminName,
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isProcessing
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.shield_rounded, size: 18),
                              SizedBox(width: 8),
                              Text('Continuar y Solicitar Código 2FA', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Diálogo para ingresar el código 2FA recibido por correo para confirmar la transferencia
  void _showTransfer2FADialog({
    required ClientProfileModel user,
    required double amount,
    required String concept,
    required String expectedOtp,
    required String adminEmail,
    required String adminName,
  }) {
    final otpController = TextEditingController();
    final gaController = TextEditingController();
    String currentExpectedOtp = expectedOtp;
    int currentStep = 1; // 1: Código de correo, 10: Google Authenticator (Web)
    String? localError;
    bool isProcessing = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final auth = context.read<AuthProvider>();
          final userAccount = user.numeroCuenta ?? '5730094736';

          Future<void> executeAdminTransfer() async {
            setDialogState(() {
              isProcessing = true;
              localError = null;
            });

            // 1. Ejecutar transferencia bancaria en el backend/estado
            final result = await auth.transferFunds(
              toAccount: userAccount,
              amount: amount,
              concept: concept,
            );

            if (result != null) {
              final newBal = (user.saldoDisponible ?? 0.0) + amount;
              final folio = result['folio']?.toString() ?? 'TRX-${DateTime.now().millisecondsSinceEpoch}';
              final adminId = auth.currentUser?.clienteId ?? 99;
              final adminAccount = auth.currentAccount?.numeroCuenta ?? '9999000001';

              // 2. Registrar la transferencia en el historial de transacciones del Administrador
              final adminTx = TransactionRecordModel(
                id: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
                transaccionId: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
                trace: 'GP-DISP-${DateTime.now().millisecondsSinceEpoch % 100000}',
                nombreServicio: 'Transferencia a ${user.nombreCompleto}',
                logoUrl: '',
                fechaOperacion: DateTime.now(),
                referencia: userAccount,
                importe: amount,
                numeroCuenta: adminAccount,
                estado: 'EXITOSA',
                telefono: user.telefonoMovil,
                clienteId: adminId,
                folio: folio,
                autorizacion: 'AUT-${(DateTime.now().millisecondsSinceEpoch % 900000) + 100000}',
                ticket: {
                  'header': {
                    'Tipo': 'DISPERSIÓN / TRANSFERENCIA ADMINISTRATIVA',
                    'Emisor': adminName,
                    'Fecha': DateTime.now().toIso8601String(),
                  },
                  'body': {
                    'Beneficiario': user.nombreCompleto,
                    'Cuenta Destino': userAccount,
                    'Monto Transferido': Formatters.formatCurrency(amount),
                    'Concepto': concept,
                    'Folio': folio,
                    'Estado': 'EXITOSA / DISPERSADA',
                  }
                },
              );
              final storage = StorageService();
              await storage.saveTransaction(adminTx);

              // 3. Registrar también la transferencia recibida para el usuario beneficiario
              final userTx = TransactionRecordModel(
                id: 'TRX-REC-${DateTime.now().millisecondsSinceEpoch}',
                transaccionId: 'TRX-REC-${DateTime.now().millisecondsSinceEpoch}',
                trace: 'GP-REC-${DateTime.now().millisecondsSinceEpoch % 100000}',
                nombreServicio: 'Transferencia Recibida (Admin)',
                logoUrl: '',
                fechaOperacion: DateTime.now(),
                referencia: concept,
                importe: amount,
                numeroCuenta: userAccount,
                estado: 'EXITOSA',
                telefono: user.telefonoMovil,
                clienteId: user.id,
                folio: folio,
                autorizacion: 'AUT-${(DateTime.now().millisecondsSinceEpoch % 900000) + 100000}',
                ticket: {
                  'header': {
                    'Tipo': 'TRANSFERENCIA RECIBIDA',
                    'Emisor': adminName,
                    'Fecha': DateTime.now().toIso8601String(),
                  },
                  'body': {
                    'Cuenta': userAccount,
                    'Monto': Formatters.formatCurrency(amount),
                    'Concepto': concept,
                    'Folio': folio,
                    'Estado': 'ACREDITADA',
                  }
                },
              );
              await storage.saveTransaction(userTx);

              // Reflejar de inmediato en HistoryProvider con aislamiento estricto de roles
              if (mounted) {
                final auth = context.read<AuthProvider>();
                context.read<HistoryProvider>().addTransactionLocally(adminTx, currentIsAdmin: auth.isAdmin);
                context.read<HistoryProvider>().addTransactionLocally(userTx, currentIsAdmin: auth.isAdmin);
              }

              // 4. Despachar correo de notificación al beneficiario
              await EmailDispatchService.sendTransferReceivedEmail(
                toEmail: user.correo,
                toName: user.nombreCompleto,
                fromName: adminName,
                amount: amount,
                toAccount: userAccount,
                newBalance: newBal,
                concept: concept,
              );

              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
                _showTransferSuccessDialog(user, amount, result);
              }
            } else {
              setDialogState(() {
                isProcessing = false;
                localError = auth.errorMessage ?? 'Error al procesar la transferencia.';
              });
            }
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF0F1E36),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    currentStep == 10 ? Icons.qr_code_scanner_rounded : Icons.mark_email_read_rounded,
                    color: AppColors.primaryLight,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    currentStep == 10 ? 'Google Authenticator (Web)' : 'Confirmación 2FA Transferencia',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: currentStep == 10
                    ? GoogleAuthenticatorVerifyStep(
                        email: adminEmail,
                        controller: gaController,
                        errorText: localError,
                      )
                    : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Para confirmar la transferencia de ${Formatters.formatCurrency(amount)} MXN hacia ${user.nombreCompleto}, ingresa el código de seguridad de 6 dígitos enviado a tu correo:',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.email_outlined, size: 15, color: AppColors.primaryLight),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              adminEmail,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryLight),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (localError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF450A0A),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFEF4444)),
                        ),
                        child: Text(
                          localError!,
                          style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],

                    CustomTextField(
                      controller: otpController,
                      label: 'Código 2FA de 6 dígitos',
                      hint: '000000',
                      prefixIcon: Icons.security_rounded,
                      keyboardType: TextInputType.number,
                      validator: Validators.otpCode,
                    ),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Expira en 5 minutos', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        TextButton.icon(
                          onPressed: () async {
                            final newOtp = (100000 + Random().nextInt(900000)).toString();
                            currentExpectedOtp = newOtp;
                            await EmailDispatchService.sendAdminTransfer2FAEmail(
                              adminEmail: adminEmail,
                              adminName: adminName,
                              beneficiaryName: user.nombreCompleto,
                              beneficiaryAccount: userAccount,
                              amount: amount,
                              code: newOtp,
                              concept: concept,
                            );
                            setDialogState(() => localError = null);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.mark_email_read_rounded, color: Color(0xFF38BDF8), size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Nuevo código 2FA enviado a $adminEmail',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: const Color(0xFF0F2B48),
                                  behavior: SnackBarBehavior.floating,
                                  elevation: 10,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 14, color: AppColors.primaryLight),
                          label: const Text('Reenviar código', style: TextStyle(fontSize: 11.5, color: AppColors.primaryLight)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isProcessing ? null : () => Navigator.pop(dialogCtx),
                child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: isProcessing
                    ? null
                    : () async {
                        if (currentStep == 1) {
                          final entered = otpController.text.trim();
                          if (entered != currentExpectedOtp) {
                            setDialogState(() => localError = 'Código de autorización incorrecto. Por favor verifica tu correo.');
                            return;
                          }

                          if (kIsWeb) {
                            setDialogState(() {
                              currentStep = 10;
                              localError = null;
                            });
                            return;
                          }

                          await executeAdminTransfer();
                        } else if (currentStep == 10) {
                          final gaOk = await GoogleAuthenticatorVerifyStep.verifyAndLink(
                            adminEmail,
                            gaController.text,
                          );
                          if (!gaOk) {
                            setDialogState(() => localError = 'Código de Google Authenticator incorrecto. Verifica los 6 dígitos actuales de tu app.');
                            return;
                          }
                          await executeAdminTransfer();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: isProcessing
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(currentStep == 10 ? 'Validar Authenticator y Transferir' : 'Validar y Transferir'),
              ),
            ],
          );
        },
      ),
    );
  }

  // Modal interactivo para ver y editar información del usuario o consultar su historial exclusivo
  void _showUserDetailModal(ClientProfileModel user) {
    int selectedTab = 0; // 0: Información, 1: Historial
    final phoneCtrl = TextEditingController(text: user.telefonoMovil);
    final altPhoneCtrl = TextEditingController(text: user.telefonoAlternativo ?? '');
    final companyCtrl = TextEditingController(text: user.empresa ?? '');
    final incomeCtrl = TextEditingController(text: (user.ingresoMensual ?? 30000.0).toStringAsFixed(2));
    String selectedOccupation = (user.ocupacion != null && MexicoCatalogHelper.ocupaciones.contains(user.ocupacion))
        ? user.ocupacion!
        : MexicoCatalogHelper.ocupaciones.first;
    String selectedCivil = (user.estadoCivil != null && MexicoCatalogHelper.estadosCiviles.contains(user.estadoCivil))
        ? user.estadoCivil!
        : MexicoCatalogHelper.estadosCiviles.first;

    bool isSaving = false;
    String? updateError;
    List<TransactionRecordModel>? userTransactions;
    bool isLoadingHistory = false;

    final isAdminUser = (user.numeroCuenta != null && user.numeroCuenta!.startsWith('9999')) ||
        user.correo.toLowerCase().contains('admin') ||
        user.correo.toLowerCase() == (context.read<AuthProvider>().currentUser?.correo ?? '').toLowerCase();
    final queryId = isAdminUser ? 99 : user.id;
    final queryAcc = user.numeroCuenta ?? (isAdminUser ? '9999000001' : '5730094736');

    // Pre-cargar historial de inmediato para tenerlo disponible al instante
    context.read<HistoryProvider>().getUserHistory(queryId, accountNumber: queryAcc, correo: user.correo).then((history) {
      userTransactions = history;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDesktop = ResponsiveLayout.isDesktop(ctx);
          final userAccount = user.numeroCuenta ?? '5730094736';
          final isActivo = user.activo;

          final modalBox = Container(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 780 : double.infinity,
              maxHeight: MediaQuery.of(ctx).size.height * (isDesktop ? 0.94 : 0.90),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: isDesktop
                  ? BorderRadius.circular(24)
                  : const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.65),
                  blurRadius: 36,
                  spreadRadius: 8,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Barra superior de arrastre y cierre
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 10, 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: (isActivo ? AppColors.primary : AppColors.error).withOpacity(0.2),
                        child: Icon(Icons.person_rounded, color: isActivo ? AppColors.primaryLight : AppColors.error, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              user.nombreCompleto,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            const SizedBox(height: 2),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 2,
                              children: [
                                Text(
                                  'Cta: $userAccount',
                                  style: const TextStyle(fontSize: 11, color: AppColors.primaryLight, fontFamily: 'monospace'),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: (isActivo ? AppColors.success : AppColors.error).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isActivo ? 'ACTIVO' : 'DADO DE BAJA',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: isActivo ? AppColors.success : const Color(0xFFFCA5A5),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(modalCtx),
                        icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      ),
                    ],
                  ),
                ),

                // Selector de pestañas: Información vs Historial
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setModalState(() => selectedTab = 0),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: selectedTab == 0 ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.badge_rounded, size: 16, color: selectedTab == 0 ? Colors.white : AppColors.textMuted),
                                const SizedBox(width: 6),
                                Text(
                                  'Información',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: selectedTab == 0 ? FontWeight.w800 : FontWeight.w600,
                                    color: selectedTab == 0 ? Colors.white : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            setModalState(() {
                              selectedTab = 1;
                              if (userTransactions == null) {
                                isLoadingHistory = true;
                              }
                            });
                            final history = await context.read<HistoryProvider>().getUserHistory(
                              queryId,
                              accountNumber: queryAcc,
                              correo: user.correo,
                            );
                            setModalState(() {
                              userTransactions = history;
                              isLoadingHistory = false;
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: selectedTab == 1 ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.history_rounded, size: 16, color: selectedTab == 1 ? Colors.white : AppColors.textMuted),
                                const SizedBox(width: 6),
                                Text(
                                  'Historial de Usuario',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: selectedTab == 1 ? FontWeight.w800 : FontWeight.w600,
                                    color: selectedTab == 1 ? Colors.white : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Color(0xFF1E293B)),

                // Contenido dinámico según pestaña activa
                Expanded(
                  child: selectedTab == 0
                      ? _buildUserInfoTab(
                          user: user,
                          phoneCtrl: phoneCtrl,
                          altPhoneCtrl: altPhoneCtrl,
                          companyCtrl: companyCtrl,
                          incomeCtrl: incomeCtrl,
                          selectedOccupation: selectedOccupation,
                          selectedCivil: selectedCivil,
                          isSaving: isSaving,
                          updateError: updateError,
                          onOccupationChanged: (val) => setModalState(() => selectedOccupation = val),
                          onCivilChanged: (val) => setModalState(() => selectedCivil = val),
                          onSave: () async {
                            setModalState(() {
                              isSaving = true;
                              updateError = null;
                            });

                            final auth = context.read<AuthProvider>();
                            final newSal = double.tryParse(incomeCtrl.text.trim()) ?? 30000.0;
                            final updatedMap = {
                              'id': user.id,
                              'telefonoMovil': phoneCtrl.text.trim(),
                              'telefonoAlternativo': altPhoneCtrl.text.trim(),
                              'ocupacion': selectedOccupation,
                              'empresa': companyCtrl.text.trim(),
                              'ingresoMensual': newSal,
                              'estadoCivil': selectedCivil,
                            };

                            final success = await auth.updateClientProfile(updatedMap);
                            if (success) {
                              await StorageService().saveUserSalary(user.correo, newSal);
                              await auth.fetchAllUsers();
                            }
                            setModalState(() => isSaving = false);

                            if (success && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Datos del usuario actualizados exitosamente.'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                              Navigator.pop(modalCtx);
                            } else {
                              setModalState(() => updateError = auth.errorMessage ?? 'Error al guardar los cambios.');
                            }
                          },
                          onTransfer: () {
                            Navigator.pop(modalCtx);
                            _showTransferModal(user);
                          },
                          isDesktop: isDesktop,
                        )
                      : _buildUserHistoryTab(
                          user: user,
                          isLoading: isLoadingHistory,
                          transactions: userTransactions ?? [],
                          onRefresh: () async {
                            setModalState(() => isLoadingHistory = true);
                            final history = await context.read<HistoryProvider>().getUserHistory(
                              queryId,
                              accountNumber: queryAcc,
                              correo: user.correo,
                            );
                            setModalState(() {
                              userTransactions = history;
                              isLoadingHistory = false;
                            });
                          },
                        ),
                ),
              ],
            ),
          );

          return Align(
            alignment: isDesktop ? Alignment.topCenter : Alignment.bottomCenter,
            child: Padding(
              padding: isDesktop ? const EdgeInsets.only(top: 24, bottom: 16) : EdgeInsets.zero,
              child: Material(
                color: Colors.transparent,
                child: modalBox,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserInfoTab({
    required ClientProfileModel user,
    required TextEditingController phoneCtrl,
    required TextEditingController altPhoneCtrl,
    required TextEditingController companyCtrl,
    required TextEditingController incomeCtrl,
    required String selectedOccupation,
    required String selectedCivil,
    required bool isSaving,
    required String? updateError,
    required ValueChanged<String> onOccupationChanged,
    required ValueChanged<String> onCivilChanged,
    required VoidCallback onSave,
    required VoidCallback onTransfer,
    bool isDesktop = false,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Resumen de Saldo y Transferencia Rápida
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F1E36), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Saldo en Cuenta', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Formatters.formatCurrency(user.saldoDisponible ?? 0.0),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.success),
                        ),
                      ),
                      Text(
                        'No. Cuenta: ${user.numeroCuenta ?? "5730094736"}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.primaryLight, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: onTransfer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  icon: const Icon(Icons.send_rounded, size: 15),
                  label: const Text('Transferir', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Sección 1: Datos Oficiales de Identidad (Solo Lectura)
          Row(
            children: const [
              Icon(Icons.lock_rounded, size: 14, color: Color(0xFFF59E0B)),
              SizedBox(width: 6),
              Text(
                'Datos Oficiales de Identidad (No Editables)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF131D2E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              children: [
                _infoRow('Nombre Completo:', user.nombreCompleto),
                _infoRow('Correo Electrónico:', user.correo),
                _infoRow('CURP:', user.curp),
                _infoRow('RFC:', user.rfc),
                _infoRow('Fecha de Nacimiento:', user.fechaNacimiento ?? 'No especificado'),
                _infoRow('Sexo / Género:', user.sexo),
                _infoRow('Nacionalidad:', user.nacionalidad),
                _infoRow('Sueldo Mensual:', user.ingresoMensual != null && user.ingresoMensual! > 0 ? Formatters.formatCurrency(user.ingresoMensual!) : 'No especificado'),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Sección 2: Información de Contacto y Situación (Editable)
          Row(
            children: const [
              Icon(Icons.edit_note_rounded, size: 18, color: AppColors.primaryLight),
              SizedBox(width: 6),
              Text(
                'Datos de Contacto y Laborales (Editables)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.primaryLight),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (isDesktop) ...[
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: phoneCtrl,
                    label: 'Teléfono Móvil (10 dígitos)',
                    hint: '5512345678',
                    prefixIcon: Icons.phone_android_rounded,
                    keyboardType: TextInputType.phone,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: CustomTextField(
                    controller: altPhoneCtrl,
                    label: 'Teléfono Alternativo (Opcional)',
                    hint: '5587654321',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedOccupation,
                    dropdownColor: const Color(0xFF0F172A),
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    decoration: InputDecoration(
                      labelText: 'Ocupación o Profesión (Catálogo)',
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                      prefixIcon: const Icon(Icons.work_outline_rounded, color: AppColors.primary, size: 20),
                      filled: true,
                      fillColor: const Color(0xFF131D2E),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                    ),
                    items: MexicoCatalogHelper.ocupaciones.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                    onChanged: (val) {
                      if (val != null) onOccupationChanged(val);
                    },
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: CustomTextField(
                    controller: companyCtrl,
                    label: 'Empresa / Centro de Trabajo',
                    hint: 'ej. GestoPago Servicios',
                    prefixIcon: Icons.business_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: incomeCtrl,
                    label: 'Ingreso Mensual (\$ MXN)',
                    hint: '30000.00',
                    prefixIcon: Icons.monetization_on_outlined,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCivil,
                    dropdownColor: const Color(0xFF0F172A),
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    decoration: InputDecoration(
                      labelText: 'Estado Civil',
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                      prefixIcon: const Icon(Icons.people_outline_rounded, color: AppColors.primary, size: 20),
                      filled: true,
                      fillColor: const Color(0xFF131D2E),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                    ),
                    items: MexicoCatalogHelper.estadosCiviles.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      if (val != null) onCivilChanged(val);
                    },
                  ),
                ),
              ],
            ),
          ] else ...[
            // Móvil / Pantallas angostas: Formato 1 columna vertical
            CustomTextField(
              controller: phoneCtrl,
              label: 'Teléfono Móvil (10 dígitos)',
              hint: '5512345678',
              prefixIcon: Icons.phone_android_rounded,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: altPhoneCtrl,
              label: 'Teléfono Alternativo (Opcional)',
              hint: '5587654321',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedOccupation,
              dropdownColor: const Color(0xFF0F172A),
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
              decoration: InputDecoration(
                labelText: 'Ocupación o Profesión (Catálogo)',
                labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                prefixIcon: const Icon(Icons.work_outline_rounded, color: AppColors.primary, size: 20),
                filled: true,
                fillColor: const Color(0xFF131D2E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              items: MexicoCatalogHelper.ocupaciones.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
              onChanged: (val) {
                if (val != null) onOccupationChanged(val);
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: companyCtrl,
              label: 'Empresa / Centro de Trabajo',
              hint: 'ej. GestoPago Servicios',
              prefixIcon: Icons.business_rounded,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: incomeCtrl,
              label: 'Ingreso Mensual (\$ MXN)',
              hint: '30000.00',
              prefixIcon: Icons.monetization_on_outlined,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedCivil,
              dropdownColor: const Color(0xFF0F172A),
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
              decoration: InputDecoration(
                labelText: 'Estado Civil',
                labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                prefixIcon: const Icon(Icons.people_outline_rounded, color: AppColors.primary, size: 20),
                filled: true,
                fillColor: const Color(0xFF131D2E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              items: MexicoCatalogHelper.estadosCiviles.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) {
                if (val != null) onCivilChanged(val);
              },
            ),
          ],
          const SizedBox(height: 16),

          if (updateError != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF450A0A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEF4444)),
              ),
              child: Text(updateError, style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12)),
            ),
          ],

          // Botón Guardar Cambios
          ElevatedButton(
            onPressed: isSaving ? null : onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: isSaving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.save_rounded, size: 18),
                      SizedBox(width: 8),
                      Text('Guardar Cambios de Usuario', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                    ],
                  ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'No especificado',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserHistoryTab({
    required ClientProfileModel user,
    required bool isLoading,
    required List<TransactionRecordModel> transactions,
    required Future<void> Function() onRefresh,
  }) {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 12),
            Text('Consultando operaciones del usuario...', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      );
    }

    if (transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(
                'Sin operaciones registradas para ${user.nombreCompleto}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              const SizedBox(height: 6),
              const Text(
                'Este usuario aún no ha realizado pagos ni transacciones en la plataforma.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        itemCount: transactions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final tx = transactions[index];
          final isRechazada = tx.estado.toUpperCase().contains('RECHAZ');
          final isExitosa = tx.estado.toUpperCase().contains('EXIT');

          Color statusColor = const Color(0xFFF59E0B);
          if (isExitosa) statusColor = const Color(0xFF10B981);
          if (isRechazada) statusColor = const Color(0xFFEF4444);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showUserTicketDetail(tx),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF131D2E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: statusColor.withOpacity(0.18),
                      child: Icon(
                        isExitosa ? Icons.check_circle_rounded : (isRechazada ? Icons.cancel_rounded : Icons.pending_rounded),
                        color: statusColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.nombreServicio,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Ref: ${tx.referencia} • ${Formatters.formatDateTime(tx.fechaOperacion)}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.formatCurrency(tx.importe),
                          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tx.estado.toUpperCase(),
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: statusColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showUserTicketDetail(TransactionRecordModel tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 44),
                  backgroundColor: AppColors.surfaceLight,
                ),
                child: const Text('Cerrar Comprobante'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTransferSuccessDialog(ClientProfileModel user, double amount, Map<String, dynamic> result) {
    final folio = result['folioTransferencia'] ?? 'TRF-${(DateTime.now().millisecondsSinceEpoch % 90000000) + 10000000}';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F1E36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF10B981), width: 1.5),
        ),
        title: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.success, width: 2),
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 36),
              ),
              const SizedBox(height: 12),
              const Text(
                '¡Transferencia Exitosa!',
                style: TextStyle(color: AppColors.success, fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Has transferido ${Formatters.formatCurrency(amount)} MXN a ${user.nombreCompleto}. El saldo ha sido acreditado inmediatamente.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0B1626),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                children: [
                  _receiptRow('Folio Operación:', '$folio'),
                  _receiptRow('Destinatario:', user.nombreCompleto),
                  _receiptRow('Cuenta Destino:', user.numeroCuenta ?? '5730094736'),
                  _receiptRow('Monto Acreditado:', Formatters.formatCurrency(amount)),
                  _receiptRow('Estatus:', 'ACREDITADA EN TIEMPO REAL'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Aceptar y Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Modal para dar de alta / registrar a un nuevo usuario desde el rol de administrador
  void _showRegisterUserModal() {
    final formKey = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController();
    final apPaternoCtrl = TextEditingController();
    final apMaternoCtrl = TextEditingController();
    final curpCtrl = TextEditingController();
    final rfcCtrl = TextEditingController();
    final fechaNacCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'Password123!');
    final cpCtrl = TextEditingController();
    final calleCtrl = TextEditingController();
    final numExtCtrl = TextEditingController();
    final numIntCtrl = TextEditingController();
    String selectedRangoSueldo = 'Entre \$10,000 y \$20,000';
    final ingresoCtrl = TextEditingController(text: '15000.00');

    String selectedEstado = 'Guanajuato';
    String selectedMunicipio = 'León';
    String selectedColonia = 'Centro';
    bool isSaving = false;
    String? localError;
    Timer? errorTimer;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (ctx, setRegisterState) {
          void showValidationError(String msg) {
            errorTimer?.cancel();
            setRegisterState(() {
              localError = msg;
            });

            try {
              final sm = ScaffoldMessenger.maybeOf(modalCtx) ?? ScaffoldMessenger.maybeOf(context);
              if (sm != null) {
                sm.hideCurrentSnackBar();
                sm.showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            msg,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: const Color(0xFFDC2626),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 4),
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }
            } catch (_) {}

            errorTimer = Timer(const Duration(seconds: 4), () {
              if (modalCtx.mounted) {
                setRegisterState(() {
                  localError = null;
                });
              }
            });
          }

          final isDesktop = ResponsiveLayout.isDesktop(ctx);
          final modalContent = Container(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 680 : double.infinity,
              maxHeight: MediaQuery.of(ctx).size.height * 0.92,
            ),
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: isDesktop ? BorderRadius.circular(24) : const BorderRadius.vertical(top: Radius.circular(28)),
              border: isDesktop ? Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3), width: 1.5) : null,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.person_add_rounded, color: AppColors.primary, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Dar de Alta Nuevo Usuario',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(modalCtx),
                          icon: const Icon(Icons.close, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ingresa los datos del nuevo usuario para darlo de alta y aperturar su cuenta bancaria.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 18),

                    // Datos personales
                    CustomTextField(
                      controller: nombreCtrl,
                      label: 'Nombre(s) * (máx. 62 car.)',
                      hint: 'ej. María',
                      maxLength: 62,
                      validator: (v) => Validators.nameWithLimits(v, 'El nombre', min: 3, max: 62),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: apPaternoCtrl,
                            label: 'Apellido Paterno * (máx. 50)',
                            hint: 'ej. González',
                            maxLength: 50,
                            validator: (v) => Validators.nameWithLimits(v, 'El apellido paterno', min: 3, max: 50),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            controller: apMaternoCtrl,
                            label: 'Apellido Materno * (máx. 50)',
                            hint: 'ej. Pérez',
                            maxLength: 50,
                            validator: (v) => Validators.nameWithLimits(v, 'El apellido materno', min: 3, max: 50),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // CURP con autocalculo estricto de RFC
                    CustomTextField(
                      controller: curpCtrl,
                      label: 'CURP Oficial (18 car.) *',
                      hint: '18 caracteres',
                      validator: Validators.curp,
                      onChanged: (val) {
                        final trimmed = val.trim().toUpperCase();
                        if (curpCtrl.text != trimmed) {
                          curpCtrl.value = curpCtrl.value.copyWith(
                            text: trimmed,
                            selection: TextSelection.collapsed(offset: trimmed.length),
                          );
                        }
                        // Autocalcular RFC SOLO cuando la CURP sea 100% válida y completa (18 car.)
                        if (MexicoCatalogHelper.isValidCurp(trimmed)) {
                          rfcCtrl.text = MexicoCatalogHelper.calculateRfcFromCurp(trimmed);
                          final birth = MexicoCatalogHelper.extractBirthDateFromCurp(trimmed);
                          if (birth != null) fechaNacCtrl.text = birth;
                        } else {
                          rfcCtrl.clear();
                        }
                        setRegisterState(() {});
                      },
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: rfcCtrl,
                            label: 'RFC Calculado *',
                            hint: '12 o 13 caracteres',
                            validator: (v) => Validators.requiredField(v, 'El RFC'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            controller: fechaNacCtrl,
                            label: 'Fecha Nacimiento *',
                            hint: 'AAAA-MM-DD',
                            validator: (v) => Validators.requiredField(v, 'La fecha de nacimiento'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: emailCtrl,
                      label: 'Correo Electrónico *',
                      hint: 'usuario@correo.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: telCtrl,
                            label: 'Teléfono Móvil (10 d.) *',
                            hint: '5512345678',
                            keyboardType: TextInputType.phone,
                            validator: Validators.phone,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            controller: cpCtrl,
                            label: 'Código Postal *',
                            hint: '37000',
                            keyboardType: TextInputType.number,
                            validator: Validators.postalCode,
                            onChanged: (val) {
                              if (val.trim().length == 5) {
                                final loc = MexicoCatalogHelper.lookupPostalCode(val.trim());
                                if (loc != null) {
                                  selectedEstado = loc['estado']!;
                                  selectedMunicipio = loc['municipio']!;
                                  selectedColonia = loc['colonia']!;
                                  setRegisterState(() {});
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: CustomTextField(
                            controller: calleCtrl,
                            label: 'Calle *',
                            hint: 'Av. Principal',
                            validator: (v) => Validators.requiredField(v, 'La calle'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: CustomTextField(
                            controller: numExtCtrl,
                            label: 'Núm Ext * (máx. 10)',
                            hint: '123',
                            maxLength: 10,
                            validator: (v) => Validators.numeroExterior(v, max: 10),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: CustomTextField(
                            controller: numIntCtrl,
                            label: 'Núm Int (máx. 10)',
                            hint: '4B',
                            maxLength: 10,
                            validator: (v) => Validators.numeroInterior(v, max: 10),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Catálogo de Rango de Sueldo y Monto de Salario
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Rango de Sueldo (Catálogo) *',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: selectedRangoSueldo,
                                dropdownColor: const Color(0xFF0F172A),
                                isExpanded: true,
                                style: const TextStyle(color: Colors.white, fontSize: 13.5),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.payments_outlined, color: AppColors.primary, size: 20),
                                  filled: true,
                                  fillColor: const Color(0xFF131D2E),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                                ),
                                items: MexicoCatalogHelper.rangosIngresoLabels.map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r, overflow: TextOverflow.ellipsis),
                                )).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setRegisterState(() {
                                      selectedRangoSueldo = val;
                                      ingresoCtrl.text = MexicoCatalogHelper.getDefaultAmountForRange(val).toStringAsFixed(2);
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: CustomTextField(
                            controller: ingresoCtrl,
                            label: 'Sueldo (\$ MXN) *',
                            hint: '15000.00',
                            prefixIcon: Icons.attach_money_rounded,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (v) => Validators.salaryInRange(v, selectedRangoSueldo),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    AnimatedCrossFade(
                      firstChild: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.6), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFEF4444).withOpacity(0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded, color: Color(0xFFF87171), size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                localError ?? '',
                                style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12, fontWeight: FontWeight.w600, height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      secondChild: const SizedBox.shrink(),
                      crossFadeState: localError != null ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                      duration: const Duration(milliseconds: 350),
                    ),

                    ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final email = emailCtrl.text.trim().toLowerCase();
                              final telClean = telCtrl.text.trim().replaceAll(RegExp(r'\D'), '');
                              final curpClean = curpCtrl.text.trim().toUpperCase();

                              // Validaciones estrictas previas
                              if (!formKey.currentState!.validate()) {
                                showValidationError('Por favor completa los campos obligatorios correctamente.');
                                return;
                              }

                              if (!MexicoCatalogHelper.isValidCurp(curpClean)) {
                                showValidationError('Formato de CURP no válido. Debe tener 18 caracteres reglamentarios.');
                                return;
                              }

                              if (RegExp(r'^0+$').hasMatch(telClean)) {
                                showValidationError('El teléfono móvil no es válido: no puede ser solo ceros (0000000000).');
                                return;
                              }

                              if (telClean.length != 10) {
                                showValidationError('El teléfono móvil debe tener 10 dígitos (tienes ${telClean.length}).');
                                return;
                              }

                              final salClean = ingresoCtrl.text.replaceAll('\$', '').replaceAll(',', '').trim();
                              final salaryParsed = double.tryParse(salClean) ?? 15000.0;
                              if (!MexicoCatalogHelper.isAmountInRange(salaryParsed, selectedRangoSueldo)) {
                                final desc = MexicoCatalogHelper.getRangeLimitsDescription(selectedRangoSueldo);
                                showValidationError('El sueldo (\$$salaryParsed) debe encontrarse dentro del rango seleccionado: $selectedRangoSueldo ($desc).');
                                return;
                              }

                              final auth = context.read<AuthProvider>();
                              final isDuplicate = auth.allUsers.any((u) => u.correo.trim().toLowerCase() == email) ||
                                  email == 'mariajacke.mata@gmail.com' ||
                                  email == 'admin@gestopago.com' ||
                                  email == 'lopezpao869@gmail.com';

                              if (isDuplicate) {
                                showValidationError('El correo $email ya está registrado en el sistema. Utiliza otro diferente.');
                                return;
                              }

                              setRegisterState(() {
                                isSaving = true;
                                localError = null;
                              });

                              try {
                                await auth.register(
                                  nombre: nombreCtrl.text.trim(),
                                  apellidoPaterno: apPaternoCtrl.text.trim(),
                                  apellidoMaterno: apMaternoCtrl.text.trim(),
                                  correo: email,
                                  telefono: telClean,
                                  ingresoMensual: salaryParsed,
                                  password: passCtrl.text.trim(),
                                  curp: curpClean,
                                  rfc: rfcCtrl.text.trim().toUpperCase(),
                                  fechaNacimiento: fechaNacCtrl.text.trim().isNotEmpty ? fechaNacCtrl.text.trim() : '1998-05-15',
                                  domicilio: {
                                    'calle': calleCtrl.text.trim(),
                                    'numeroExterior': numExtCtrl.text.trim().isNotEmpty ? numExtCtrl.text.trim() : '100',
                                    'numeroInterior': numIntCtrl.text.trim(),
                                    'colonia': selectedColonia,
                                    'municipio': selectedMunicipio,
                                    'estado': selectedEstado,
                                    'codigoPostal': cpCtrl.text.trim().isNotEmpty ? cpCtrl.text.trim() : '37000',
                                    'pais': 'México',
                                  },
                                );

                                await auth.fetchAllUsers();
                                if (mounted) {
                                  if (modalCtx.mounted) {
                                    Navigator.pop(modalCtx);
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Usuario ${nombreCtrl.text.trim()} dado de alta exitosamente.'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                }
                              } catch (e) {
                                setRegisterState(() {
                                  isSaving = false;
                                });
                                showValidationError(e.toString().replaceAll('ApiException: ', ''));
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isSaving
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Dar de Alta y Aperturar Cuenta', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    ),
                  ],
                ),
              ),
            ),
          );

          return Align(
            alignment: isDesktop ? Alignment.topCenter : Alignment.bottomCenter,
            child: Padding(
              padding: isDesktop ? const EdgeInsets.only(top: 24, bottom: 16) : EdgeInsets.zero,
              child: Material(
                color: Colors.transparent,
                child: modalContent,
              ),
            ),
          );
        },
      ),
    );
  }
}
