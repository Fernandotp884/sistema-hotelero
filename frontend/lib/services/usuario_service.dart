import '../models/usuario.dart';
import 'api_service.dart';

class UsuarioService {
  Future<Usuario?> login(String username, String password) async {
    try {
      final res = await ApiService.post(
        '/login',
        data: {'username': username, 'password': password},
      );
      // Si el backend responde 200, devolvemos el usuario
      return Usuario.fromJson(res.data);
    } catch (e) {
      // Si hay error (ej. 401 o 500), imprimimos en consola para saber qué pasa
      print("ERROR EN LOGIN: $e");
      return null;
    }
  }
}
