import 'package:flutter/material.dart';

import '../models/reserva.dart';
import '../services/reserva_service.dart';
import '../services/consumo_service.dart';
import '../services/servicio_service.dart';
import '../services/pago_service.dart';
import '../models/servicio.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/confirm_dialog.dart';

class ReservaDetalleScreen extends StatefulWidget {
  final int reservaId;
  const ReservaDetalleScreen({super.key, required this.reservaId});
  @override
  State<ReservaDetalleScreen> createState() => _ReservaDetalleScreenState();
}

class _ReservaDetalleScreenState extends State<ReservaDetalleScreen> {
  final _resService = ReservaService();
  final _conService = ConsumoService();
  final _serService = ServicioService();
  final _pagService = PagoService();
  Reserva? reserva;
  List<Servicio> servicios = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    try {
      reserva = (await _resService.listar()).firstWhere(
        (r) => r.id == widget.reservaId,
      );
      servicios = await _serService.listar();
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

  Future<void> agregarConsumo() async {
    int servicioId = servicios.first.id!;
    int cantidad = 1;
    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Agregar Consumo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: servicioId,
                decoration: const InputDecoration(labelText: 'Servicio'),
                items: servicios
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.nombre} (\$${s.precioBase})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setS(() => servicioId = v!),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: '1',
                decoration: const InputDecoration(labelText: 'Cantidad'),
                keyboardType: TextInputType.number,
                onChanged: (v) => cantidad = int.tryParse(v) ?? 1,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _conService.agregar(reserva!.id!, servicioId, cantidad);
                  if (mounted) Navigator.pop(context);
                  cargar();
                } catch (e) {
                  _snack('Error: $e');
                }
              },
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> agregarPago() async {
    final monto = TextEditingController(
      text: reserva!.saldo.toStringAsFixed(2),
    );
    String metodo = 'efectivo';
    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Registrar Pago'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: monto,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  prefixIcon: Icon(Icons.attach_money_rounded),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: metodo,
                decoration: const InputDecoration(labelText: 'Método'),
                items: ['efectivo', 'tarjeta', 'transferencia']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) => setS(() => metodo = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _pagService.agregar(
                    reserva!.id!,
                    double.parse(monto.text),
                    metodo,
                    '',
                  );
                  if (mounted) Navigator.pop(context);
                  cargar();
                } catch (e) {
                  _snack('Error: $e');
                }
              },
              child: const Text('Pagar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (reserva == null)
      return const Scaffold(body: Center(child: Text('No encontrada')));
    final r = reserva!;
    return Scaffold(
      appBar: AppBar(title: Text('Reserva #${r.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _row(
                    'Habitación',
                    'Hab. ${r.habitacionNumero} (${r.habitacionTipo})',
                  ),
                  _row(
                    'Fechas',
                    '${r.fechaInicio.toIso8601String().split('T')[0]} → ${r.fechaFin.toIso8601String().split('T')[0]}',
                  ),
                  _row('Noches', '${r.noches}'),
                  _row('Estado', r.estado),
                  const Divider(),
                  _row(
                    'Habitación',
                    '\$${r.totalHabitacion.toStringAsFixed(2)}',
                  ),
                  _row('Consumos', '\$${r.totalConsumos.toStringAsFixed(2)}'),
                  _row('TOTAL', '\$${r.total.toStringAsFixed(2)}', bold: true),
                  _row('Pagado', '\$${r.totalPagado.toStringAsFixed(2)}'),
                  _row(
                    'Saldo',
                    '\$${r.saldo.toStringAsFixed(2)}',
                    bold: true,
                    color: r.saldo > 0 ? AppColors.danger : AppColors.success,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: agregarConsumo,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Consumo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                  ),
                  onPressed: agregarPago,
                  icon: const Icon(Icons.payment_rounded),
                  label: const Text('Pago'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (r.estado == 'confirmada')
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.info),
              onPressed: () async {
                await _resService.checkIn(r.id!);
                cargar();
              },
              icon: const Icon(Icons.login_rounded),
              label: const Text('Check-in'),
            ),
          if (r.estado == 'pendiente' || r.estado == 'confirmada')
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: 'Cancelar',
                  message: '¿Cancelar reserva?',
                );
                if (ok) {
                  await _resService.cancelar(r.id!);
                  cargar();
                }
              },
              icon: const Icon(Icons.cancel_rounded),
              label: const Text('Cancelar reserva'),
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          Text(
            value,
            style: AppTextStyles.body.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
