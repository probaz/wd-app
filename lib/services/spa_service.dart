import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/spa_model.dart';
import 'api_service.dart';

class SpaService {
  final ApiService _apiService = ApiService();

  // Get all treatments
  Future<List<Treatment>> getTreatments({String? category}) async {
    try {
      final queryParams = category != null && category != 'All'
          ? {'category': category}
          : null;

      final response = await _apiService.get(
        ApiConstants.treatments,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final payload = response.data;
        final data = payload['data']?['treatments'] ??
            payload['treatments'] ??
            (payload is List ? payload : []);
        if (data is List) {
          return data.map((json) => Treatment.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching treatments: $e');
      return [];
    }
  }

  // Get treatment details
  Future<Treatment?> getTreatmentDetails(String treatmentId) async {
    try {
      final response = await _apiService.get('${ApiConstants.treatments}/$treatmentId');

      if (response.statusCode == 200) {
        return Treatment.fromJson(response.data['treatment'] ?? response.data);
      }
      return null;
    } catch (e) {
      print('Error fetching treatment details: $e');
      return null;
    }
  }

  // Get all therapists
  Future<List<Therapist>> getTherapists() async {
    try {
      final response = await _apiService.get(ApiConstants.therapists);

      if (response.statusCode == 200) {
        final payload = response.data;
        final data = payload['therapists'] ??
            payload['data'] ??
            (payload is List ? payload : []);
        if (data is List) {
          return data.map((json) => Therapist.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching therapists: $e');
      return [];
    }
  }

  // Get available time slots
  Future<List<DateTime>> getAvailability({
    required String treatmentId,
    required String therapistId,
    required DateTime date,
  }) async {
    try {
      final response = await _apiService.get(
        ApiConstants.spaAvailability,
        queryParameters: {
          'treatmentId': treatmentId,
          'therapistId': therapistId,
          'date': date.toIso8601String(),
        },
      );

      if (response.statusCode == 200) {
        final payload = response.data;
        final slots = payload['availableSlots'] ??
            payload['data']?['slots'] ??
            payload['data']?['availableSlots'] ??
            [];
        if (slots is List) {
          return slots.map((slot) => DateTime.parse(slot)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching availability: $e');
      return [];
    }
  }

  // Book spa appointment
  Future<Map<String, dynamic>> bookAppointment({
    required String treatmentId,
    required String therapistId,
    required DateTime dateTime,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.spaBookings,
        data: {
          'treatmentId': treatmentId,
          'therapistId': therapistId,
          'dateTime': dateTime.toIso8601String(),
          'notes': notes,
        },
      );

      final body = response.data;
      final success = response.statusCode == 200 || response.statusCode == 201;

      return {
        'success': success && (body['success'] ?? true),
        'message': body['message'] ?? 'Appointment booked successfully',
        'booking': body['booking'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to book appointment',
      };
    }
  }

  // Get my spa bookings
  Future<List<SpaBooking>> getMyBookings() async {
    try {
      final response = await _apiService.get(ApiConstants.mySpaBookings);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['bookings'] ?? response.data;
        return data.map((json) => SpaBooking.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching spa bookings: $e');
      return [];
    }
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.spaBookings}/$bookingId',
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Booking cancelled successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to cancel booking',
      };
    }
  }

  // Reschedule booking
  Future<Map<String, dynamic>> rescheduleBooking({
    required String bookingId,
    required DateTime newDateTime,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.spaBookings}/$bookingId/reschedule',
        data: {
          'dateTime': newDateTime.toIso8601String(),
        },
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Booking rescheduled successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to reschedule booking',
      };
    }
  }
}
