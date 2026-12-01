class Servicio {
  final int? id;
  final String nombre;
  final double precioBase;
  final bool esPorNoche;
  final String categoria;
  final String icono;
  Servicio({
    this.id,
    required this.nombre,
    required this.precioBase,
    this.esPorNoche = false,
    this.categoria = '',
    this.icono = 'star',
  });
  factory Servicio.fromJson(Map<String, dynamic> j) => Servicio(
    id: j['id'],
    nombre: j['nombre'] ?? '',
    precioBase: double.parse(j['precio_base'].toString()),
    esPorNoche: j['es_por_noche'] ?? false,
    categoria: j['categoria'] ?? '',
    icono: j['icono'] ?? 'star',
  );
  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'precio_base': precioBase,
    'es_por_noche': esPorNoche,
    'categoria': categoria,
    'icono': icono,
  };
}
