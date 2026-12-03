import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/dashboard_service.dart';
import '../services/usuario_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/gradient_card.dart';
import '../widgets/stat_card.dart';
import 'operacion_extra_screen.dart';
import 'usuarios_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavegar;
  const DashboardScreen({super.key, required this.onNavegar});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = DashboardService();
  Map<String, dynamic> stats = {};
  List<dynamic> estados = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    try {
      stats = await _service.obtener();
      estados = stats['estados_habitaciones'] ?? [];
    } catch (_) {
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _irAUsuarios({int tabIndex = 0}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UsuariosScreen(initialTabIndex: tabIndex),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _irAOperacionExtra({int tabIndex = 0}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OperacionExtraScreen(initialTabIndex: tabIndex),
      ),
    );
    if (mounted) cargar();
  }

  Color _colorPorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'disponible':
        return AppColors.success;
      case 'ocupada':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  String _etiquetaEstado(String estado) {
    if (estado.isEmpty) return 'Otro';
    return estado[0].toUpperCase() + estado.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;
    final esAdmin = UsuarioService.esAdmin;
    final usuario = UsuarioService.usuarioActual;

    final totalHabitaciones = estados.fold<double>(
      0,
      (acc, e) => acc + (double.tryParse(e['cantidad'].toString()) ?? 0),
    );

    return RefreshIndicator(
      onRefresh: cargar,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          GradientCard(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runAlignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      usuario != null
                          ? 'Bienvenido 👋 · ${usuario.username} (${usuario.rol})'
                          : 'Bienvenido 👋',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Panel de Control',
                      style: AppTextStyles.h2.copyWith(color: Colors.white),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      onPressed: () => _irAOperacionExtra(tabIndex: 0),
                      icon: const Icon(Icons.build_rounded, size: 18),
                      label: const Text('Módulos extra'),
                    ),
                    if (usuario != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => _irAUsuarios(tabIndex: 0),
                        icon: const Icon(
                          Icons.account_circle_rounded,
                          size: 18,
                        ),
                        label: const Text('Mi cuenta'),
                      ),
                    if (esAdmin)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                        ),
                        onPressed: () => _irAUsuarios(tabIndex: 1),
                        icon: const Icon(Icons.manage_accounts_rounded),
                        label: const Text('Usuarios'),
                      ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isDesktop ? 3 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isDesktop ? 2.0 : 1.3,
              children: [
                StatCard(
                  title: 'Hoteles',
                  value: '${stats['hoteles'] ?? '-'}',
                  icon: Icons.business_rounded,
                  color: AppColors.primary,
                  gradient: AppColors.primaryGradient,
                ),
                StatCard(
                  title: 'Habitaciones',
                  value: '${stats['habitaciones'] ?? '-'}',
                  icon: Icons.bed_rounded,
                  color: AppColors.secondary,
                  gradient: AppColors.secondaryGradient,
                ),
                StatCard(
                  title: 'Clientes',
                  value: '${stats['clientes'] ?? '-'}',
                  icon: Icons.people_rounded,
                  color: AppColors.accent,
                ),
                StatCard(
                  title: 'Ingresos',
                  value: '\$${(stats['ingresos'] ?? 0).toStringAsFixed(0)}',
                  icon: Icons.attach_money_rounded,
                  color: AppColors.success,
                  gradient: AppColors.accentGradient,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Estado de Habitaciones', style: AppTextStyles.h3),
                if (totalHabitaciones > 0)
                  Text(
                    'Total: ${totalHabitaciones.toInt()}',
                    style: AppTextStyles.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 10),
              ],
            ),
            child: loading
                ? const SizedBox(
                    height: 180,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : estados.isEmpty || totalHabitaciones <= 0
                ? const SizedBox(
                    height: 140,
                    child: Center(
                      child: Text(
                        'Sin datos de estado de habitaciones disponibles',
                      ),
                    ),
                  )
                : Column(
                    children: [
                      SizedBox(
                        height: 210,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 46,
                            sections: estados.map((e) {
                              final estadoStr = (e['estado'] ?? '').toString();
                              final cantidad =
                                  double.tryParse(e['cantidad'].toString()) ??
                                  0;
                              final porcentaje = totalHabitaciones > 0
                                  ? ((cantidad / totalHabitaciones) * 100)
                                        .toStringAsFixed(0)
                                  : '0';
                              return PieChartSectionData(
                                color: _colorPorEstado(estadoStr),
                                value: cantidad,
                                title: '${cantidad.toInt()} ($porcentaje%)',
                                radius: 56,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: estados.map((e) {
                          final estadoStr = (e['estado'] ?? '').toString();
                          final cantidad =
                              int.tryParse(e['cantidad'].toString()) ?? 0;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _colorPorEstado(estadoStr),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${_etiquetaEstado(estadoStr)}: $cantidad',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
