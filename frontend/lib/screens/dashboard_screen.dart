import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/gradient_card.dart';
import '../widgets/stat_card.dart';
import '../services/dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavegar; // Recibe la función del main

  const DashboardScreen({super.key, required this.onNavegar});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = DashboardService();
  Map<String, dynamic> stats = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    try {
      stats = await _service.obtener();
    } catch (_) {
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return RefreshIndicator(
      onRefresh: cargar,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          GradientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenido 👋',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Panel de Control',
                  style: AppTextStyles.h2.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.hotel_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sistema Hotelero v1.0',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white70,
                      ),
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
              childAspectRatio: isDesktop ? 2.5 : 1.4,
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
                  title: 'Reservas',
                  value: '${stats['reservas'] ?? '-'}',
                  icon: Icons.calendar_month_rounded,
                  color: AppColors.info,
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
            child: Text('Accesos rápidos', style: AppTextStyles.h3),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                // AQUI ESTAN LAS ACCIONES:
                // widget.onNavegar(5) te lleva a la pestaña de Reservas
                _QuickAction(
                  label: 'Nueva Reserva',
                  icon: Icons.add_circle_rounded,
                  color: AppColors.primary,
                  onTap: () => widget.onNavegar(5),
                ),
                // widget.onNavegar(4) te lleva a la pestaña de Clientes
                _QuickAction(
                  label: 'Nuevo Cliente',
                  icon: Icons.person_add_rounded,
                  color: AppColors.secondary,
                  onTap: () => widget.onNavegar(4),
                ),
                // widget.onNavegar(3) te lleva a la pestaña de Habitaciones
                _QuickAction(
                  label: 'Ver Habitaciones',
                  icon: Icons.bed_rounded,
                  color: AppColors.accent,
                  onTap: () => widget.onNavegar(3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap; // <-- Agregamos la acción al botón

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // <-- Se ejecuta al dar clic
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
