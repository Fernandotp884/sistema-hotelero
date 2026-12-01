import 'package:flutter/material.dart';

import '../models/servicio.dart';
import '../services/servicio_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_overlay.dart';

class AppServiciosScreen extends StatefulWidget {
  const AppServiciosScreen({super.key});
  @override
  State<AppServiciosScreen> createState() => _AppServiciosScreenState();
}

class _AppServiciosScreenState extends State<AppServiciosScreen> {
  final _service = ServicioService();
  List<Servicio> servicios = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    setState(() => loading = true);
    try {
      servicios = await _service.listar();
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

  Future<void> guardar({Servicio? s}) async {
    final nombre = TextEditingController(text: s?.nombre ?? '');
    final precio = TextEditingController(text: s?.precioBase.toString() ?? '');
    final cat = TextEditingController(text: s?.categoria ?? '');
    bool porNoche = s?.esPorNoche ?? false;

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
                  gradient: LinearGradient(
                    colors: [AppColors.tertiary, Color(0xFF26A69A)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.room_service_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      s == null ? 'Nuevo Servicio' : 'Editar Servicio',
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
                    TextField(
                      controller: nombre,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del Servicio',
                        prefixIcon: Icon(Icons.room_service_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: precio,
                      decoration: const InputDecoration(
                        labelText: 'Precio Base',
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: cat,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: Icon(Icons.category_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text(
                        '¿Se cobra por noche?',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      value: porNoche,
                      activeColor: AppColors.tertiary,
                      onChanged: (v) => setS(() => porNoche = v),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.tertiary,
                        ),
                        onPressed: () async {
                          final nuevo = Servicio(
                            id: s?.id,
                            nombre: nombre.text,
                            precioBase: double.parse(precio.text),
                            categoria: cat.text,
                            esPorNoche: porNoche,
                          );
                          try {
                            if (s == null)
                              await _service.crear(nuevo);
                            else
                              await _service.actualizar(nuevo);
                            if (mounted) Navigator.pop(context);
                            cargar();
                          } catch (e) {
                            _snack('Error: $e');
                          }
                        },
                        child: const Text('Guardar Servicio'),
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
          title: const Text('Servicios'),
          backgroundColor: Colors.transparent,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => guardar(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nuevo'),
          backgroundColor: AppColors.tertiary,
        ),
        body: servicios.isEmpty
            ? const EmptyState(
                message: 'No hay servicios',
                icon: Icons.room_service_rounded,
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: servicios.length,
                itemBuilder: (_, i) {
                  final s = servicios[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(
                        color: AppColors.tertiary,
                        width: 1.5,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.tertiary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.room_service_rounded,
                          color: AppColors.tertiary,
                          size: 30,
                        ),
                      ),
                      title: Text(s.nombre, style: AppTextStyles.cardTitle),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '\$${s.precioBase} · ${s.categoria}',
                            style: AppTextStyles.bodySmall,
                          ),
                          if (s.esPorNoche)
                            const Text(
                              '🌙 Se cobra por noche',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.tertiary,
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
