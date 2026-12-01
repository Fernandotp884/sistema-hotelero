class Pago {
  final int? id;
  final int reservaId;
  final double monto;
  final String metodo;
  final String fecha;
  final String referencia;
  Pago({
    this.id,
    required this.reservaId,
    required this.monto,
    this.metodo = 'efectivo',
    this.fecha = '',
    this.referencia = '',
  });
  factory Pago.fromJson(Map<String, dynamic> j) => Pago(
    id: j['id'],
    reservaId: j['reserva_id'],
    monto: double.parse(j['monto'].toString()),
    metodo: j['metodo'] ?? 'efectivo',
    fecha: j['fecha'] ?? '',
    referencia: j['referencia'] ?? '',
  );
}
