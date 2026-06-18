import '../models/reserva.dart';
import 'api_service.dart';

class ReservaService {
  final ApiService _api = ApiService();

  Future<List<Reserva>> getReservas({int? canchaId}) async {
    final path = canchaId != null ? '/reservas/?cancha_id=$canchaId' : '/reservas/';
    final data = await _api.get(path) as List<dynamic>;
    return data.map((e) => Reserva.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Reserva> getReservaById(int id) async {
    final data = await _api.get('/reservas/$id');
    return Reserva.fromJson(data as Map<String, dynamic>);
  }

  Future<Reserva> createReserva(Map<String, dynamic> data) async {
    final result = await _api.post('/reservas/', data);
    return Reserva.fromJson(result as Map<String, dynamic>);
  }

  Future<Reserva> updateReserva(int id, Map<String, dynamic> data) async {
    final result = await _api.put('/reservas/$id', data);
    return Reserva.fromJson(result as Map<String, dynamic>);
  }

  Future<void> deleteReserva(int id) async {
    await _api.delete('/reservas/$id');
  }
}
