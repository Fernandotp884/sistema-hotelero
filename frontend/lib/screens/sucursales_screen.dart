import 'package:flutter/material.dart';

import '../models/sucursal.dart';
import '../models/hotel.dart';
import '../services/sucursal_service.dart';
import '../services/hotel_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_overlay.dart';

class AppSucursalesScreen extends StatefulWidget {
  const AppSucursalesScreen({super.key});
  @override
  State<AppSucursalesScreen> createState() => _AppSucursalesScreenState();
}

class _AppSucursalesScreenState extends State<AppSucursalesScreen> {
  final _service = SucursalService();
  final _hotelService = HotelService();
  List<Sucursal> sucursales = [];
  List<Hotel> hoteles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    setState(() => loading = true);
    try {
      sucursales = await _service.listar();
      hoteles = await _hotelService.listar();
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

  Future<void> guardar({Sucursal? s}) async {
    final nombre = TextEditingController(text: s?.nombre ?? '');
    final ciudad = TextEditingController(text: s?.ciudad ?? '');
    final tel = TextEditingController(text: s?.telefono ?? '');
    int hotelId = s?.hotelId ?? (hoteles.isNotEmpty ? hoteles.first.id! : 0);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: AppColors.secondaryGradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_city_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      s == null ? 'Nueva Sucursal' : 'Editar Sucursal',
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
                      value: hotelId,
                      decoration: const InputDecoration(
                        labelText: 'Hotel',
                        prefixIcon: Icon(Icons.business_rounded),
                      ),
                      items: hoteles
                          .map(
                            (h) => DropdownMenuItem(
                              value: h.id,
                              child: Text(h.nombre),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setS(() => hotelId = v!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nombre,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.location_city_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: ciudad,
                      decoration: const InputDecoration(
                        labelText: 'Ciudad',
                        prefixIcon: Icon(Icons.map_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: tel,
                      decoration: const InputDecoration(
                        labelText: 'Teléfono',
                        prefixIcon: Icon(Icons.phone_rounded),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        onPressed: () async {
                          final nueva = Sucursal(
                            id: s?.id,
                            hotelId: hotelId,
                            nombre: nombre.text,
                            ciudad: ciudad.text,
                            telefono: tel.text,
                          );
                          try {
                            if (s == null)
                              await _service.crear(nueva);
                            else
                              await _service.actualizar(nueva);
                            if (mounted) Navigator.pop(context);
                            cargar();
                          } catch (e) {
                            _snack('Error: $e');
                          }
                        },
                        child: const Text('Guardar Sucursal'),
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
          title: const Text('Sucursales'),
          backgroundColor: Colors.transparent,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => guardar(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva'),
          backgroundColor: AppColors.secondary,
        ),
        body: sucursales.isEmpty
            ? const EmptyState(
                message: 'No hay sucursales',
                icon: Icons.location_city_rounded,
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: sucursales.length,
                itemBuilder: (_, i) {
                  final s = sucursales[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(
                        color: AppColors.secondary,
                        width: 1.5,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.location_city_rounded,
                          color: AppColors.secondary,
                          size: 30,
                        ),
                      ),
                      title: Text(s.nombre, style: AppTextStyles.cardTitle),
                      subtitle: Text(
                        '${s.ciudad} · Tel: ${s.telefono}',
                        style: AppTextStyles.bodySmall,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: AppColors.info,
                            ),
                            onPressed: () => guardar(s: s),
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
                                message: '¿Borrar ${s.nombre}?',
                              );
                              if (ok) {
                                await _service.eliminar(s.id!);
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
