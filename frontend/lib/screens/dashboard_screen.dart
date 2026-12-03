import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/dashboard_service.dart';
import '../services/usuario_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/gradient_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/usuario_dialogs.dart';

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

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;
    final esAdmin = UsuarioService.esAdmin;
    final usuario = UsuarioService.usuarioActual;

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
                    if (usuario != null) ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => mostrarDialogoEditarPerfil(
                          context,
                          onGuardado: () => setState(() {}),
                        ),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Mi perfil'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => mostrarDialogoCambiarPassword(context),
                        icon: const Icon(Icons.lock_reset_rounded, size: 18),
                        label: const Text('Contraseña'),
                      ),
                    ],
                    if (esAdmin)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                        ),
                        onPressed: () => mostrarDialogoGestionUsuarios(context),
                        icon: const Icon(Icons.manage_accounts_rounded),
                        label: const Text('Gestionar usuarios'),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // TARJETAS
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

          // GRÁFICA DE PASTEL
          if (estados.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Estado de Habitaciones', style: AppTextStyles.h3),
            ),
            const SizedBox(height: 10),
            Container(
              height: 250,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 50,
                  sections: estados.map((e) {
                    final color = e['estado'] == 'disponible'
                        ? AppColors.success
                        : e['estado'] == 'ocupada'
                        ? AppColors.danger
                        : AppColors.warning;
                    return PieChartSectionData(
                      color: color,
                      value: double.parse(e['cantidad'].toString()),
                      title: '${e['cantidad']}',
                      radius: 50,
                      titleStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
