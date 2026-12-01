import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onSelect;

  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _Item(Icons.dashboard_rounded, 'Dashboard'),
      _Item(Icons.business_rounded, 'Hoteles'),
      _Item(Icons.location_city_rounded, 'Sucursales'),
      _Item(Icons.bed_rounded, 'Habitaciones'),
      _Item(Icons.people_rounded, 'Clientes'),
      _Item(Icons.calendar_month_rounded, 'Reservas'),
      _Item(Icons.room_service_rounded, 'Servicios'),
    ];

    return Drawer(
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Encabezado del menú
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.hotel_rounded,
                        color: Colors.white,
                        size: 45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Sistema Hotelero',
                      style: AppTextStyles.h3.copyWith(color: Colors.white),
                    ),
                    Text(
                      'Gestión integral',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Lista de opciones
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final selected = i == selectedIndex;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: Icon(
                          items[i].icon,
                          color: selected ? AppColors.primary : Colors.white,
                        ),
                        title: Text(
                          items[i].label,
                          style: AppTextStyles.body.copyWith(
                            color: selected ? AppColors.primary : Colors.white,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                        tileColor: selected ? Colors.white : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onTap: () => onSelect(i),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item {
  final IconData icon;
  final String label;
  _Item(this.icon, this.label);
}
