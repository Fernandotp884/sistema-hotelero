import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/usuario_service.dart';

Future<void> mostrarDialogoCrearUsuario(
  BuildContext context, {
  VoidCallback? onActualizado,
}) async {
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
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (ok) onActualizado?.call();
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

Future<void> mostrarDialogoGestionUsuarios(BuildContext context) async {
  if (!UsuarioService.esAdmin) return;
  final service = UsuarioService();

  await showDialog(
    context: context,
    builder: (dialogContext) {
      List<Usuario> usuarios = [];
      bool cargando = true;
      bool iniciado = false;

      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> cargarLista() async {
            setState(() => cargando = true);
            final lista = await service.obtenerTodos();
            if (context.mounted) {
              setState(() {
                usuarios = lista;
                cargando = false;
              });
            }
          }

          if (!iniciado) {
            iniciado = true;
            cargarLista();
          }

          return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Usuarios registrados'),
                IconButton(
                  tooltip: 'Nuevo usuario',
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  onPressed: () async {
                    await mostrarDialogoCrearUsuario(
                      context,
                      onActualizado: cargarLista,
                    );
                  },
                ),
              ],
            ),
            content: SizedBox(
              width: 420,
              height: 320,
              child: cargando
                  ? const Center(child: CircularProgressIndicator())
                  : usuarios.isEmpty
                  ? const Center(child: Text('No hay usuarios para mostrar'))
                  : ListView.separated(
                      itemCount: usuarios.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final u = usuarios[i];
                        final esMiCuenta =
                            u.id == UsuarioService.usuarioActual?.id;
                        return ListTile(
                          leading: const Icon(Icons.person_rounded),
                          title: Text(u.username),
                          subtitle: Text('Rol: ${u.rol}'),
                          trailing: esMiCuenta
                              ? const Chip(label: Text('Tú'))
                              : IconButton(
                                  tooltip: 'Eliminar usuario',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    final eliminado = await service
                                        .eliminarUsuario(u.id);
                                    if (eliminado) {
                                      await cargarLista();
                                    }
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            eliminado
                                                ? 'Usuario ${u.username} eliminado'
                                                : 'No se pudo eliminar el usuario',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cerrar'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> mostrarDialogoEditarPerfil(
  BuildContext context, {
  VoidCallback? onGuardado,
}) async {
  final actual = UsuarioService.usuarioActual;
  if (actual == null) return;

  final usernameCtrl = TextEditingController(text: actual.username);
  final service = UsuarioService();

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Editar mi perfil'),
        content: TextField(
          controller: usernameCtrl,
          decoration: const InputDecoration(
            labelText: 'Nuevo nombre de usuario',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final ok = await service.editarPerfil(
                nuevoUsername: usernameCtrl.text.trim(),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (ok) onGuardado?.call();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'Perfil actualizado'
                          : 'No se pudo actualizar el perfil',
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
}

Future<void> mostrarDialogoCambiarPassword(BuildContext context) async {
  final actualCtrl = TextEditingController();
  final nuevaCtrl = TextEditingController();
  final service = UsuarioService();

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Cambiar contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: actualCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña actual'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nuevaCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Nueva contraseña'),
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
              final ok = await service.cambiarPassword(
                passwordActual: actualCtrl.text,
                passwordNueva: nuevaCtrl.text,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok ? 'Contraseña actualizada' : 'No se pudo cambiar la contraseña (revisa la actual)',
                    ),
                  ),
                );
              }
            },
            child: const Text('Actualizar'),
          ),
        ],
      );
    },
  );
}
