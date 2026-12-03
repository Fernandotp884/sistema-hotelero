import 'package:flutter/material.dart';

import '../services/acompanante_service.dart';
import '../services/bitacora_service.dart';
import '../services/inventario_service.dart';
import '../services/mantenimiento_service.dart';
import '../services/promocion_service.dart';
import '../services/usuario_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class OperacionExtraScreen extends StatefulWidget {
  final int initialTabIndex;

  const OperacionExtraScreen({super.key, this.initialTabIndex = 0});

  @override
  State<OperacionExtraScreen> createState() => _OperacionExtraScreenState();
}

class _OperacionExtraScreenState extends State<OperacionExtraScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final _mantService = MantenimientoService();
  final _promoService = PromocionService();
  final _acompService = AcompananteService();
  final _invService = InventarioService();
  final _bitacoraService = BitacoraService();

  List<dynamic> _mantenimientos = [];
  List<dynamic> _promociones = [];
  List<dynamic> _acompanantes = [];
  List<dynamic> _inventario = [];
  List<dynamic> _bitacora = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final safeIndex = widget.initialTabIndex.clamp(0, 4);
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: safeIndex,
    );
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _cargarTodo();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _msg(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cargarTodo() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      _mantService.listar(),
      _promoService.listar(),
      _acompService.listar(),
      _invService.listar(),
      _bitacoraService.listar(),
    ]);
    if (!mounted) return;
    setState(() {
      _mantenimientos = results[0];
      _promociones = results[1];
      _acompanantes = results[2];
      _inventario = results[3];
      _bitacora = results[4];
      _loading = false;
    });
  }

  Future<void> _registrarBitacora(String accion, String detalle) async {
    await _bitacoraService.registrar(
      usuarioId: UsuarioService.usuarioActual?.id,
      accion: accion,
      detalle: detalle,
    );
  }

  Future<void> _dialogoMantenimiento({Map<String, dynamic>? item}) async {
    final habCtrl = TextEditingController(
      text: item?['habitacion_id']?.toString() ?? '',
    );
    final descCtrl = TextEditingController(
      text: item?['descripcion']?.toString() ?? '',
    );
    String estado = item?['estado']?.toString() ?? 'pendiente';

    await showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDlg) => AlertDialog(
          title: Text(
            item == null ? 'Nuevo mantenimiento' : 'Editar mantenimiento',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: habCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ID Habitación'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: estado,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: const [
                  DropdownMenuItem(
                    value: 'pendiente',
                    child: Text('Pendiente'),
                  ),
                  DropdownMenuItem(
                    value: 'en_proceso',
                    child: Text('En proceso'),
                  ),
                  DropdownMenuItem(value: 'resuelto', child: Text('Resuelto')),
                ],
                onChanged: (v) {
                  if (v != null) setDlg(() => estado = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final habId = int.tryParse(habCtrl.text.trim());
                final desc = descCtrl.text.trim();
                if (habId == null || desc.isEmpty) {
                  _msg('Ingresa ID de habitación válido y descripción');
                  return;
                }
                final payload = {
                  'habitacion_id': habId,
                  'reportado_por': UsuarioService.usuarioActual?.id,
                  'descripcion': desc,
                  'estado': estado,
                };
                final ok = item == null
                    ? await _mantService.crear(payload)
                    : await _mantService.actualizar(item['id'] as int, payload);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                if (ok) {
                  await _registrarBitacora(
                    item == null
                        ? 'CREAR_MANTENIMIENTO'
                        : 'ACTUALIZAR_MANTENIMIENTO',
                    'Habitación #$habId ($estado): $desc',
                  );
                  _msg('Mantenimiento guardado');
                  await _cargarTodo();
                } else {
                  _msg('No se pudo guardar el mantenimiento');
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMantenimientoTab() {
    if (_mantenimientos.isEmpty) {
      return const Center(child: Text('Sin registros de mantenimiento'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: _mantenimientos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final m = Map<String, dynamic>.from(_mantenimientos[i] as Map);
        return Card(
          child: ListTile(
            leading: const Icon(Icons.build_rounded, color: AppColors.warning),
            title: Text('Habitación #${m['habitacion_id']} · ${m['estado']}'),
            subtitle: Text('${m['descripcion']}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => _dialogoMantenimiento(item: m),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                  onPressed: () async {
                    final ok = await _mantService.eliminar(m['id'] as int);
                    if (ok) {
                      await _registrarBitacora(
                        'ELIMINAR_MANTENIMIENTO',
                        'Eliminado mantenimiento #${m['id']}',
                      );
                      _msg('Registro eliminado');
                      await _cargarTodo();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _dialogoPromocion({Map<String, dynamic>? item}) async {
    final sucCtrl = TextEditingController(
      text: item?['sucursal_id']?.toString() ?? '',
    );
    final nomCtrl = TextEditingController(
      text: item?['nombre']?.toString() ?? '',
    );
    final codCtrl = TextEditingController(
      text: item?['codigo']?.toString() ?? '',
    );
    final descCtrl = TextEditingController(
      text: item?['descuento_porcentaje']?.toString() ?? '10',
    );
    final iniCtrl = TextEditingController(
      text: item?['fecha_inicio']?.toString() ?? '2026-12-01',
    );
    final finCtrl = TextEditingController(
      text: item?['fecha_fin']?.toString() ?? '2026-12-31',
    );
    bool activa = item?['activa'] == true || item?['activa'] == 1;

    await showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDlg) => AlertDialog(
          title: Text(item == null ? 'Nueva promoción' : 'Editar promoción'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: codCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Código (opcional)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Descuento (%)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: sucCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'ID Sucursal (opcional)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: iniCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Fecha inicio (YYYY-MM-DD)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: finCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Fecha fin (YYYY-MM-DD)',
                  ),
                ),
                SwitchListTile(
                  title: const Text('Activa'),
                  value: activa,
                  onChanged: (v) => setDlg(() => activa = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nombre = nomCtrl.text.trim();
                final desc = double.tryParse(descCtrl.text.trim()) ?? 0;
                if (nombre.isEmpty) {
                  _msg('El nombre de la promoción es obligatorio');
                  return;
                }
                final payload = {
                  'sucursal_id': int.tryParse(sucCtrl.text.trim()),
                  'nombre': nombre,
                  'codigo': codCtrl.text.trim().isEmpty
                      ? null
                      : codCtrl.text.trim(),
                  'descuento_porcentaje': desc,
                  'fecha_inicio': iniCtrl.text.trim(),
                  'fecha_fin': finCtrl.text.trim(),
                  'activa': activa,
                };
                final ok = item == null
                    ? await _promoService.crear(payload)
                    : await _promoService.actualizar(
                        item['id'] as int,
                        payload,
                      );
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                if (ok) {
                  await _registrarBitacora(
                    item == null ? 'CREAR_PROMOCION' : 'ACTUALIZAR_PROMOCION',
                    'Promoción "$nombre" ($desc%)',
                  );
                  _msg('Promoción guardada');
                  await _cargarTodo();
                } else {
                  _msg('No se pudo guardar la promoción');
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromocionesTab() {
    if (_promociones.isEmpty) {
      return const Center(child: Text('Sin promociones registradas'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: _promociones.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final p = Map<String, dynamic>.from(_promociones[i] as Map);
        final estaActiva = p['activa'] == true || p['activa'] == 1;
        return Card(
          child: ListTile(
            leading: Icon(
              Icons.local_offer_rounded,
              color: estaActiva ? AppColors.success : Colors.grey,
            ),
            title: Text('${p['nombre']} (${p['descuento_porcentaje']}%)'),
            subtitle: Text(
              '${p['fecha_inicio']} al ${p['fecha_fin']}${p['codigo'] != null ? ' · Código: ${p['codigo']}' : ''}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => _dialogoPromocion(item: p),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                  onPressed: () async {
                    final ok = await _promoService.eliminar(p['id'] as int);
                    if (ok) {
                      _msg('Promoción eliminada');
                      await _cargarTodo();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _dialogoAcompanante({Map<String, dynamic>? item}) async {
    final resCtrl = TextEditingController(
      text: item?['reserva_id']?.toString() ?? '',
    );
    final nomCtrl = TextEditingController(
      text: item?['nombre_completo']?.toString() ?? '',
    );
    final relCtrl = TextEditingController(
      text: item?['parentesco_o_relacion']?.toString() ?? '',
    );
    final docCtrl = TextEditingController(
      text: item?['documento_identidad']?.toString() ?? '',
    );
    final edadCtrl = TextEditingController(
      text: item?['edad']?.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(item == null ? 'Nuevo acompañante' : 'Editar acompañante'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: resCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ID Reserva'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nomCtrl,
                decoration: const InputDecoration(labelText: 'Nombre completo'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: relCtrl,
                decoration: const InputDecoration(
                  labelText: 'Parentesco / relación',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: docCtrl,
                decoration: const InputDecoration(
                  labelText: 'Documento de identidad',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: edadCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Edad'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final reservaId = int.tryParse(resCtrl.text.trim());
              final nombre = nomCtrl.text.trim();
              if (reservaId == null || nombre.isEmpty) {
                _msg('Ingresa ID de reserva válido y nombre completo');
                return;
              }
              final payload = {
                'reserva_id': reservaId,
                'nombre_completo': nombre,
                'parentesco_o_relacion': relCtrl.text.trim().isEmpty
                    ? null
                    : relCtrl.text.trim(),
                'documento_identidad': docCtrl.text.trim().isEmpty
                    ? null
                    : docCtrl.text.trim(),
                'edad': int.tryParse(edadCtrl.text.trim()),
              };
              final ok = item == null
                  ? await _acompService.crear(payload)
                  : await _acompService.actualizar(item['id'] as int, payload);
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              if (ok) {
                await _registrarBitacora(
                  item == null ? 'AGREGAR_ACOMPANANTE' : 'EDITAR_ACOMPANANTE',
                  '$nombre en reserva #$reservaId',
                );
                _msg('Acompañante guardado');
                await _cargarTodo();
              } else {
                _msg('No se pudo guardar el acompañante');
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Widget _buildAcompanantesTab() {
    if (_acompanantes.isEmpty) {
      return const Center(child: Text('Sin acompañantes registrados'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: _acompanantes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final a = Map<String, dynamic>.from(_acompanantes[i] as Map);
        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.group_add_rounded,
              color: AppColors.primary,
            ),
            title: Text('${a['nombre_completo']}'),
            subtitle: Text(
              'Reserva #${a['reserva_id']}${a['parentesco_o_relacion'] != null ? ' · ${a['parentesco_o_relacion']}' : ''}${a['edad'] != null ? ' · ${a['edad']} años' : ''}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => _dialogoAcompanante(item: a),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                  onPressed: () async {
                    final ok = await _acompService.eliminar(a['id'] as int);
                    if (ok) {
                      _msg('Acompañante eliminado');
                      await _cargarTodo();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _dialogoInventario({Map<String, dynamic>? item}) async {
    final sucCtrl = TextEditingController(
      text: item?['sucursal_id']?.toString() ?? '',
    );
    final nomCtrl = TextEditingController(
      text: item?['nombre']?.toString() ?? '',
    );
    final catCtrl = TextEditingController(
      text: item?['categoria']?.toString() ?? 'general',
    );
    final cantCtrl = TextEditingController(
      text: item?['cantidad_actual']?.toString() ?? '0',
    );
    final minCtrl = TextEditingController(
      text: item?['stock_minimo']?.toString() ?? '5',
    );

    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(item == null ? 'Nuevo insumo' : 'Editar insumo'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: sucCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ID Sucursal'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nomCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: catCtrl,
                decoration: const InputDecoration(labelText: 'Categoría'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cantCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cantidad actual'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: minCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock mínimo'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final sucId = int.tryParse(sucCtrl.text.trim());
              final nombre = nomCtrl.text.trim();
              if (sucId == null || nombre.isEmpty) {
                _msg('Ingresa ID de sucursal válido y nombre del insumo');
                return;
              }
              final payload = {
                'sucursal_id': sucId,
                'nombre': nombre,
                'categoria': catCtrl.text.trim().isEmpty
                    ? 'general'
                    : catCtrl.text.trim(),
                'cantidad_actual': int.tryParse(cantCtrl.text.trim()) ?? 0,
                'stock_minimo': int.tryParse(minCtrl.text.trim()) ?? 5,
              };
              final ok = item == null
                  ? await _invService.crear(payload)
                  : await _invService.actualizar(item['id'] as int, payload);
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              if (ok) {
                await _registrarBitacora(
                  item == null ? 'CREAR_INSUMO' : 'ACTUALIZAR_INSUMO',
                  '$nombre en sucursal #$sucId',
                );
                _msg('Insumo guardado');
                await _cargarTodo();
              } else {
                _msg('No se pudo guardar el insumo');
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Widget _buildInventarioTab() {
    if (_inventario.isEmpty) {
      return const Center(child: Text('Sin insumos registrados'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: _inventario.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final item = Map<String, dynamic>.from(_inventario[i] as Map);
        final bajoStock =
            item['bajo_stock'] == true ||
            ((int.tryParse('${item['cantidad_actual']}') ?? 0) <=
                (int.tryParse('${item['stock_minimo']}') ?? 5));
        return Card(
          child: ListTile(
            leading: Icon(
              Icons.inventory_2_rounded,
              color: bajoStock ? AppColors.danger : AppColors.secondary,
            ),
            title: Text('${item['nombre']} (${item['categoria']})'),
            subtitle: Text(
              'Sucursal #${item['sucursal_id']} · Stock: ${item['cantidad_actual']} / Mín: ${item['stock_minimo']}${bajoStock ? ' · BAJO STOCK' : ''}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => _dialogoInventario(item: item),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                  onPressed: () async {
                    final ok = await _invService.eliminar(item['id'] as int);
                    if (ok) {
                      _msg('Insumo eliminado');
                      await _cargarTodo();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBitacoraTab() {
    if (_bitacora.isEmpty) {
      return const Center(child: Text('Sin eventos en la bitácora'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: _bitacora.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final b = Map<String, dynamic>.from(_bitacora[i] as Map);
        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.history_rounded,
              color: AppColors.primary,
            ),
            title: Text('${b['accion']}'),
            subtitle: Text(
              '${b['detalle'] ?? ''} · Usuario ID: ${b['usuario_id'] ?? '-'} · ${b['fecha'] ?? ''}',
              style: AppTextStyles.bodySmall,
            ),
          ),
        );
      },
    );
  }

  FloatingActionButton? _buildFab() {
    switch (_tabController.index) {
      case 0:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoMantenimiento(),
          icon: const Icon(Icons.add),
          label: const Text('Mantenimiento'),
        );
      case 1:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoPromocion(),
          icon: const Icon(Icons.add),
          label: const Text('Promoción'),
        );
      case 2:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoAcompanante(),
          icon: const Icon(Icons.add),
          label: const Text('Acompañante'),
        );
      case 3:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoInventario(),
          icon: const Icon(Icons.add),
          label: const Text('Insumo'),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Operación y Módulos Extra'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.build_rounded), text: 'Mantenimiento'),
            Tab(icon: Icon(Icons.local_offer_rounded), text: 'Promociones'),
            Tab(icon: Icon(Icons.group_add_rounded), text: 'Acompañantes'),
            Tab(icon: Icon(Icons.inventory_2_rounded), text: 'Inventario'),
            Tab(icon: Icon(Icons.history_rounded), text: 'Bitácora'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarTodo,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildMantenimientoTab(),
                  _buildPromocionesTab(),
                  _buildAcompanantesTab(),
                  _buildInventarioTab(),
                  _buildBitacoraTab(),
                ],
              ),
            ),
      floatingActionButton: _buildFab(),
    );
  }
}
