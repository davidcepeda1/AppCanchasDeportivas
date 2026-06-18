import 'package:flutter/foundation.dart';
import '../models/reserva.dart';
import '../services/reserva_service.dart';
import '../services/api_service.dart';

class ReservaViewModel extends ChangeNotifier {
  final ReservaService _service = ReservaService();

  List<Reserva> _reservas = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Reserva> get reservas => _reservas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadReservasByCancha(int canchaId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _reservas = await _service.getReservas(canchaId: canchaId);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudo conectar con el servidor';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createReserva(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final nueva = await _service.createReserva(data);
      _reservas = [..._reservas, nueva];
      return true;
    } on ApiException catch (e) {
      if (e.message.toLowerCase().contains('horario') ||
          e.message.toLowerCase().contains('ocupado')) {
        _errorMessage = '⚠️ Este horario ya está ocupado. Intenta con otra hora';
      } else {
        _errorMessage = e.message;
      }
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo crear la reserva';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteReserva(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.deleteReserva(id);
      _reservas = _reservas.where((r) => r.id != id).toList();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo eliminar la reserva';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
