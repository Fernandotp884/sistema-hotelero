import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../services/hotel_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_overlay.dart';

class AppHotelesScreen extends StatefulWidget {
  const AppHotelesScreen({super.key});
  @override
  State<AppHotelesScreen> createState() => _AppHotelesScreenState();
}

class _AppHotelesScreenState extends State<AppHotelesScreen> {
  final _service = HotelService();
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
      hoteles = await _service.listar();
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

  Future<void> guardar({Hotel? h}) async {
    final nombre = TextEditingController(text: h?.nombre ?? '');
    final dir = TextEditingController(text: h?.direccion ?? '');
    final tel = TextEditingController(text: h?.telefono ?? '');
    int cat = h?.categoria ?? 3;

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
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.business_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      h == null ? 'Nuevo Hotel' : 'Editar Hotel',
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
                    _buildTextField(
                      nombre,
                      'Nombre del Hotel',
                      Icons.business_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      dir,
                      'Dirección',
                      Icons.location_on_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(tel, 'Teléfono', Icons.phone_rounded),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: cat,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: Icon(
                          Icons.star_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      items: [1, 2, 3, 4, 5]
                          .map(
                            (n) => DropdownMenuItem(
                              value: n,
                              child: Text('$n Estrellas'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setS(() => cat = v!),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () async {
                          final nuevo = Hotel(
                            id: h?.id,
                            nombre: nombre.text,
                            direccion: dir.text,
                            categoria: cat,
                            telefono: tel.text,
                          );
                          try {
                            if (h == null)
                              await _service.crear(nuevo);
                            else
                              await _service.actualizar(nuevo);
                            if (mounted) Navigator.pop(context);
                            cargar();
                          } catch (e) {
                            _snack('Error: $e');
                          }
                        },
                        child: const Text('Guardar Hotel'),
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

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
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
          title: const Text('Hoteles'),
          backgroundColor: Colors.transparent,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => guardar(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nuevo'),
          backgroundColor: AppColors.primary,
        ),
        body: hoteles.isEmpty
            ? const EmptyState(
                message: 'No hay hoteles registrados',
                icon: Icons.business_rounded,
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: hoteles.length,
                itemBuilder: (_, i) {
                  final h = hoteles[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.business_rounded,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),
                      title: Text(h.nombre, style: AppTextStyles.cardTitle),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Row(
                            children: List.generate(
                              h.categoria,
                              (_) => const Icon(
                                Icons.star_rounded,
                                color: AppColors.warning,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(h.direccion, style: AppTextStyles.bodySmall),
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
                                message: '¿Borrar ${h.nombre}?',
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
