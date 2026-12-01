import 'api_service.dart';

class PagoService {
  Future<Map<String, dynamic>> agregar(
    int reservaId,
    double monto,
    String metodo,
    String referencia,
  ) async {
    final res = await ApiService.post(
      '/pagos',
      data: {
        'reserva_id': reservaId,
        'monto': monto,
        'metodo': metodo,
        'referencia': referencia,
      },
    );
    return res.data;
  }

  Future<void> eliminar(int id) => ApiService.delete('/pagos/$id');
}
