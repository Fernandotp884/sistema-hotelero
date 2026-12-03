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
    } catch (_) {
      return null;
    }
  }

  void logout() {
    usuarioActual = null;
  }

  Future<List<Usuario>> obtenerTodos() async {
    final solicitanteId = usuarioActual?.id;
    if (solicitanteId == null || !esAdmin) {
      return [];
    }
    try {
      final res = await ApiService.get(
        '/usuarios?solicitante_id=$solicitanteId',
      );
      final List data = res.data is List ? res.data : [];
      return data.map((item) => Usuario.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> crearUsuario({
    required String username,
    required String password,
    String rol = 'recepcionista',
  }) async {
    final solicitanteId = usuarioActual?.id;
    if (solicitanteId == null || !esAdmin) {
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
    } catch (_) {
      return false;
    }
  }

  Future<bool> eliminarUsuario(int usuarioId) async {
    final solicitanteId = usuarioActual?.id;
    if (solicitanteId == null || !esAdmin) {
      return false;
    }

    try {
      await ApiService.delete(
        '/usuarios/$usuarioId?solicitante_id=$solicitanteId',
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> editarPerfil({required String nuevoUsername}) async {
    final actual = usuarioActual;
    if (actual == null) return false;

    try {
      final res = await ApiService.put(
        '/usuarios/${actual.id}/perfil',
        data: {'username': nuevoUsername, 'solicitante_id': actual.id},
      );
      if (res.data is Map<String, dynamic>) {
        usuarioActual = Usuario.fromJson(res.data);
      } else {
        usuarioActual = Usuario(
          id: actual.id,
          username: nuevoUsername,
          rol: actual.rol,
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cambiarPassword({
    required String passwordActual,
    required String passwordNueva,
  }) async {
    final actual = usuarioActual;
    if (actual == null) return false;

    try {
      await ApiService.put(
        '/usuarios/${actual.id}/password',
        data: {
          'password_actual': passwordActual,
          'password_nueva': passwordNueva,
          'solicitante_id': actual.id,
        },
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
