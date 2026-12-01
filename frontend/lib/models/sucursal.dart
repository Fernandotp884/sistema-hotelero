class Sucursal {
  final int? id;
  final int hotelId;
  final String nombre;
  final String ciudad;
  final String telefono;
  Sucursal({
    this.id,
    required this.hotelId,
    required this.nombre,
    this.ciudad = '',
    this.telefono = '',
  });
  factory Sucursal.fromJson(Map<String, dynamic> j) => Sucursal(
    id: j['id'],
    hotelId: j['hotel_id'],
    nombre: j['nombre'] ?? '',
    ciudad: j['ciudad'] ?? '',
    telefono: j['telefono'] ?? '',
  );
  Map<String, dynamic> toJson() => {
    'hotel_id': hotelId,
    'nombre': nombre,
    'ciudad': ciudad,
    'telefono': telefono,
  };
}
