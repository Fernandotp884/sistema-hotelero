import '../models/sucursal.dart';
import 'api_service.dart';

class SucursalService {
  Future<List<Sucursal>> listar() async {
    final res = await ApiService.get('/sucursales');
    return (res.data as List).map((j) => Sucursal.fromJson(j)).toList();
  }

  Future<void> crear(Sucursal s) =>
      ApiService.post('/sucursales', data: s.toJson());
  Future<void> actualizar(Sucursal s) =>
      ApiService.put('/sucursales/${s.id}', data: s.toJson());
  Future<void> eliminar(int id) => ApiService.delete('/sucursales/$id');
}
