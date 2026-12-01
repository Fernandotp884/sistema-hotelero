import 'package:flutter/material.dart';

import '../models/habitacion.dart';
import '../models/sucursal.dart';
import '../services/habitacion_service.dart';
import '../services/sucursal_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_overlay.dart';

class AppHabitacionesScreen extends StatefulWidget {
  const AppHabitacionesScreen({super.key});
  @override
  State<AppHabitacionesScreen> createState() => _AppHabitacionesScreenState();
}

class _AppHabitacionesScreenState extends State<AppHabitacionesScreen> {
  final _service = HabitacionService();
  final _sucService = SucursalService();
  List<Habitacion> habitaciones = [];
  List<Sucursal> sucursales = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    setState(() => loading = true);
    try {
      habitaciones = await _service.listar();
      sucursales = await _sucService.listar();
    } catch (e) {
      _snack('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Color _colorForTipo(String tipo) {
    switch (tipo) {
      case 'suite':
        return AppColors.warning;
      case 'doble':
        return AppColors.accent;
      default:
        return AppColors.primary;
    }
  }

  Future<void> guardar({Habitacion? h}) async {
    final numero = TextEditingController(text: h?.numero ?? '');
    final tarifa = TextEditingController(text: h?.tarifaBase.toString() ?? '');
    String tipo = h?.tipo ?? 'simple';
    bool jacuzzi = h?.tieneJacuzzi ?? false;
    int sucursalId =
        h?.sucursalId ?? (sucursales.isNotEmpty ? sucursales.first.id! : 0);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) => Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.bed_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      h == null ? 'Nueva Habitación' : 'Editar Habitación',
                      style: AppTextStyles.h3.copyWith(color: Colors.white),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    DropdownButtonFormField<int>(
                      value: sucursalId,
                      decoration: const InputDecoration(
                        labelText: 'Sucursal',
                        prefixIcon: Icon(Icons.location_city_rounded),
                      ),
                      items: sucursales
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.nombre),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setS(() => sucursalId = v!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: numero,
                      decoration: const InputDecoration(
                        labelText: 'Número de Habitación',
                        prefixIcon: Icon(Icons.door_front_door_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: tipo,
                      decoration: const InputDecoration(
                        labelText: 'Tipo',
                        prefixIcon: Icon(Icons.bed_rounded),
                      ),
                      items: ['simple', 'doble', 'suite']
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setS(() => tipo = v!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: tarifa,
                      decoration: const InputDecoration(
                        labelText: 'Tarifa Base',
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text(
                        '¿Tiene Jacuzzi?',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      value: jacuzzi,
                      activeColor: AppColors.accent,
                      onChanged: (v) => setS(() => jacuzzi = v),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                        ),
                        onPressed: () async {
                          final nueva = Habitacion(
                            id: h?.id,
                            sucursalId: sucursalId,
                            numero: numero.text,
                            tipo: tipo,
                            tarifaBase: double.parse(tarifa.text),
                            estado: 'disponible',
                            tieneJacuzzi: jacuzzi,
                          );
                          try {
                            if (h == null)
                              await _service.crear(nueva);
                            else
                              await _service.actualizar(nueva);
                            if (mounted) Navigator.pop(context);
                            cargar();
                          } catch (e) {
                            _snack('Error: $e');
                          }
                        },
                        child: const Text('Guardar Habitación'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      loading: loading,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Habitaciones'),
          backgroundColor: Colors.transparent,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => guardar(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva'),
          backgroundColor: AppColors.accent,
        ),
        body: habitaciones.isEmpty
            ? const EmptyState(
                message: 'No hay habitaciones',
                icon: Icons.bed_rounded,
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: habitaciones.length,
                itemBuilder: (_, i) {
                  final h = habitaciones[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: _colorForTipo(h.tipo),
                        width: 1.5,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _colorForTipo(h.tipo).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          h.tipo == 'suite'
                              ? Icons.star_rounded
                              : Icons.bed_rounded,
                          color: _colorForTipo(h.tipo),
                          size: 30,
                        ),
                      ),
                      title: Text(
                        'Hab. ${h.numero}',
                        style: AppTextStyles.cardTitle,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '${h.tipo.toUpperCase()} · \$${h.tarifaBase}',
                            style: AppTextStyles.bodySmall,
                          ),
                          if (h.tieneJacuzzi)
                            const Text(
                              '🛁 Con Jacuzzi',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.accent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: AppColors.info,
                            ),
                            onPressed: () => guardar(h: h),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_rounded,
                              color: AppColors.danger,
                            ),
                            onPressed: () async {
                              final ok = await confirmDialog(
                                context,
                                title: 'Eliminar',
                                message: '¿Borrar habitación ${h.numero}?',
                              );
                              if (ok) {
                                await _service.eliminar(h.id!);
                                cargar();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
