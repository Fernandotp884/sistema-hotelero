class Reserva {
  final int? id;
  final int clienteId;
  final int habitacionId;
  final String? habitacionNumero;
  final String? habitacionTipo;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final String estado;
  final String notas;
  final double totalHabitacion;
  final double totalConsumos;
  final double total;
  final double totalPagado;
  final double saldo;
  final int noches;
  Reserva({
    this.id,
    required this.clienteId,
    required this.habitacionId,
    this.habitacionNumero,
    this.habitacionTipo,
    required this.fechaInicio,
    required this.fechaFin,
    this.estado = 'pendiente',
    this.notas = '',
    this.totalHabitacion = 0,
    this.totalConsumos = 0,
    this.total = 0,
    this.totalPagado = 0,
    this.saldo = 0,
    this.noches = 0,
  });
  factory Reserva.fromJson(Map<String, dynamic> j) => Reserva(
    id: j['id'],
    clienteId: j['cliente_id'],
    habitacionId: j['habitacion_id'],
    habitacionNumero: j['habitacion_numero'],
    habitacionTipo: j['habitacion_tipo'],
    fechaInicio: DateTime.parse(j['fecha_inicio']),
    fechaFin: DateTime.parse(j['fecha_fin']),
    estado: j['estado'] ?? 'pendiente',
    notas: j['notas'] ?? '',
    totalHabitacion: double.parse((j['total_habitacion'] ?? 0).toString()),
    totalConsumos: double.parse((j['total_consumos'] ?? 0).toString()),
    total: double.parse((j['total'] ?? 0).toString()),
    totalPagado: double.parse((j['total_pagado'] ?? 0).toString()),
    saldo: double.parse((j['saldo'] ?? 0).toString()),
    noches: j['noches'] ?? 0,
  );
  Map<String, dynamic> toJson() => {
    'cliente_id': clienteId,
    'habitacion_id': habitacionId,
    'fecha_inicio': fechaInicio.toIso8601String().split('T')[0],
    'fecha_fin': fechaFin.toIso8601String().split('T')[0],
    'estado': estado,
    'notas': notas,
  };
}
