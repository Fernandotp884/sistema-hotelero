class Habitacion {
  final int? id;
  final int sucursalId;
  final String numero;
  final String tipo;
  final double tarifaBase;
  final String estado;
  final bool tieneJacuzzi;
  Habitacion({
    this.id,
    required this.sucursalId,
    required this.numero,
    required this.tipo,
    required this.tarifaBase,
    this.estado = 'disponible',
    this.tieneJacuzzi = false,
  });
  factory Habitacion.fromJson(Map<String, dynamic> j) => Habitacion(
    id: j['id'],
    sucursalId: j['sucursal_id'],
    numero: j['numero'] ?? '',
    tipo: j['tipo'] ?? 'simple',
    tarifaBase: double.parse(j['tarifa_base'].toString()),
    estado: j['estado'] ?? 'disponible',
    tieneJacuzzi: j['tiene_jacuzzi'] ?? false,
  );
  Map<String, dynamic> toJson() => {
    'sucursal_id': sucursalId,
    'numero': numero,
    'tipo': tipo,
    'tarifa_base': tarifaBase,
    'estado': estado,
    'tiene_jacuzzi': tieneJacuzzi,
  };
}
