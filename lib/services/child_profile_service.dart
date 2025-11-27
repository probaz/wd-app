import '../models/child_profile_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class ChildProfileService {
  final ApiService _apiService = ApiService();

  // Get all children for a parent
  Future<List<ChildProfile>> getChildren(String parentId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/children/parent/$parentId',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['children'] ?? [];
        return data.map((json) => ChildProfile.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching children: $e');
      return [];
    }
  }

  // Get single child profile
  Future<ChildProfile?> getChildProfile(String childId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/children/$childId',
      );

      if (response.statusCode == 200 && response.data['child'] != null) {
        return ChildProfile.fromJson(response.data['child']);
      }
      return null;
    } catch (e) {
      print('Error fetching child profile: $e');
      return null;
    }
  }

  // Create child profile
  Future<Map<String, dynamic>> createChild(Map<String, dynamic> childData) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/children',
        data: childData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Child profile created successfully',
          'child': response.data['child'] != null
              ? ChildProfile.fromJson(response.data['child'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to create child profile',
      };
    } catch (e) {
      print('Error creating child profile: $e');
      return {
        'success': false,
        'message': 'An error occurred while creating profile',
      };
    }
  }

  // Update child profile
  Future<Map<String, dynamic>> updateChild({
    required String childId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/children/$childId',
        data: updates,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Profile updated successfully',
          'child': response.data['child'] != null
              ? ChildProfile.fromJson(response.data['child'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to update profile',
      };
    } catch (e) {
      print('Error updating child profile: $e');
      return {
        'success': false,
        'message': 'An error occurred while updating',
      };
    }
  }

  // Add authorized person
  Future<Map<String, dynamic>> addAuthorizedPerson({
    required String childId,
    required Map<String, dynamic> personData,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/children/$childId/authorized-persons',
        data: personData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Authorized person added',
          'person': response.data['person'] != null
              ? AuthorizedPerson.fromJson(response.data['person'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to add authorized person',
      };
    } catch (e) {
      print('Error adding authorized person: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Remove authorized person
  Future<Map<String, dynamic>> removeAuthorizedPerson({
    required String childId,
    required String personId,
  }) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.baseUrl}/children/$childId/authorized-persons/$personId',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Authorized person removed',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to remove person',
      };
    } catch (e) {
      print('Error removing authorized person: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Update authorized person
  Future<Map<String, dynamic>> updateAuthorizedPerson({
    required String childId,
    required String personId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/children/$childId/authorized-persons/$personId',
        data: updates,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Person updated',
          'person': response.data['person'] != null
              ? AuthorizedPerson.fromJson(response.data['person'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to update',
      };
    } catch (e) {
      print('Error updating authorized person: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Add emergency contact
  Future<Map<String, dynamic>> addEmergencyContact({
    required String childId,
    required Map<String, dynamic> contactData,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/children/$childId/emergency-contacts',
        data: contactData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Emergency contact added',
          'contact': response.data['contact'] != null
              ? EmergencyContact.fromJson(response.data['contact'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to add contact',
      };
    } catch (e) {
      print('Error adding emergency contact: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Remove emergency contact
  Future<Map<String, dynamic>> removeEmergencyContact({
    required String childId,
    required String contactId,
  }) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.baseUrl}/children/$childId/emergency-contacts/$contactId',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Emergency contact removed',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to remove contact',
      };
    } catch (e) {
      print('Error removing emergency contact: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Get pickup history
  Future<List<PickupRecord>> getPickupHistory({
    required String childId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/children/$childId/pickup-history',
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['pickups'] ?? [];
        return data.map((json) => PickupRecord.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching pickup history: $e');
      return [];
    }
  }

  // Upload child photo
  Future<Map<String, dynamic>> uploadPhoto({
    required String childId,
    required String photoPath,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        '${ApiConstants.baseUrl}/children/$childId/photo',
        filePath: photoPath,
        fieldName: 'photo',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Photo uploaded successfully',
          'photoUrl': response.data['photoUrl'],
        };
      }

      return {
        'success': false,
        'message': 'Failed to upload photo',
      };
    } catch (e) {
      print('Error uploading photo: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Delete child profile
  Future<Map<String, dynamic>> deleteChild(String childId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.baseUrl}/children/$childId',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Profile deleted',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to delete',
      };
    } catch (e) {
      print('Error deleting child profile: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }
}
