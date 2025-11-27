import 'package:flutter/foundation.dart';
import '../models/gym_model.dart';
import '../services/gym_service.dart';

class GymProvider with ChangeNotifier {
  final GymService _gymService = GymService();

  List<GymClass> _classes = [];
  CircuitQueueStatus? _queueStatus;
  bool _isLoading = false;
  String? _errorMessage;

  List<GymClass> get classes => _classes;
  CircuitQueueStatus? get queueStatus => _queueStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isInQueue => _queueStatus?.isActive ?? false;

  // Load all gym classes
  Future<void> loadClasses({DateTime? date}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _classes = await _gymService.getClasses(date: date);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load gym classes';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Book a class
  Future<Map<String, dynamic>> bookClass(String classId) async {
    final result = await _gymService.bookClass(classId);
    if (result['success']) {
      // Reload classes to update availability
      await loadClasses();
    }
    return result;
  }

  // Load queue status
  Future<void> loadQueueStatus() async {
    try {
      _queueStatus = await _gymService.getCircuitQueueStatus();
      notifyListeners();
    } catch (e) {
      _queueStatus = null;
      notifyListeners();
    }
  }

  // Join circuit queue
  Future<Map<String, dynamic>> joinQueue() async {
    final result = await _gymService.joinCircuitQueue();
    if (result['success']) {
      await loadQueueStatus();
    }
    return result;
  }

  // Leave circuit queue
  Future<Map<String, dynamic>> leaveQueue() async {
    final result = await _gymService.leaveCircuitQueue();
    if (result['success']) {
      _queueStatus = null;
      notifyListeners();
    }
    return result;
  }

  // Get classes filtered by difficulty
  List<GymClass> getClassesByDifficulty(String difficulty) {
    return _classes.where((c) => c.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
  }

  // Get available classes only
  List<GymClass> get availableClasses {
    return _classes.where((c) => !c.isFull).toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
