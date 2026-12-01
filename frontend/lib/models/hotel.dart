class Hotel {
  final int? id;
  final String nombre;
  final String direccion;
  final int categoria;
  final String telefono;
  final String email;
  Hotel({
    this.id,
    required this.nombre,
    this.direccion = '',
    this.categoria = 3,
    this.telefono = '',
    this.email = '',
  });
  factory Hotel.fromJson(Map<String, dynamic> j) => Hotel(
    id: j['id'],
    nombre: j['nombre'] ?? '',
    direccion: j['direccion'] ?? '',
    categoria: j['categoria'] ?? 3,
    telefono: j['telefono'] ?? '',
    email: j['email'] ?? '',
  );
  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'direccion': direccion,
    'categoria': categoria,
    'telefono': telefono,
    'email': email,
  };
}
