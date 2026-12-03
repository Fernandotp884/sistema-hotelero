import 'api_service.dart';

class MantenimientoService {
  Future<List<dynamic>> listar() async {
    try {
      final res = await ApiService.get('/mantenimientos');
      if (res.data is List) {
        return List<dynamic>.from(res.data);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> crear(Map<String, dynamic> data) async {
    try {
      await ApiService.post('/mantenimientos', data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> actualizar(int id, Map<String, dynamic> data) async {
    try {
      await ApiService.put('/mantenimientos/$id', data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await ApiService.delete('/mantenimientos/$id');
      return true;
    } catch (_) {
      return false;
    }
  }
}
