import 'package:flutter/foundation.dart';
import '../models/spa_model.dart';
import '../services/spa_service.dart';

class SpaProvider with ChangeNotifier {
  final SpaService _spaService = SpaService();

  List<Treatment> _treatments = [];
  List<Therapist> _therapists = [];
  List<SpaBooking> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Treatment> get treatments => _treatments;
  List<Therapist> get therapists => _therapists;
  List<SpaBooking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load treatments
  Future<void> loadTreatments({String? category}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _treatments = await _spaService.getTreatments(category: category);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load treatments';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load therapists
  Future<void> loadTherapists() async {
    try {
      _therapists = await _spaService.getTherapists();
      notifyListeners();
    } catch (e) {
      // Silently fail
    }
  }

  // Load my bookings
  Future<void> loadMyBookings() async {
    try {
      _bookings = await _spaService.getMyBookings();
      notifyListeners();
    } catch (e) {
      // Silently fail
    }
  }

  // Get treatment by ID
  Treatment? getTreatmentById(String id) {
    try {
      return _treatments.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get treatments by category
  List<Treatment> getTreatmentsByCategory(String category) {
    return _treatments.where((t) => t.category == category).toList();
  }

  // Get available therapists
  List<Therapist> get availableTherapists {
    return _therapists.where((t) => t.isAvailable).toList();
  }

  // Book appointment
  Future<Map<String, dynamic>> bookAppointment({
    required String treatmentId,
    required String therapistId,
    required DateTime dateTime,
    String? notes,
  }) async {
    final result = await _spaService.bookAppointment(
      treatmentId: treatmentId,
      therapistId: therapistId,
      dateTime: dateTime,
      notes: notes,
    );

    if (result['success']) {
      await loadMyBookings();
    }

    return result;
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    final result = await _spaService.cancelBooking(bookingId);
    if (result['success']) {
      await loadMyBookings();
    }
    return result;
  }

  // Reschedule booking
  Future<Map<String, dynamic>> rescheduleBooking({
    required String bookingId,
    required DateTime newDateTime,
  }) async {
    final result = await _spaService.rescheduleBooking(
      bookingId: bookingId,
      newDateTime: newDateTime,
    );
    if (result['success']) {
      await loadMyBookings();
    }
    return result;
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
