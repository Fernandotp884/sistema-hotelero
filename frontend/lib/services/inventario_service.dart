import 'api_service.dart';

class InventarioService {
  Future<List<dynamic>> listar() async {
    try {
      final res = await ApiService.get('/inventario');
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
      await ApiService.post('/inventario', data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> actualizar(int id, Map<String, dynamic> data) async {
    try {
      await ApiService.put('/inventario/$id', data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await ApiService.delete('/inventario/$id');
      return true;
    } catch (_) {
      return false;
    }
  }
}
