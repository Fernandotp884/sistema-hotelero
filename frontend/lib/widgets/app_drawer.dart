import 'package:flutter/material.dart';

import '../services/usuario_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onSelect;
  final VoidCallback? onCrearUsuario;

  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.onCrearUsuario,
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

    final usuario = UsuarioService.usuarioActual;
    final esAdmin = UsuarioService.esAdmin;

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
                      usuario != null
                          ? '${usuario.username} (${usuario.rol})'
                          : 'Gestión integral',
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
              if (esAdmin) ...[
                const Divider(color: Colors.white24, indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.person_add_alt_1_rounded,
                      color: Colors.white,
                    ),
                    title: Text(
                      'Agregar usuario',
                      style: AppTextStyles.body.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      if (onCrearUsuario != null) {
                        onCrearUsuario!();
                      } else {
                        mostrarDialogoCrearUsuario(context);
                      }
                    },
                  ),
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> mostrarDialogoCrearUsuario(BuildContext context) async {
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  String rolSeleccionado = 'recepcionista';
  final service = UsuarioService();

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Nuevo usuario'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: usernameCtrl,
                  decoration: const InputDecoration(labelText: 'Usuario'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: rolSeleccionado,
                  decoration: const InputDecoration(labelText: 'Rol'),
                  items: const [
                    DropdownMenuItem(
                      value: 'recepcionista',
                      child: Text('Recepcionista'),
                    ),
                    DropdownMenuItem(
                      value: 'empleado',
                      child: Text('Empleado'),
                    ),
                    DropdownMenuItem(
                      value: 'admin',
                      child: Text('Administrador'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => rolSeleccionado = val);
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final ok = await service.crearUsuario(
                    username: usernameCtrl.text,
                    password: passwordCtrl.text,
                    rol: rolSeleccionado,
                  );
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok ? 'Usuario creado correctamente' : 'No se pudo crear el usuario (verifica permisos o datos)',
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      );
    },
  );
}

class _Item {
  final IconData icon;
  final String label;
  _Item(this.icon, this.label);
}
