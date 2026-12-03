import 'package:flutter/material.dart';

import '../services/acompanante_service.dart';
import '../services/api_service.dart';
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

  List<dynamic> _habitaciones = [];
  List<dynamic> _sucursales = [];
  List<dynamic> _reservas = [];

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<List<dynamic>> _getListaConReintento(String path) async {
    for (int intento = 0; intento < 2; intento++) {
      try {
        final res = await ApiService.get(path);
        if (res.data is List) {
          return List<dynamic>.from(res.data);
        }
      } catch (_) {
        if (intento == 0) {
          await Future.delayed(const Duration(milliseconds: 600));
        }
      }
    }
    return [];
  }

  Future<void> _cargarTodo() async {
    if (mounted) setState(() => _loading = true);

    final mant = await _getListaConReintento('/mantenimientos');
    final promo = await _getListaConReintento('/promociones');
    final acomp = await _getListaConReintento('/acompanantes');
    final inv = await _getListaConReintento('/inventario');
    final bit = await _getListaConReintento('/bitacora');

    if (!mounted) return;
    setState(() {
      _mantenimientos = mant;
      _promociones = promo;
      _acompanantes = acomp;
      _inventario = inv;
      _bitacora = bit;
      _loading = false;
    });

    final hab = await _getListaConReintento('/habitaciones');
    final suc = await _getListaConReintento('/sucursales');
    final res = await _getListaConReintento('/reservas');

    if (!mounted) return;
    setState(() {
      _habitaciones = hab;
      _sucursales = suc;
      _reservas = res;
    });
  }

  Future<void> _registrarBitacora(String accion, String detalle) async {
    await _bitacoraService.registrar(
      usuarioId: UsuarioService.usuarioActual?.id,
      accion: accion,
      detalle: detalle,
    );
  }

  String _labelHabitacion(dynamic id) {
    final habId = int.tryParse('$id');
    for (final raw in _habitaciones) {
      final h = Map<String, dynamic>.from(raw as Map);
      if (int.tryParse('${h['id']}') == habId) {
        return 'Hab. ${h['numero'] ?? habId} (${h['tipo'] ?? 'base'})';
      }
    }
    return 'Habitación #$habId';
  }

  String _labelSucursal(dynamic id) {
    if (id == null) return 'Todas las sucursales';
    final sucId = int.tryParse('$id');
    for (final raw in _sucursales) {
      final s = Map<String, dynamic>.from(raw as Map);
      if (int.tryParse('${s['id']}') == sucId) {
        return '${s['nombre'] ?? 'Sucursal #$sucId'}';
      }
    }
    return 'Sucursal #$sucId';
  }

  String _labelReserva(dynamic id) {
    final resId = int.tryParse('$id');
    for (final raw in _reservas) {
      final r = Map<String, dynamic>.from(raw as Map);
      if (int.tryParse('${r['id']}') == resId) {
        final cliente = r['cliente_nombre'] ?? r['cliente'] ?? '';
        return cliente.toString().isNotEmpty
            ? 'Reserva #$resId · $cliente'
            : 'Reserva #$resId';
      }
    }
    return 'Reserva #$resId';
  }

  InputDecoration _campoEstilo({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      filled: true,
      fillColor: AppColors.primary.withValues(alpha: 0.04),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
    );
  }

  Widget _badge(String texto, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _tarjetaBase({
    required IconData icon,
    required Color color,
    required String titulo,
    required String subtitulo,
    Widget? badge,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          titulo,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (badge != null) ...[const SizedBox(width: 8), badge],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitulo, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            if (onEdit != null || onDelete != null) ...[
              const SizedBox(width: 4),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.edit_rounded, size: 20),
                      onPressed: onEdit,
                    ),
                  if (onDelete != null)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      onPressed: onDelete,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _mostrarFormularioDialogo({
    required String titulo,
    required IconData iconoEncabezado,
    required Color colorEncabezado,
    required Widget Function(StateSetter setDlg) contenidoBuilder,
    required Future<bool> Function() onGuardar,
    required String textoBotonGuardar,
  }) async {
    bool guardando = false;
    await showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDlg) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colorEncabezado.withValues(alpha: 0.12),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colorEncabezado.withValues(
                            alpha: 0.2,
                          ),
                          child: Icon(iconoEncabezado, color: colorEncabezado),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(titulo, style: AppTextStyles.h3)),
                        IconButton(
                          onPressed: () => Navigator.pop(dialogCtx),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                    child: contenidoBuilder(setDlg),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: guardando
                              ? null
                              : () => Navigator.pop(dialogCtx),
                          child: const Text('Cancelar'),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: guardando
                              ? null
                              : () async {
                                  setDlg(() => guardando = true);
                                  final cerrar = await onGuardar();
                                  if (context.mounted) {
                                    setDlg(() => guardando = false);
                                  }
                                  if (cerrar && dialogCtx.mounted) {
                                    Navigator.pop(dialogCtx);
                                  }
                                },
                          icon: guardando
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 18),
                          label: Text(
                            guardando ? 'Guardando...' : textoBotonGuardar,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _dialogoMantenimiento({Map<String, dynamic>? item}) async {
    int? habId = item != null ? int.tryParse('${item['habitacion_id']}') : null;
    if (habId == null && _habitaciones.isNotEmpty) {
      final first = Map<String, dynamic>.from(_habitaciones.first as Map);
      habId = int.tryParse('${first['id']}');
    }
    final descCtrl = TextEditingController(
      text: item?['descripcion']?.toString() ?? '',
    );
    String estado = item?['estado']?.toString() ?? 'pendiente';

    await _mostrarFormularioDialogo(
      titulo: item == null ? 'Nuevo mantenimiento' : 'Editar mantenimiento',
      iconoEncabezado: Icons.build_rounded,
      colorEncabezado: AppColors.warning,
      textoBotonGuardar: 'Guardar reporte',
      contenidoBuilder: (setDlg) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: habId,
            decoration: _campoEstilo(
              label: 'Habitación',
              icon: Icons.bed_rounded,
            ),
            items: _habitaciones.map((raw) {
              final h = Map<String, dynamic>.from(raw as Map);
              final id = int.parse('${h['id']}');
              return DropdownMenuItem<int>(
                value: id,
                child: Text(_labelHabitacion(id)),
              );
            }).toList(),
            onChanged: (v) => setDlg(() => habId = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: descCtrl,
            maxLines: 2,
            decoration: _campoEstilo(
              label: 'Descripción del reporte',
              icon: Icons.description_rounded,
              hint: 'Ej. Fuga en lavabo o revisión de clima',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: estado,
            decoration: _campoEstilo(
              label: 'Estado actual',
              icon: Icons.flag_rounded,
            ),
            items: const [
              DropdownMenuItem(value: 'pendiente', child: Text('Pendiente')),
              DropdownMenuItem(value: 'en_proceso', child: Text('En proceso')),
              DropdownMenuItem(value: 'resuelto', child: Text('Resuelto')),
            ],
            onChanged: (v) {
              if (v != null) setDlg(() => estado = v);
            },
          ),
        ],
      ),
      onGuardar: () async {
        final desc = descCtrl.text.trim();
        if (habId == null || desc.isEmpty) {
          _msg('Selecciona habitación y escribe una descripción');
          return false;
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
        if (ok) {
          await _registrarBitacora(
            item == null ? 'CREAR_MANTENIMIENTO' : 'ACTUALIZAR_MANTENIMIENTO',
            '${_labelHabitacion(habId)} ($estado): $desc',
          );
          _msg('Mantenimiento guardado');
          await _cargarTodo();
          return true;
        }
        _msg('No se pudo guardar el mantenimiento');
        return false;
      },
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
        final estado = '${m['estado'] ?? 'pendiente'}';
        final colorEstado = estado == 'resuelto'
            ? AppColors.success
            : estado == 'en_proceso'
            ? AppColors.primary
            : AppColors.warning;
        return _tarjetaBase(
          icon: Icons.build_rounded,
          color: colorEstado,
          titulo: _labelHabitacion(m['habitacion_id']),
          subtitulo: '${m['descripcion']}',
          badge: _badge(estado, colorEstado),
          onEdit: () => _dialogoMantenimiento(item: m),
          onDelete: () async {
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
        );
      },
    );
  }

  Future<void> _dialogoPromocion({Map<String, dynamic>? item}) async {
    int? sucId = item?['sucursal_id'] != null
        ? int.tryParse('${item!['sucursal_id']}')
        : null;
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

    await _mostrarFormularioDialogo(
      titulo: item == null ? 'Nueva promoción' : 'Editar promoción',
      iconoEncabezado: Icons.local_offer_rounded,
      colorEncabezado: AppColors.success,
      textoBotonGuardar: 'Guardar promoción',
      contenidoBuilder: (setDlg) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nomCtrl,
            decoration: _campoEstilo(
              label: 'Nombre de la promoción',
              icon: Icons.local_offer_rounded,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: codCtrl,
                  decoration: _campoEstilo(
                    label: 'Código',
                    icon: Icons.confirmation_number_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 118,
                child: TextField(
                  controller: descCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _campoEstilo(
                    label: 'Desc. (%)',
                    icon: Icons.percent_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int?>(
            initialValue: sucId,
            decoration: _campoEstilo(
              label: 'Sucursal',
              icon: Icons.storefront_rounded,
            ),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Todas las sucursales'),
              ),
              ..._sucursales.map((raw) {
                final s = Map<String, dynamic>.from(raw as Map);
                final id = int.parse('${s['id']}');
                return DropdownMenuItem<int?>(
                  value: id,
                  child: Text(_labelSucursal(id)),
                );
              }),
            ],
            onChanged: (v) => setDlg(() => sucId = v),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: iniCtrl,
                  decoration: _campoEstilo(
                    label: 'Inicio',
                    icon: Icons.calendar_today_rounded,
                    hint: 'YYYY-MM-DD',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: finCtrl,
                  decoration: _campoEstilo(
                    label: 'Fin',
                    icon: Icons.event_rounded,
                    hint: 'YYYY-MM-DD',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: SwitchListTile(
              title: const Text('Promoción activa'),
              value: activa,
              onChanged: (v) => setDlg(() => activa = v),
            ),
          ),
        ],
      ),
      onGuardar: () async {
        final nombre = nomCtrl.text.trim();
        final desc = double.tryParse(descCtrl.text.trim()) ?? 0;
        if (nombre.isEmpty) {
          _msg('El nombre de la promoción es obligatorio');
          return false;
        }
        final payload = {
          'sucursal_id': sucId,
          'nombre': nombre,
          'codigo': codCtrl.text.trim().isEmpty ? null : codCtrl.text.trim(),
          'descuento_porcentaje': desc,
          'fecha_inicio': iniCtrl.text.trim(),
          'fecha_fin': finCtrl.text.trim(),
          'activa': activa,
        };
        final ok = item == null
            ? await _promoService.crear(payload)
            : await _promoService.actualizar(item['id'] as int, payload);
        if (ok) {
          await _registrarBitacora(
            item == null ? 'CREAR_PROMOCION' : 'ACTUALIZAR_PROMOCION',
            'Promoción "$nombre" ($desc%)',
          );
          _msg('Promoción guardada');
          await _cargarTodo();
          return true;
        }
        _msg('No se pudo guardar la promoción');
        return false;
      },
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
        return _tarjetaBase(
          icon: Icons.local_offer_rounded,
          color: estaActiva ? AppColors.success : Colors.grey,
          titulo: '${p['nombre']} · ${p['descuento_porcentaje']}%',
          subtitulo:
              '${_labelSucursal(p['sucursal_id'])} · ${p['fecha_inicio']} al ${p['fecha_fin']}${p['codigo'] != null ? ' · Código: ${p['codigo']}' : ''}',
          badge: _badge(
            estaActiva ? 'Activa' : 'Inactiva',
            estaActiva ? AppColors.success : Colors.grey,
          ),
          onEdit: () => _dialogoPromocion(item: p),
          onDelete: () async {
            final ok = await _promoService.eliminar(p['id'] as int);
            if (ok) {
              _msg('Promoción eliminada');
              await _cargarTodo();
            }
          },
        );
      },
    );
  }

  Future<void> _dialogoAcompanante({Map<String, dynamic>? item}) async {
    int? reservaId = item != null
        ? int.tryParse('${item['reserva_id']}')
        : null;
    if (reservaId == null && _reservas.isNotEmpty) {
      final first = Map<String, dynamic>.from(_reservas.first as Map);
      reservaId = int.tryParse('${first['id']}');
    }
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

    await _mostrarFormularioDialogo(
      titulo: item == null ? 'Nuevo acompañante' : 'Editar acompañante',
      iconoEncabezado: Icons.group_add_rounded,
      colorEncabezado: AppColors.primary,
      textoBotonGuardar: 'Guardar acompañante',
      contenidoBuilder: (setDlg) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: reservaId,
            decoration: _campoEstilo(
              label: 'Reserva',
              icon: Icons.bookmark_added_rounded,
            ),
            items: _reservas.map((raw) {
              final r = Map<String, dynamic>.from(raw as Map);
              final id = int.parse('${r['id']}');
              return DropdownMenuItem<int>(
                value: id,
                child: Text(_labelReserva(id)),
              );
            }).toList(),
            onChanged: (v) => setDlg(() => reservaId = v),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: nomCtrl,
            decoration: _campoEstilo(
              label: 'Nombre completo',
              icon: Icons.person_rounded,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: relCtrl,
                  decoration: _campoEstilo(
                    label: 'Parentesco',
                    icon: Icons.family_restroom_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 96,
                child: TextField(
                  controller: edadCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _campoEstilo(
                    label: 'Edad',
                    icon: Icons.cake_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: docCtrl,
            decoration: _campoEstilo(
              label: 'Documento de identidad',
              icon: Icons.badge_rounded,
            ),
          ),
        ],
      ),
      onGuardar: () async {
        final nombre = nomCtrl.text.trim();
        if (reservaId == null || nombre.isEmpty) {
          _msg('Selecciona una reserva y escribe el nombre completo');
          return false;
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
        if (ok) {
          await _registrarBitacora(
            item == null ? 'AGREGAR_ACOMPANANTE' : 'EDITAR_ACOMPANANTE',
            '$nombre en ${_labelReserva(reservaId)}',
          );
          _msg('Acompañante guardado');
          await _cargarTodo();
          return true;
        }
        _msg('No se pudo guardar el acompañante');
        return false;
      },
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
        return _tarjetaBase(
          icon: Icons.group_add_rounded,
          color: AppColors.primary,
          titulo: '${a['nombre_completo']}',
          subtitulo:
              '${_labelReserva(a['reserva_id'])}${a['parentesco_o_relacion'] != null ? ' · ${a['parentesco_o_relacion']}' : ''}${a['documento_identidad'] != null ? ' · ${a['documento_identidad']}' : ''}',
          badge: a['edad'] != null
              ? _badge('${a['edad']} años', AppColors.primary)
              : null,
          onEdit: () => _dialogoAcompanante(item: a),
          onDelete: () async {
            final ok = await _acompService.eliminar(a['id'] as int);
            if (ok) {
              _msg('Acompañante eliminado');
              await _cargarTodo();
            }
          },
        );
      },
    );
  }

  Future<void> _dialogoInventario({Map<String, dynamic>? item}) async {
    int? sucId = item != null ? int.tryParse('${item['sucursal_id']}') : null;
    if (sucId == null && _sucursales.isNotEmpty) {
      final first = Map<String, dynamic>.from(_sucursales.first as Map);
      sucId = int.tryParse('${first['id']}');
    }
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

    await _mostrarFormularioDialogo(
      titulo: item == null ? 'Nuevo insumo' : 'Editar insumo',
      iconoEncabezado: Icons.inventory_2_rounded,
      colorEncabezado: AppColors.secondary,
      textoBotonGuardar: 'Guardar insumo',
      contenidoBuilder: (setDlg) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: sucId,
            decoration: _campoEstilo(
              label: 'Sucursal',
              icon: Icons.storefront_rounded,
            ),
            items: _sucursales.map((raw) {
              final s = Map<String, dynamic>.from(raw as Map);
              final id = int.parse('${s['id']}');
              return DropdownMenuItem<int>(
                value: id,
                child: Text(_labelSucursal(id)),
              );
            }).toList(),
            onChanged: (v) => setDlg(() => sucId = v),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: nomCtrl,
            decoration: _campoEstilo(
              label: 'Nombre del insumo',
              icon: Icons.inventory_rounded,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: catCtrl,
            decoration: _campoEstilo(
              label: 'Categoría',
              icon: Icons.category_rounded,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: cantCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _campoEstilo(
                    label: 'Cantidad actual',
                    icon: Icons.numbers_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _campoEstilo(
                    label: 'Stock mínimo',
                    icon: Icons.warning_amber_rounded,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      onGuardar: () async {
        final nombre = nomCtrl.text.trim();
        if (sucId == null || nombre.isEmpty) {
          _msg('Selecciona sucursal y escribe el nombre del insumo');
          return false;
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
        if (ok) {
          await _registrarBitacora(
            item == null ? 'CREAR_INSUMO' : 'ACTUALIZAR_INSUMO',
            '$nombre en ${_labelSucursal(sucId)}',
          );
          _msg('Insumo guardado');
          await _cargarTodo();
          return true;
        }
        _msg('No se pudo guardar el insumo');
        return false;
      },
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
        final actual = int.tryParse('${item['cantidad_actual']}') ?? 0;
        final minimo = int.tryParse('${item['stock_minimo']}') ?? 5;
        final bajoStock = item['bajo_stock'] == true || actual <= minimo;
        return _tarjetaBase(
          icon: Icons.inventory_2_rounded,
          color: bajoStock ? AppColors.danger : AppColors.secondary,
          titulo: '${item['nombre']} · ${item['categoria']}',
          subtitulo:
              '${_labelSucursal(item['sucursal_id'])} · Actual: $actual · Mínimo: $minimo',
          badge: _badge(
            bajoStock ? 'Bajo stock' : 'Stock OK',
            bajoStock ? AppColors.danger : AppColors.success,
          ),
          onEdit: () => _dialogoInventario(item: item),
          onDelete: () async {
            final ok = await _invService.eliminar(item['id'] as int);
            if (ok) {
              _msg('Insumo eliminado');
              await _cargarTodo();
            }
          },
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
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final b = Map<String, dynamic>.from(_bitacora[i] as Map);
        return _tarjetaBase(
          icon: Icons.history_rounded,
          color: AppColors.primary,
          titulo: '${b['accion']}',
          subtitulo:
              '${b['detalle'] ?? ''} · Usuario ID: ${b['usuario_id'] ?? '-'} · ${b['fecha'] ?? ''}',
          badge: _badge('Audit', AppColors.primary),
        );
      },
    );
  }

  FloatingActionButton? _buildFab() {
    switch (_tabController.index) {
      case 0:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoMantenimiento(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Mantenimiento'),
        );
      case 1:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoPromocion(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Promoción'),
        );
      case 2:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoAcompanante(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Acompañante'),
        );
      case 3:
        return FloatingActionButton.extended(
          onPressed: () => _dialogoInventario(),
          icon: const Icon(Icons.add_rounded),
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
          indicatorWeight: 3,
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
