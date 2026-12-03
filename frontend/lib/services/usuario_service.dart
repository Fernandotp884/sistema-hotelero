import '../models/usuario.dart';
import 'api_service.dart';

class UsuarioService {
  static Usuario? usuarioActual;

  static bool get esAdmin => usuarioActual?.isAdmin ?? false;

  Future<Usuario?> login(String username, String password) async {
    try {
      final res = await ApiService.post(
        '/login',
        data: {'username': username, 'password': password},
      );
      final user = Usuario.fromJson(res.data);
      usuarioActual = user;
      return user;
    } catch (e) {
      print("ERROR EN LOGIN: $e");
      return null;
    }
  }

  void logout() {
    usuarioActual = null;
  }

  Future<bool> crearUsuario({
    required String username,
    required String password,
    String rol = 'recepcionista',
  }) async {
    final solicitanteId = usuarioActual?.id;
    if (solicitanteId == null || !esAdmin) {
      print("ACCESO DENEGADO: solo el admin puede crear usuarios");
      return false;
    }

    try {
      await ApiService.post(
        '/usuarios',
        data: {
          'username': username,
          'password': password,
          'rol': rol,
          'solicitante_id': solicitanteId,
        },
      );
      return true;
    } catch (e) {
      print("ERROR AL CREAR USUARIO: $e");
      return false;
    }
  }
}
