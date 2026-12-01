import 'package:flutter/material.dart';

import '../models/reserva.dart';
import '../models/cliente.dart';
import '../models/habitacion.dart';
import '../services/reserva_service.dart';
import '../services/cliente_service.dart';
import '../services/habitacion_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_overlay.dart';
import 'reserva_detalle_screen.dart';

class AppReservasScreen extends StatefulWidget {
  const AppReservasScreen({super.key});
  @override
  State<AppReservasScreen> createState() => _AppReservasScreenState();
}

class _AppReservasScreenState extends State<AppReservasScreen> {
  final _service = ReservaService();
  final _cliService = ClienteService();
  final _habService = HabitacionService();
  List<Reserva> reservas = [];
  List<Cliente> clientes = [];
  List<Habitacion> habitaciones = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    setState(() => loading = true);
    try {
      reservas = await _service.listar();
      clientes = await _cliService.listar();
      habitaciones = await _habService.listar();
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

  Color _colorEstado(String e) {
    switch (e) {
      case 'confirmada':
        return AppColors.success;
      case 'pendiente':
        return AppColors.warning;
      case 'check_in':
        return AppColors.info;
      case 'cancelada':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  Future<void> nueva() async {
    if (clientes.isEmpty || habitaciones.isEmpty) {
      _snack('Necesitas al menos 1 cliente y 1 habitación');
      return;
    }
    int clienteId = clientes.first.id!;
    int habitacionId = habitaciones.first.id!;
    DateTime inicio = DateTime.now();
    DateTime fin = DateTime.now().add(const Duration(days: 2));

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
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Nueva Reserva',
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
                      value: clienteId,
                      decoration: const InputDecoration(
                        labelText: 'Cliente',
                        prefixIcon: Icon(Icons.person_rounded),
                      ),
                      items: clientes
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.nombre),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setS(() => clienteId = v!),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: habitacionId,
                      decoration: const InputDecoration(
                        labelText: 'Habitación',
                        prefixIcon: Icon(Icons.bed_rounded),
                      ),
                      items: habitaciones
                          .map(
                            (h) => DropdownMenuItem(
                              value: h.id,
                              child: Text('Hab. ${h.numero} (${h.tipo})'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setS(() => habitacionId = v!),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      tileColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      leading: const Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        'Entrada: ${inicio.toIso8601String().split('T')[0]}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: inicio,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (d != null) setS(() => inicio = d);
                      },
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      tileColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      leading: const Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        'Salida: ${fin.toIso8601String().split('T')[0]}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: fin,
                          firstDate: inicio.add(const Duration(days: 1)),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (d != null) setS(() => fin = d);
                      },
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await _service.crear(
                              Reserva(
                                clienteId: clienteId,
                                habitacionId: habitacionId,
                                fechaInicio: inicio,
                                fechaFin: fin,
                              ),
                            );
                            if (mounted) Navigator.pop(context);
                            cargar();
                          } catch (e) {
                            _snack('Error: $e');
                          }
                        },
                        child: const Text('Crear Reserva'),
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
          title: const Text('Reservas'),
          backgroundColor: Colors.transparent,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: nueva,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva'),
        ),
        body: reservas.isEmpty
            ? const EmptyState(
                message: 'No hay reservas',
                icon: Icons.calendar_month_rounded,
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: reservas.length,
                itemBuilder: (_, i) {
                  final r = reservas[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: _colorEstado(r.estado),
                        width: 1.5,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ReservaDetalleScreen(reservaId: r.id!),
                        ),
                      ).then((_) => cargar()),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: _colorEstado(r.estado)
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.calendar_month_rounded,
                                    color: _colorEstado(r.estado),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Reserva #${r.id}',
                                        style: AppTextStyles.cardTitle,
                                      ),
                                      Text(
                                        'Hab. ${r.habitacionNumero} · ${r.habitacionTipo}',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _colorEstado(r.estado)
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    r.estado,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: _colorEstado(r.estado),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${r.fechaInicio.toIso8601String().split('T')[0]} → ${r.fechaFin.toIso8601String().split('T')[0]}',
                                  style: AppTextStyles.bodySmall,
                                ),
                                Text(
                                  '${r.noches} noches · \$${r.total.toStringAsFixed(2)}',
                                  style: AppTextStyles.cardTitle.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
