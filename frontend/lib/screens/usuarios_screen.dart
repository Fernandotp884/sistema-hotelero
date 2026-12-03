import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/usuario_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class UsuariosScreen extends StatefulWidget {
  final int initialTabIndex;

  const UsuariosScreen({super.key, this.initialTabIndex = 0});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<dynamic> _usuarios = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final safeIndex = widget.initialTabIndex.clamp(0, 1);
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: safeIndex,
    );
    _cargarUsuarios();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cargarUsuarios() async {
    if (mounted) setState(() => _loading = true);
    try {
      final res = await ApiService.get('/usuarios');
      if (!mounted) return;
      setState(() {
        _usuarios = res.data is List ? List<dynamic>.from(res.data) : [];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _usuarios = []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildMiCuentaTab() {
    final usuario = UsuarioService.usuarioActual;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    child: const Icon(
                      Icons.account_circle_rounded,
                      size: 34,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usuario?.username ?? 'Invitado',
                          style: AppTextStyles.h3.copyWith(
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rol: ${usuario?.rol ?? 'usuario'}',
                          style: const TextStyle(color: Color(0xFF475569)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 10),
              Text(
                'ID de usuario: ${usuario?.id ?? '-'}',
                style: const TextStyle(color: Color(0xFF334155)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListaUsuariosTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_usuarios.isEmpty) {
      return const Center(
        child: Text(
          'Sin usuarios disponibles',
          style: TextStyle(color: Color(0xFF475569)),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _usuarios.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final u = Map<String, dynamic>.from(_usuarios[i] as Map);
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            leading: const Icon(Icons.person_rounded, color: AppColors.primary),
            title: Text(
              '${u['username'] ?? u['nombre'] ?? 'Usuario'}',
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'Rol: ${u['rol'] ?? 'usuario'}',
              style: const TextStyle(color: Color(0xFF475569)),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        surfaceTintColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Cuenta y Usuarios',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.account_circle_rounded), text: 'Mi cuenta'),
            Tab(icon: Icon(Icons.manage_accounts_rounded), text: 'Usuarios'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildMiCuentaTab(), _buildListaUsuariosTab()],
      ),
    );
  }
}
