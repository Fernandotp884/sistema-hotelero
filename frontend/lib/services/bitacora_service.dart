import 'api_service.dart';

class BitacoraService {
  Future<List<dynamic>> listar() async {
    try {
      final res = await ApiService.get('/bitacora');
      if (res.data is List) {
        return List<dynamic>.from(res.data);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> registrar({
    int? usuarioId,
    required String accion,
    String? detalle,
  }) async {
    try {
      await ApiService.post(
        '/bitacora',
        data: {'usuario_id': usuarioId, 'accion': accion, 'detalle': detalle},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await ApiService.delete('/bitacora/$id');
      return true;
    } catch (_) {
      return false;
    }
  }
}
