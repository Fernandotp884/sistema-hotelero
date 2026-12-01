import '../models/habitacion.dart';
import 'api_service.dart';

class HabitacionService {
  Future<List<Habitacion>> listar() async {
    final res = await ApiService.get('/habitaciones');
    return (res.data as List).map((j) => Habitacion.fromJson(j)).toList();
  }

  Future<void> crear(Habitacion h) =>
      ApiService.post('/habitaciones', data: h.toJson());
  Future<void> actualizar(Habitacion h) =>
      ApiService.put('/habitaciones/${h.id}', data: h.toJson());
  Future<void> eliminar(int id) => ApiService.delete('/habitaciones/$id');
}
