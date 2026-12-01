import '../models/reserva.dart';
import 'api_service.dart';

class ReservaService {
  Future<List<Reserva>> listar() async {
    final res = await ApiService.get('/reservas');
    return (res.data as List).map((j) => Reserva.fromJson(j)).toList();
  }

  Future<void> crear(Reserva r) =>
      ApiService.post('/reservas', data: r.toJson());
  Future<void> actualizar(Reserva r) =>
      ApiService.put('/reservas/${r.id}', data: r.toJson());
  Future<void> cancelar(int id) => ApiService.post('/reservas/$id/cancelar');
  Future<void> checkIn(int id) => ApiService.post('/reservas/$id/check-in');
  Future<void> eliminar(int id) => ApiService.delete('/reservas/$id');
}
