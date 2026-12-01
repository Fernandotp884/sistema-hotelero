import 'api_service.dart';

class DashboardService {
  Future<Map<String, dynamic>> obtener() async {
    final res = await ApiService.get('/dashboard');
    return res.data;
  }
}
