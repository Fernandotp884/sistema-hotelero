import 'package:flutter/material.dart';

import '../models/cliente.dart';
import '../services/cliente_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_overlay.dart';

class AppClientesScreen extends StatefulWidget {
  const AppClientesScreen({super.key});
  @override
  State<AppClientesScreen> createState() => _AppClientesScreenState();
}

class _AppClientesScreenState extends State<AppClientesScreen> {
  final _service = ClienteService();
  List<Cliente> clientes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    setState(() => loading = true);
    try {
      clientes = await _service.listar();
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

  Future<void> guardar({Cliente? c}) async {
    final nombre = TextEditingController(text: c?.nombre ?? '');
    final email = TextEditingController(text: c?.email ?? '');
    final tel = TextEditingController(text: c?.telefono ?? '');
    final doc = TextEditingController(text: c?.documento ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
                    Icons.person_add_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    c == null ? 'Nuevo Cliente' : 'Editar Cliente',
                    style: AppTextStyles.h3.copyWith(color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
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
                    'Nombre Completo',
                    Icons.person_rounded,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    email,
                    'Correo Electrónico',
                    Icons.email_rounded,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(tel, 'Teléfono', Icons.phone_rounded),
                  const SizedBox(height: 16),
                  _buildTextField(doc, 'Documento/ID', Icons.badge_rounded),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                      ),
                      onPressed: () async {
                        final nuevo = Cliente(
                          id: c?.id,
                          nombre: nombre.text,
                          email: email.text,
                          telefono: tel.text,
                          documento: doc.text,
                        );
                        try {
                          if (c == null)
                            await _service.crear(nuevo);
                          else
                            await _service.actualizar(nuevo);
                          if (mounted) Navigator.pop(context);
                          cargar();
                        } catch (e) {
                          _snack('Error: $e');
                        }
                      },
                      child: const Text('Guardar Cliente'),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
        prefixIcon: Icon(icon, color: AppColors.secondary),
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
          title: const Text('Clientes'),
          backgroundColor: Colors.transparent,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => guardar(),
          icon: const Icon(Icons.person_add_rounded),
          label: const Text('Nuevo'),
          backgroundColor: AppColors.secondary,
        ),
        body: clientes.isEmpty
            ? const EmptyState(
                message: 'No hay clientes',
                icon: Icons.people_rounded,
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: clientes.length,
                itemBuilder: (_, i) {
                  final c = clientes[i];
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
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundColor: AppColors.secondary.withOpacity(0.2),
                        child: Text(
                          c.nombre.isNotEmpty ? c.nombre[0].toUpperCase() : '?',
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      title: Text(c.nombre, style: AppTextStyles.cardTitle),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(c.email, style: AppTextStyles.bodySmall),
                          Text(c.telefono, style: AppTextStyles.bodySmall),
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
                            onPressed: () => guardar(c: c),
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
                                message: '¿Borrar a ${c.nombre}?',
                              );
                              if (ok) {
                                await _service.eliminar(c.id!);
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
