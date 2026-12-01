import 'api_service.dart';

class ConsumoService {
  Future<Map<String, dynamic>> agregar(
    int reservaId,
    int servicioId,
    int cantidad,
  ) async {
    final res = await ApiService.post(
      '/consumos',
      data: {
        'reserva_id': reservaId,
        'servicio_id': servicioId,
        'cantidad': cantidad,
      },
    );
    return res.data;
  }

  Future<void> eliminar(int id) => ApiService.delete('/consumos/$id');
}
