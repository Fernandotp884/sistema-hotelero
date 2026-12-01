import '../models/servicio.dart';
import 'api_service.dart';

class ServicioService {
  Future<List<Servicio>> listar() async {
    final res = await ApiService.get('/servicios');
    return (res.data as List).map((j) => Servicio.fromJson(j)).toList();
  }

  Future<void> crear(Servicio s) =>
      ApiService.post('/servicios', data: s.toJson());
  Future<void> actualizar(Servicio s) =>
      ApiService.put('/servicios/${s.id}', data: s.toJson());
  Future<void> eliminar(int id) => ApiService.delete('/servicios/$id');
}
