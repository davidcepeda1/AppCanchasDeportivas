import 'package:flutter/foundation.dart';
import '../models/cancha.dart';
import '../services/cancha_service.dart';
import '../services/api_service.dart';

class CanchaViewModel extends ChangeNotifier {
  final CanchaService _service = CanchaService();

  List<Cancha> _canchas = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Cancha> get canchas => _canchas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadCanchas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _canchas = await _service.getCanchas();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudo conectar con el servidor';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCancha(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final nueva = await _service.createCancha(data);
      _canchas = [..._canchas, nueva];
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo crear la cancha';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCancha(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final actualizada = await _service.updateCancha(id, data);
      _canchas = _canchas.map((c) => c.id == id ? actualizada : c).toList();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo actualizar la cancha';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCancha(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.deleteCancha(id);
      _canchas = _canchas.where((c) => c.id != id).toList();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo eliminar la cancha';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
