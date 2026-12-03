class Usuario {
  final int id;
  final String username;
  final String rol;
  Usuario({required this.id, required this.username, required this.rol});
  factory Usuario.fromJson(Map<String, dynamic> j) =>
      Usuario(id: j['id'], username: j['username'], rol: j['rol']);
}
