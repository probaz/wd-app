import 'package:flutter/foundation.dart';
import '../models/pt_booking_model.dart';
import '../services/pt_booking_service.dart';

class PTBookingProvider with ChangeNotifier {
  final PTBookingService _ptBookingService = PTBookingService();

  List<Trainer> _trainers = [];
  List<PTBooking> _bookings = [];
  List<PTBooking> _upcomingBookings = [];
  List<PTBooking> _pastBookings = [];
  TrainerAvailability? _selectedTrainerAvailability;

  bool _isLoading = false;
  String? _error;

  List<Trainer> get trainers => _trainers;
  List<PTBooking> get bookings => _bookings;
  List<PTBooking> get upcomingBookings => _upcomingBookings;
  List<PTBooking> get pastBookings => _pastBookings;
  TrainerAvailability? get selectedTrainerAvailability => _selectedTrainerAvailability;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all trainers
  Future<void> loadTrainers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _trainers = await _ptBookingService.getAvailableTrainers();
    } catch (e) {
      _error = 'Failed to load trainers';
      debugPrint('Error loading trainers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load trainer availability
  Future<void> loadTrainerAvailability({
    required String trainerId,
    required DateTime date,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedTrainerAvailability = await _ptBookingService.getTrainerAvailability(
        trainerId: trainerId,
        date: date,
      );
    } catch (e) {
      _error = 'Failed to load availability';
      debugPrint('Error loading availability: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Book PT session
  Future<Map<String, dynamic>> bookSession({
    required String customerId,
    required String trainerId,
    required DateTime sessionDate,
    required String startTime,
    required int duration,
    required String sessionType,
    String? goals,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _ptBookingService.bookPTSession(
        customerId: customerId,
        trainerId: trainerId,
        sessionDate: sessionDate,
        startTime: startTime,
        duration: duration,
        sessionType: sessionType,
        goals: goals,
      );

      if (result['success'] && result['booking'] != null) {
        _bookings.insert(0, result['booking'] as PTBooking);
        _categorizeBookings();
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to book session';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Load customer bookings
  Future<void> loadCustomerBookings(String customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bookings = await _ptBookingService.getCustomerBookings(
        customerId: customerId,
      );
      _categorizeBookings();
    } catch (e) {
      _error = 'Failed to load bookings';
      debugPrint('Error loading bookings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check in to session
  Future<Map<String, dynamic>> checkIn(String bookingId) async {
    try {
      final result = await _ptBookingService.checkInSession(bookingId);

      if (result['success'] && result['booking'] != null) {
        final updatedBooking = result['booking'] as PTBooking;
        final index = _bookings.indexWhere((b) => b.bookingId == bookingId);

        if (index != -1) {
          _bookings[index] = updatedBooking;
          _categorizeBookings();
          notifyListeners();
        }
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check in',
      };
    }
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking({
    required String bookingId,
    String? reason,
  }) async {
    try {
      final result = await _ptBookingService.cancelBooking(
        bookingId: bookingId,
        reason: reason,
      );

      if (result['success']) {
        // Update local booking status
        final index = _bookings.indexWhere((b) => b.bookingId == bookingId);
        if (index != -1) {
          // Remove from list or update status
          _bookings.removeAt(index);
          _categorizeBookings();
          notifyListeners();
        }
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to cancel booking',
      };
    }
  }

  // Categorize bookings into upcoming and past
  void _categorizeBookings() {
    final now = DateTime.now();

    _upcomingBookings = _bookings.where((booking) {
      if (booking.status == 'cancelled' || booking.status == 'completed') {
        return false;
      }

      final sessionDateTime = DateTime(
        booking.sessionDate.year,
        booking.sessionDate.month,
        booking.sessionDate.day,
        int.parse(booking.startTime.split(':')[0]),
        int.parse(booking.startTime.split(':')[1]),
      );

      return sessionDateTime.isAfter(now);
    }).toList();

    _upcomingBookings.sort((a, b) => a.sessionDate.compareTo(b.sessionDate));

    _pastBookings = _bookings.where((booking) {
      if (booking.status != 'cancelled' && booking.status != 'completed') {
        final sessionDateTime = DateTime(
          booking.sessionDate.year,
          booking.sessionDate.month,
          booking.sessionDate.day,
          int.parse(booking.startTime.split(':')[0]),
          int.parse(booking.startTime.split(':')[1]),
        );

        if (sessionDateTime.isAfter(now)) {
          return false;
        }
      }
      return true;
    }).toList();

    _pastBookings.sort((a, b) => b.sessionDate.compareTo(a.sessionDate));
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedAvailability() {
    _selectedTrainerAvailability = null;
    notifyListeners();
  }
}
