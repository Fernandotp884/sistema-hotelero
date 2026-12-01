import '../models/cliente.dart';
import 'api_service.dart';

class ClienteService {
  Future<List<Cliente>> listar() async {
    final res = await ApiService.get('/clientes');
    return (res.data as List).map((j) => Cliente.fromJson(j)).toList();
  }

  Future<void> crear(Cliente c) =>
      ApiService.post('/clientes', data: c.toJson());
  Future<void> actualizar(Cliente c) =>
      ApiService.put('/clientes/${c.id}', data: c.toJson());
  Future<void> eliminar(int id) => ApiService.delete('/clientes/$id');
}
