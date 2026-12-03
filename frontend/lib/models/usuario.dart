class Usuario {
  final int id;
  final String username;
  final String rol;

  Usuario({required this.id, required this.username, required this.rol});

  bool get isAdmin => rol == 'admin';

  factory Usuario.fromJson(Map<String, dynamic> j) => Usuario(
    id: j['id'],
    username: j['username'],
    rol: j['rol'] ?? 'recepcionista',
  );

  Map<String, dynamic> toJson() => {'id': id, 'username': username, 'rol': rol};
}
