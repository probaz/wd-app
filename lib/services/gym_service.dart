import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../config/env_config.dart';
import '../models/gym_model.dart';
import 'api_service.dart';

class GymService {
  final ApiService _apiService = ApiService();

  // Get all gym classes
  Future<List<GymClass>> getClasses({DateTime? date}) async {
    try {
      final queryParams = date != null
          ? {'date': date.toIso8601String()}
          : null;

      final response = await _apiService.get(
        ApiConstants.gymClasses,
        queryParameters: queryParams,
        useCache: EnvConfig.enableCaching,
        cacheDuration: Duration(minutes: EnvConfig.classesCacheDuration),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['classes'] ?? response.data;
        final classes = data.map((json) => GymClass.fromJson(json)).toList();
        classes.sort((a, b) => a.startTime.compareTo(b.startTime));
        return classes;
      }
      return [];
    } catch (e) {
      print('Error fetching gym classes: $e');
      return [];
    }
  }

  // Get class details
  Future<GymClass?> getClassDetails(String classId) async {
    try {
      final response = await _apiService.get('${ApiConstants.gymClasses}/$classId');

      if (response.statusCode == 200) {
        return GymClass.fromJson(response.data['class'] ?? response.data);
      }
      return null;
    } catch (e) {
      print('Error fetching class details: $e');
      return null;
    }
  }

  // Book a class
  Future<Map<String, dynamic>> bookClass(
    String classId, {
    String? membershipId,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.bookClass,
        data: {
          'classId': classId,
          if (membershipId != null) 'membershipId': membershipId,
        },
      );

      final body = response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : {};
      final success = (response.statusCode == 200 || response.statusCode == 201) &&
          (body['success'] ?? true);

      return {
        'success': success,
        'message': body['message'] ?? 'Class booked successfully',
        'booking': body['booking'],
        'class': body['class'],
      };
    } on DioException catch (e) {
      final errorBody = e.response?.data;
      return {
        'success': false,
        'message': errorBody?['error'] ??
            errorBody?['message'] ??
            'Failed to book class',
      };
    }
  }

  // Get my gym bookings
  Future<List<dynamic>> getMyBookings() async {
    try {
      final response = await _apiService.get(ApiConstants.myGymBookings);

      if (response.statusCode == 200) {
        return response.data['bookings'] ?? response.data ?? [];
      }
      return [];
    } catch (e) {
      print('Error fetching gym bookings: $e');
      return [];
    }
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.gymClasses}/bookings/$bookingId',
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

  // Join circuit queue
  Future<Map<String, dynamic>> joinCircuitQueue() async {
    try {
      final response = await _apiService.post(ApiConstants.circuitQueueJoin);

      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': response.data['message'] ?? 'Joined circuit queue',
        'position': response.data['position'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to join queue',
      };
    }
  }

  // Get circuit queue status
  Future<CircuitQueueStatus?> getCircuitQueueStatus() async {
    try {
      final response = await _apiService.get(ApiConstants.circuitQueueStatus);

      if (response.statusCode == 200) {
        return CircuitQueueStatus.fromJson(response.data);
      }
      return null;
    } catch (e) {
      print('Error fetching queue status: $e');
      return null;
    }
  }

  // Leave circuit queue
  Future<Map<String, dynamic>> leaveCircuitQueue() async {
    try {
      final response = await _apiService.post(ApiConstants.circuitQueueLeave);

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Left circuit queue',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to leave queue',
      };
    }
  }

  // Check in to class
  Future<Map<String, dynamic>> checkInToClass(String bookingId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.gymClasses}/bookings/$bookingId/check-in',
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Checked in successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to check in',
      };
    }
  }
}
