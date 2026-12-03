import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/usuario_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class UsuariosScreen extends StatefulWidget {
  final int initialTabIndex;

  const UsuariosScreen({super.key, this.initialTabIndex = 0});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen>
    with SingleTickerProviderStateMixin {
  final _service = UsuarioService();
  late final TabController _tabController;

  late final TextEditingController _usernameCtrl;
  final _passActualCtrl = TextEditingController();
  final _passNuevaCtrl = TextEditingController();

  List<Usuario> _usuarios = [];
  bool _cargandoLista = false;
  bool _guardandoPerfil = false;
  bool _guardandoPass = false;

  @override
  void initState() {
    super.initState();
    final esAdmin = UsuarioService.esAdmin;
    final tabCount = esAdmin ? 2 : 1;
    final safeIndex = widget.initialTabIndex.clamp(0, tabCount - 1);

    _tabController = TabController(
      length: tabCount,
      vsync: this,
      initialIndex: safeIndex,
    );

    _usernameCtrl = TextEditingController(
      text: UsuarioService.usuarioActual?.username ?? '',
    );

    if (esAdmin) {
      _cargarUsuarios();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _usernameCtrl.dispose();
    _passActualCtrl.dispose();
    _passNuevaCtrl.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cargarUsuarios() async {
    if (!UsuarioService.esAdmin) return;
    setState(() => _cargandoLista = true);
    final lista = await _service.obtenerTodos();
    if (!mounted) return;
    setState(() {
      _usuarios = lista;
      _cargandoLista = false;
    });
  }

  Future<void> _guardarPerfil() async {
    final nuevoUsername = _usernameCtrl.text.trim();
    if (nuevoUsername.isEmpty) {
      _mostrarMensaje('El nombre de usuario no puede estar vacío');
      return;
    }

    setState(() => _guardandoPerfil = true);
    final ok = await _service.editarPerfil(nuevoUsername: nuevoUsername);
    if (!mounted) return;
    setState(() => _guardandoPerfil = false);

    if (ok) {
      _usernameCtrl.text =
          UsuarioService.usuarioActual?.username ?? nuevoUsername;
      _mostrarMensaje('Perfil actualizado correctamente');
      if (UsuarioService.esAdmin) {
        await _cargarUsuarios();
      }
    } else {
      _mostrarMensaje('No se pudo actualizar el perfil');
    }
  }

  Future<void> _actualizarPassword() async {
    final actual = _passActualCtrl.text;
    final nueva = _passNuevaCtrl.text;

    if (actual.isEmpty || nueva.isEmpty) {
      _mostrarMensaje('Completa la contraseña actual y la nueva');
      return;
    }

    setState(() => _guardandoPass = true);
    final ok = await _service.cambiarPassword(
      passwordActual: actual,
      passwordNueva: nueva,
    );
    if (!mounted) return;
    setState(() => _guardandoPass = false);

    if (ok) {
      _passActualCtrl.clear();
      _passNuevaCtrl.clear();
      _mostrarMensaje('Contraseña actualizada correctamente');
    } else {
      _mostrarMensaje('No se pudo cambiar la contraseña (revisa la actual)');
    }
  }

  Future<void> _abrirDialogoNuevoUsuario() async {
    if (!UsuarioService.esAdmin) return;

    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String rolSeleccionado = 'recepcionista';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Crear nuevo usuario'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: userCtrl,
                    decoration: const InputDecoration(labelText: 'Usuario'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Contraseña'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: rolSeleccionado,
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
                        setDialogState(() => rolSeleccionado = val);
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
                    final ok = await _service.crearUsuario(
                      username: userCtrl.text,
                      password: passCtrl.text,
                      rol: rolSeleccionado,
                    );
                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                    if (ok) {
                      _mostrarMensaje('Usuario creado correctamente');
                      await _cargarUsuarios();
                    } else {
                      _mostrarMensaje('No se pudo crear el usuario');
                    }
                  },
                  child: const Text('Crear'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmarEliminar(Usuario target) async {
    if (!UsuarioService.esAdmin) return;
    if (target.id == UsuarioService.usuarioActual?.id) {
      _mostrarMensaje('No puedes eliminar tu propia cuenta activa');
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Text(
          '¿Seguro que deseas eliminar a "${target.username}" (${target.rol})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final ok = await _service.eliminarUsuario(target.id);
    if (ok) {
      _mostrarMensaje('Usuario "${target.username}" eliminado');
      await _cargarUsuarios();
    } else {
      _mostrarMensaje('No se pudo eliminar el usuario');
    }
  }

  Widget _buildTabCuenta() {
    final usuario = UsuarioService.usuarioActual;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Editar Perfil', style: AppTextStyles.h3),
              const SizedBox(height: 4),
              Text(
                'Rol actual: ${usuario?.rol ?? 'desconocido'}',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre de usuario',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _guardandoPerfil ? null : _guardarPerfil,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(
                    _guardandoPerfil ? 'Guardando...' : 'Guardar perfil',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cambiar Contraseña', style: AppTextStyles.h3),
              const SizedBox(height: 14),
              TextField(
                controller: _passActualCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña actual',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passNuevaCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nueva contraseña',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _guardandoPass ? null : _actualizarPassword,
                  icon: const Icon(Icons.lock_reset_rounded),
                  label: Text(
                    _guardandoPass
                        ? 'Actualizando...'
                        : 'Actualizar contraseña',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabAdminUsuarios() {
    if (!UsuarioService.esAdmin) {
      return const Center(child: Text('Acceso restringido a administradores'));
    }

    if (_cargandoLista) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _cargarUsuarios,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: _usuarios.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final u = _usuarios[index];
          final esMismaCuenta = u.id == UsuarioService.usuarioActual?.id;

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6),
              ],
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: Text(u.username),
              subtitle: Text('ID: ${u.id} · Rol: ${u.rol}'),
              trailing: esMismaCuenta
                  ? const Chip(label: Text('Tú'))
                  : IconButton(
                      tooltip: 'Eliminar usuario',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                      ),
                      onPressed: () => _confirmarEliminar(u),
                    ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esAdmin = UsuarioService.esAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Cuenta y Usuarios'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            const Tab(
              icon: Icon(Icons.account_circle_rounded),
              text: 'Mi Cuenta',
            ),
            if (esAdmin)
              const Tab(icon: Icon(Icons.group_rounded), text: 'Usuarios'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildTabCuenta(), if (esAdmin) _buildTabAdminUsuarios()],
      ),
      floatingActionButton: esAdmin
          ? FloatingActionButton.extended(
              onPressed: _abrirDialogoNuevoUsuario,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Nuevo usuario'),
            )
          : null,
    );
  }
}
