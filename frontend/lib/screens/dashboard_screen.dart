import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/acompanante_service.dart';
import '../services/bitacora_service.dart';
import '../services/dashboard_service.dart';
import '../services/inventario_service.dart';
import '../services/mantenimiento_service.dart';
import '../services/promocion_service.dart';
import '../services/usuario_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/gradient_card.dart';
import '../widgets/stat_card.dart';
import 'operacion_extra_screen.dart';
import 'usuarios_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavegar;
  const DashboardScreen({super.key, required this.onNavegar});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static Map<String, dynamic> _cacheStats = {};
  static List<dynamic> _cacheEstados = [];
  static List<dynamic> _cacheMantenimientos = [];
  static List<dynamic> _cachePromociones = [];
  static List<dynamic> _cacheAcompanantes = [];
  static List<dynamic> _cacheInventario = [];
  static List<dynamic> _cacheBitacora = [];
  static bool _yaCargoAlgunaVez = false;

  final _service = DashboardService();
  final _mantService = MantenimientoService();
  final _promoService = PromocionService();
  final _acompService = AcompananteService();
  final _invService = InventarioService();
  final _bitacoraService = BitacoraService();

  Map<String, dynamic> stats = Map<String, dynamic>.from(_cacheStats);
  List<dynamic> estados = List<dynamic>.from(_cacheEstados);
  List<dynamic> _mantenimientos = List<dynamic>.from(_cacheMantenimientos);
  List<dynamic> _promociones = List<dynamic>.from(_cachePromociones);
  List<dynamic> _acompanantes = List<dynamic>.from(_cacheAcompanantes);
  List<dynamic> _inventario = List<dynamic>.from(_cacheInventario);
  List<dynamic> _bitacora = List<dynamic>.from(_cacheBitacora);
  bool loading = !_yaCargoAlgunaVez;

  @override
  void initState() {
    super.initState();
    cargar(silencioso: _yaCargoAlgunaVez);
  }

  Future<List<dynamic>> _safeLista(Future<List<dynamic>> Function() fn) async {
    try {
      return await fn();
    } catch (_) {
      return [];
    }
  }

  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso && !_yaCargoAlgunaVez && mounted) {
      setState(() => loading = true);
    }
    try {
      Map<String, dynamic> dashData = {};
      try {
        dashData = await _service.obtener();
      } catch (_) {}

      final extras = await Future.wait([
        _safeLista(() => _mantService.listar()),
        _safeLista(() => _promoService.listar()),
        _safeLista(() => _acompService.listar()),
        _safeLista(() => _invService.listar()),
        _safeLista(() => _bitacoraService.listar()),
      ]);

      if (!mounted) return;
      final nuevosEstados =
          (dashData['estados_habitaciones'] as List<dynamic>?) ?? estados;

      _cacheStats = dashData.isNotEmpty ? dashData : _cacheStats;
      _cacheEstados = nuevosEstados;
      _cacheMantenimientos = extras[0];
      _cachePromociones = extras[1];
      _cacheAcompanantes = extras[2];
      _cacheInventario = extras[3];
      _cacheBitacora = extras[4];
      _yaCargoAlgunaVez = true;

      setState(() {
        if (dashData.isNotEmpty) stats = dashData;
        estados = nuevosEstados;
        _mantenimientos = extras[0];
        _promociones = extras[1];
        _acompanantes = extras[2];
        _inventario = extras[3];
        _bitacora = extras[4];
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _irAUsuarios({int tabIndex = 0}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UsuariosScreen(initialTabIndex: tabIndex),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _irAOperacionExtra({int tabIndex = 0}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OperacionExtraScreen(initialTabIndex: tabIndex),
      ),
    );
    if (mounted) cargar(silencioso: true);
  }

  int get _mantPendientes {
    return _mantenimientos.where((raw) {
      final m = Map<String, dynamic>.from(raw as Map);
      return '${m['estado']}' != 'resuelto';
    }).length;
  }

  int get _promosActivas {
    return _promociones.where((raw) {
      final p = Map<String, dynamic>.from(raw as Map);
      return p['activa'] == true || p['activa'] == 1;
    }).length;
  }

  int get _insumosBajoStock {
    return _inventario.where((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      if (item['bajo_stock'] == true) return true;
      final actual = int.tryParse('${item['cantidad_actual']}') ?? 0;
      final minimo = int.tryParse('${item['stock_minimo']}') ?? 5;
      return actual <= minimo;
    }).length;
  }

  Color _colorPorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'disponible':
        return AppColors.success;
      case 'ocupada':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  String _etiquetaEstado(String estado) {
    if (estado.isEmpty) return 'Otro';
    return estado[0].toUpperCase() + estado.substring(1).toLowerCase();
  }

  Widget _moduloTile({
    required IconData icon,
    required Color color,
    required String titulo,
    required String resumen,
    required String contador,
    required int tabIndex,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          titulo,
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        subtitle: Text(
          resumen,
          style: AppTextStyles.bodySmall.copyWith(
            color: const Color(0xFF475569),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                contador,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF475569)),
          ],
        ),
        onTap: () => _irAOperacionExtra(tabIndex: tabIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;
    final esAdmin = UsuarioService.esAdmin;
    final usuario = UsuarioService.usuarioActual;

    final totalHabitaciones = estados.fold<double>(
      0,
      (acc, e) => acc + (double.tryParse(e['cantidad'].toString()) ?? 0),
    );

    return Container(
      color: const Color(0xFFF5F7FA),
      child: RefreshIndicator(
        onRefresh: () => cargar(silencioso: false),
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            GradientCard(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runAlignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        usuario != null
                            ? 'Bienvenido 👋 · ${usuario.username} (${usuario.rol})'
                            : 'Bienvenido 👋',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Panel de Control',
                        style: AppTextStyles.h2.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => _irAOperacionExtra(tabIndex: 0),
                        icon: const Icon(Icons.build_rounded, size: 18),
                        label: const Text('Módulos extra'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => _irAUsuarios(tabIndex: 0),
                        icon: const Icon(
                          Icons.account_circle_rounded,
                          size: 18,
                        ),
                        label: const Text('Mi cuenta'),
                      ),
                      if (esAdmin)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                          onPressed: () => _irAUsuarios(tabIndex: 1),
                          icon: const Icon(Icons.manage_accounts_rounded),
                          label: const Text('Usuarios'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isDesktop ? 3 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: isDesktop ? 2.0 : 1.3,
                children: [
                  StatCard(
                    title: 'Hoteles',
                    value: '${stats['hoteles'] ?? '-'}',
                    icon: Icons.business_rounded,
                    color: AppColors.primary,
                    gradient: AppColors.primaryGradient,
                  ),
                  StatCard(
                    title: 'Habitaciones',
                    value: '${stats['habitaciones'] ?? '-'}',
                    icon: Icons.bed_rounded,
                    color: AppColors.secondary,
                    gradient: AppColors.secondaryGradient,
                  ),
                  StatCard(
                    title: 'Clientes',
                    value: '${stats['clientes'] ?? '-'}',
                    icon: Icons.people_rounded,
                    color: AppColors.accent,
                  ),
                  StatCard(
                    title: 'Ingresos',
                    value: '\$${(stats['ingresos'] ?? 0).toStringAsFixed(0)}',
                    icon: Icons.attach_money_rounded,
                    color: AppColors.success,
                    gradient: AppColors.accentGradient,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Módulos Conectados',
                    style: AppTextStyles.h3.copyWith(
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _irAOperacionExtra(tabIndex: 0),
                    child: const Text('Abrir todo'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _moduloTile(
                    icon: Icons.build_rounded,
                    color: AppColors.warning,
                    titulo: 'Mantenimiento',
                    resumen: '$_mantPendientes pendientes o en proceso',
                    contador: '${_mantenimientos.length}',
                    tabIndex: 0,
                  ),
                  _moduloTile(
                    icon: Icons.local_offer_rounded,
                    color: AppColors.success,
                    titulo: 'Promociones',
                    resumen: '$_promosActivas promociones activas',
                    contador: '${_promociones.length}',
                    tabIndex: 1,
                  ),
                  _moduloTile(
                    icon: Icons.group_add_rounded,
                    color: AppColors.primary,
                    titulo: 'Acompañantes',
                    resumen: 'Registrados en reservas activas',
                    contador: '${_acompanantes.length}',
                    tabIndex: 2,
                  ),
                  _moduloTile(
                    icon: Icons.inventory_2_rounded,
                    color: _insumosBajoStock > 0
                        ? AppColors.danger
                        : AppColors.secondary,
                    titulo: 'Inventario',
                    resumen: '$_insumosBajoStock con stock bajo o al límite',
                    contador: '${_inventario.length}',
                    tabIndex: 3,
                  ),
                  _moduloTile(
                    icon: Icons.history_rounded,
                    color: AppColors.primary,
                    titulo: 'Bitácora',
                    resumen: 'Historial de actividad y cambios',
                    contador: '${_bitacora.length}',
                    tabIndex: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Estado de Habitaciones',
                    style: AppTextStyles.h3.copyWith(
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  if (totalHabitaciones > 0)
                    Text(
                      'Total: ${totalHabitaciones.toInt()}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: const Color(0xFF475569),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 10),
                ],
              ),
              child: loading
                  ? const SizedBox(
                      height: 180,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : estados.isEmpty || totalHabitaciones <= 0
                  ? const SizedBox(
                      height: 140,
                      child: Center(
                        child: Text(
                          'Sin datos de estado de habitaciones disponibles',
                          style: TextStyle(color: Color(0xFF475569)),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        SizedBox(
                          height: 210,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 46,
                              sections: estados.map((e) {
                                final estadoStr = (e['estado'] ?? '')
                                    .toString();
                                final cantidad =
                                    double.tryParse(e['cantidad'].toString()) ??
                                    0;
                                final porcentaje = totalHabitaciones > 0
                                    ? ((cantidad / totalHabitaciones) * 100)
                                          .toStringAsFixed(0)
                                    : '0';
                                return PieChartSectionData(
                                  color: _colorPorEstado(estadoStr),
                                  value: cantidad,
                                  title: '${cantidad.toInt()} ($porcentaje%)',
                                  radius: 56,
                                  titleStyle: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: estados.map((e) {
                            final estadoStr = (e['estado'] ?? '').toString();
                            final cantidad =
                                int.tryParse(e['cantidad'].toString()) ?? 0;
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: _colorPorEstado(estadoStr),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${_etiquetaEstado(estadoStr)}: $cantidad',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: const Color(0xFF334155),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
