import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../constants/api_constants.dart';
import '../models/childcare_model.dart';
import 'api_service.dart';

class ChildcareService {
  final ApiService _apiService = ApiService();
  final DateFormat _timeFormatter = DateFormat('HH:mm');

  List<dynamic> _extractList(dynamic payload, String key) {
    if (payload == null) return [];
    if (payload is List) return payload;
    if (payload is Map<String, dynamic>) {
      if (payload[key] is List) return payload[key];
      final data = payload['data'];
      if (data is List) return data;
      if (data is Map<String, dynamic> && data[key] is List) {
        return data[key];
      }
    }
    return [];
  }

  Map<String, dynamic>? _extractObject(dynamic payload, {String? key}) {
    if (payload == null) return null;
    if (payload is Map<String, dynamic>) {
      if (key != null && payload[key] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(payload[key]);
      }
      if (payload['data'] is Map<String, dynamic>) {
        final data = Map<String, dynamic>.from(payload['data']);
        if (key != null && data[key] is Map<String, dynamic>) {
          return Map<String, dynamic>.from(data[key]);
        }
        return data;
      }
      return Map<String, dynamic>.from(payload);
    }
    return null;
  }

  // Get all children
  Future<List<Child>> getChildren({String? parentId}) async {
    try {
      final response = await _apiService.get(
        ApiConstants.children,
        queryParameters: parentId != null ? {'parentId': parentId} : null,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = _extractList(response.data, 'children');
        return data.map((json) => Child.fromJson(Map<String, dynamic>.from(json))).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching children: $e');
      return [];
    }
  }

  // Get child details
  Future<Child?> getChildDetails(String childId) async {
    try {
      final response = await _apiService.get('${ApiConstants.children}/$childId');

      if (response.statusCode == 200) {
        final data = _extractObject(response.data, key: 'child') ?? {};
        return Child.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error fetching child details: $e');
      return null;
    }
  }

  // Add new child
  Future<Map<String, dynamic>> addChild({
    required String parentId,
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
    String gender = 'other',
    List<String>? allergies,
    List<String>? medicalConditions,
    List<String>? dietaryRestrictions,
    String? emergencyContactName,
    String? emergencyContactRelationship,
    String? emergencyContactPhone,
    bool? photoConsent,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.children,
        data: {
          'parentId': parentId,
          'firstName': firstName,
          'lastName': lastName,
          'dateOfBirth': dateOfBirth.toIso8601String(),
          'gender': gender,
          'allergies': allergies,
          'medicalConditions': medicalConditions,
          'dietaryRestrictions': dietaryRestrictions,
          'emergencyContact': (emergencyContactName != null && emergencyContactName.isNotEmpty)
              ? {
                  'name': emergencyContactName,
                  'relationship': emergencyContactRelationship ?? 'Parent',
                  'phone': emergencyContactPhone,
                }
              : null,
          'photoConsent': photoConsent,
        },
      );

      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': response.data['message'] ?? 'Child added successfully',
        'child': _extractObject(response.data, key: 'child'),
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to add child',
      };
    }
  }

  // Update child
  Future<Map<String, dynamic>> updateChild({
    required String childId,
    String? firstName,
    String? lastName,
    required DateTime dateOfBirth,
    String? gender,
    List<String>? allergies,
    List<String>? medicalConditions,
    List<String>? dietaryRestrictions,
    String? emergencyContactName,
    String? emergencyContactRelationship,
    String? emergencyContactPhone,
    bool? photoConsent,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.children}/$childId',
        data: {
          if (firstName != null) 'firstName': firstName,
          if (lastName != null) 'lastName': lastName,
          'dateOfBirth': dateOfBirth.toIso8601String(),
          if (gender != null) 'gender': gender,
          'allergies': allergies,
          'medicalConditions': medicalConditions,
          'dietaryRestrictions': dietaryRestrictions,
          if (emergencyContactName != null && emergencyContactName.isNotEmpty)
            'emergencyContact': {
              'name': emergencyContactName,
              'relationship': emergencyContactRelationship ?? 'Parent',
              'phone': emergencyContactPhone,
            },
          if (photoConsent != null) 'photoConsent': photoConsent,
        },
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Child updated successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to update child',
      };
    }
  }

  // Delete child
  Future<Map<String, dynamic>> deleteChild(String childId) async {
    try {
      final response = await _apiService.delete('${ApiConstants.children}/$childId');

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Child deleted successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to delete child',
      };
    }
  }

  // Get availability
  Future<List<DateTime>> getAvailability(DateTime date) async {
    try {
      final response = await _apiService.get(
        ApiConstants.childcareAvailability,
        queryParameters: {
          'date': date.toIso8601String(),
        },
      );

      if (response.statusCode == 200) {
        final data = _extractObject(response.data);
        final List<dynamic> slots = data?['availableSlots'] ?? _extractList(response.data, 'availableSlots');
        return slots.map((slot) => DateTime.parse(slot)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching availability: $e');
      return [];
    }
  }

  // Book childcare
  Future<Map<String, dynamic>> bookChildcare({
    required String childId,
    required String parentId,
    required DateTime startTime,
    required DateTime endTime,
    String? notes,
    String? voucherCode,
  }) async {
    try {
      final dateOnly = DateTime(startTime.year, startTime.month, startTime.day);
      final response = await _apiService.post(
        ApiConstants.childcareBookings,
        data: {
          'childId': childId,
          'parentId': parentId,
          'date': dateOnly.toIso8601String(),
          'scheduledDropOff': _timeFormatter.format(startTime),
          'scheduledPickUp': _timeFormatter.format(endTime),
          'notes': notes,
          if (voucherCode != null && voucherCode.isNotEmpty) 'voucherCode': voucherCode,
        },
      );

      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': response.data['message'] ?? 'Childcare booked successfully',
        'booking': _extractObject(response.data, key: 'booking') ?? response.data,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to book childcare',
      };
    }
  }

  // Get my childcare bookings
  Future<List<ChildcareBooking>> getMyBookings() async {
    try {
      final response = await _apiService.get(ApiConstants.myChildcareBookings);

      if (response.statusCode == 200) {
        final List<dynamic> data = _extractList(response.data, 'bookings');
        return data
            .map((json) => ChildcareBooking.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error fetching childcare bookings: $e');
      return [];
    }
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.childcareBookings}/$bookingId',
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

  // Check in child
  Future<Map<String, dynamic>> checkIn(String bookingId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.childcareBookings}/$bookingId/check-in',
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Child checked in successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to check in',
      };
    }
  }

  // Check out child
  Future<Map<String, dynamic>> checkOut(String bookingId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.childcareBookings}/$bookingId/check-out',
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Child checked out successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to check out',
      };
    }
  }

  // Get child activities
  Future<List<Activity>> getChildActivities(String childId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.children}/$childId/activities',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = _extractList(response.data, 'activities');
        return data.map((json) => Activity.fromJson(Map<String, dynamic>.from(json))).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching activities: $e');
      return [];
    }
  }
}
