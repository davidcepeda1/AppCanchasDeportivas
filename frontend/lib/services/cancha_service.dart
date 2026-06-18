import '../models/cancha.dart';
import 'api_service.dart';

class CanchaService {
  final ApiService _api = ApiService();

  Future<List<Cancha>> getCanchas() async {
    final data = await _api.get('/canchas/') as List<dynamic>;
    return data.map((e) => Cancha.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Cancha> getCanchaById(int id) async {
    final data = await _api.get('/canchas/$id');
    return Cancha.fromJson(data as Map<String, dynamic>);
  }

  Future<Cancha> createCancha(Map<String, dynamic> data) async {
    final result = await _api.post('/canchas/', data);
    return Cancha.fromJson(result as Map<String, dynamic>);
  }

  Future<Cancha> updateCancha(int id, Map<String, dynamic> data) async {
    final result = await _api.put('/canchas/$id', data);
    return Cancha.fromJson(result as Map<String, dynamic>);
  }

  Future<void> deleteCancha(int id) async {
    await _api.delete('/canchas/$id');
  }
}
