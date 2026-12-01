class Consumo {
  final int? id;
  final int reservaId;
  final int servicioId;
  final String servicioNombre;
  final String servicioIcono;
  final int cantidad;
  final double subtotal;
  Consumo({
    this.id,
    required this.reservaId,
    required this.servicioId,
    this.servicioNombre = '',
    this.servicioIcono = 'star',
    this.cantidad = 1,
    this.subtotal = 0,
  });
  factory Consumo.fromJson(Map<String, dynamic> j) => Consumo(
    id: j['id'],
    reservaId: j['reserva_id'],
    servicioId: j['servicio_id'],
    servicioNombre: j['servicio_nombre'] ?? '',
    servicioIcono: j['servicio_icono'] ?? 'star',
    cantidad: j['cantidad'] ?? 1,
    subtotal: double.parse((j['subtotal'] ?? 0).toString()),
  );
}
