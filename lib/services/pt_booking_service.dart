import '../models/pt_booking_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class PTBookingService {
  final ApiService _apiService = ApiService();

  // Get all available trainers
  Future<List<Trainer>> getAvailableTrainers() async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/pt/trainers',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['trainers'] ?? [];
        return data.map((json) => Trainer.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching trainers: $e');
      return [];
    }
  }

  // Get trainer availability for a specific date
  Future<TrainerAvailability?> getTrainerAvailability({
    required String trainerId,
    required DateTime date,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/pt/trainers/$trainerId/availability',
        queryParameters: {
          'date': date.toIso8601String().split('T')[0],
        },
      );

      if (response.statusCode == 200 && response.data['availability'] != null) {
        return TrainerAvailability.fromJson(response.data['availability']);
      }
      return null;
    } catch (e) {
      print('Error fetching trainer availability: $e');
      return null;
    }
  }

  // Book a PT session
  Future<Map<String, dynamic>> bookPTSession({
    required String customerId,
    required String trainerId,
    required DateTime sessionDate,
    required String startTime,
    required int duration,
    required String sessionType,
    String? goals,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/pt/book',
        data: {
          'customerId': customerId,
          'trainerId': trainerId,
          'sessionDate': sessionDate.toIso8601String().split('T')[0],
          'startTime': startTime,
          'duration': duration,
          'sessionType': sessionType,
          if (goals != null) 'goals': goals,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Session booked successfully',
          'booking': response.data['booking'] != null
              ? PTBooking.fromJson(response.data['booking'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to book session',
      };
    } catch (e) {
      print('Error booking PT session: $e');
      return {
        'success': false,
        'message': 'An error occurred while booking',
      };
    }
  }

  // Get customer's PT bookings
  Future<List<PTBooking>> getCustomerBookings({
    required String customerId,
    String? status,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/pt/bookings/customer/$customerId',
        queryParameters: status != null ? {'status': status} : null,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['bookings'] ?? [];
        return data.map((json) => PTBooking.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching PT bookings: $e');
      return [];
    }
  }

  // Check in to a PT session
  Future<Map<String, dynamic>> checkInSession(String bookingId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/pt/bookings/$bookingId/checkin',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Checked in successfully',
          'booking': response.data['booking'] != null
              ? PTBooking.fromJson(response.data['booking'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to check in',
      };
    } catch (e) {
      print('Error checking in: $e');
      return {
        'success': false,
        'message': 'An error occurred during check-in',
      };
    }
  }

  // Cancel a PT booking
  Future<Map<String, dynamic>> cancelBooking({
    required String bookingId,
    String? reason,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/pt/bookings/$bookingId/cancel',
        data: {
          if (reason != null) 'reason': reason,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Booking cancelled successfully',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to cancel booking',
      };
    } catch (e) {
      print('Error cancelling booking: $e');
      return {
        'success': false,
        'message': 'An error occurred while cancelling',
      };
    }
  }

  // Get booking details
  Future<PTBooking?> getBookingDetails(String bookingId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/pt/bookings/$bookingId',
      );

      if (response.statusCode == 200 && response.data['booking'] != null) {
        return PTBooking.fromJson(response.data['booking']);
      }
      return null;
    } catch (e) {
      print('Error fetching booking details: $e');
      return null;
    }
  }
}
