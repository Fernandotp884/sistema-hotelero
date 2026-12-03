import 'api_service.dart';

class PromocionService {
  Future<List<dynamic>> listar() async {
    try {
      final res = await ApiService.get('/promociones');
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
      await ApiService.post('/promociones', data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> actualizar(int id, Map<String, dynamic> data) async {
    try {
      await ApiService.put('/promociones/$id', data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await ApiService.delete('/promociones/$id');
      return true;
    } catch (_) {
      return false;
    }
  }
}
