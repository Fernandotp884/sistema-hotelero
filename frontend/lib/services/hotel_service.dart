import '../models/hotel.dart';
import 'api_service.dart';

class HotelService {
  Future<List<Hotel>> listar() async {
    final res = await ApiService.get('/hoteles');
    return (res.data as List).map((j) => Hotel.fromJson(j)).toList();
  }

  Future<void> crear(Hotel h) => ApiService.post('/hoteles', data: h.toJson());
  Future<void> actualizar(Hotel h) =>
      ApiService.put('/hoteles/${h.id}', data: h.toJson());
  Future<void> eliminar(int id) => ApiService.delete('/hoteles/$id');
}
