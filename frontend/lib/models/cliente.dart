class Cliente {
  final int? id;
  final String nombre;
  final String email;
  final String telefono;
  final String documento;
  Cliente({
    this.id,
    required this.nombre,
    this.email = '',
    this.telefono = '',
    this.documento = '',
  });
  factory Cliente.fromJson(Map<String, dynamic> j) => Cliente(
    id: j['id'],
    nombre: j['nombre'] ?? '',
    email: j['email'] ?? '',
    telefono: j['telefono'] ?? '',
    documento: j['documento'] ?? '',
  );
  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'email': email,
    'telefono': telefono,
    'documento': documento,
  };
}
