import '../models/progress_photo_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class ProgressPhotoService {
  final ApiService _apiService = ApiService();

  // SPA PROGRESS PHOTOS

  // Create spa progress photo
  Future<Map<String, dynamic>> createSpaProgressPhoto({
    required String customerId,
    required String sessionId,
    required String treatmentType,
    required String stage,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/spa/progress-photos',
        data: {
          'customerId': customerId,
          'sessionId': sessionId,
          'treatmentType': treatmentType,
          'stage': stage,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'progressPhoto': response.data['progressPhoto'] != null
              ? SpaProgressPhoto.fromJson(response.data['progressPhoto'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to create progress photo',
      };
    } catch (e) {
      print('Error creating spa progress photo: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Upload angle photos
  Future<Map<String, dynamic>> uploadAnglePhotos({
    required String progressPhotoId,
    required Map<String, String> photoPaths, // angle -> filePath
  }) async {
    try {
      // Upload each photo
      for (final entry in photoPaths.entries) {
        final angle = entry.key;
        final filePath = entry.value;

        await _apiService.uploadFile(
          '${ApiConstants.baseUrl}/spa/progress-photos/$progressPhotoId/upload-angles',
          filePath: filePath,
          fieldName: 'photo',
          data: {'angle': angle},
        );
      }

      return {
        'success': true,
        'message': 'Photos uploaded successfully',
      };
    } catch (e) {
      print('Error uploading angle photos: $e');
      return {
        'success': false,
        'message': 'Failed to upload photos',
      };
    }
  }

  // Get customer progress timeline
  Future<List<SpaProgressPhoto>> getCustomerTimeline(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/spa/progress-photos/customer/$customerId/timeline',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['timeline'] ?? [];
        return data.map((json) => SpaProgressPhoto.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching timeline: $e');
      return [];
    }
  }

  // Get treatment comparison (before/after)
  Future<ProgressComparison?> getTreatmentComparison({
    required String customerId,
    required String treatmentType,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/spa/progress-photos/customer/$customerId/treatment/$treatmentType/comparison',
      );

      if (response.statusCode == 200 && response.data['comparison'] != null) {
        return ProgressComparison.fromJson(response.data['comparison']);
      }
      return null;
    } catch (e) {
      print('Error fetching comparison: $e');
      return null;
    }
  }

  // Get treatment summary
  Future<Map<String, dynamic>> getTreatmentSummary({
    required String customerId,
    required String treatmentType,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/spa/progress-photos/customer/$customerId/treatment/$treatmentType/summary',
      );

      if (response.statusCode == 200) {
        return response.data['summary'] ?? {};
      }
      return {};
    } catch (e) {
      print('Error fetching summary: $e');
      return {};
    }
  }

  // Update skin analysis
  Future<Map<String, dynamic>> updateSkinAnalysis({
    required String progressPhotoId,
    required Map<String, dynamic> analysisData,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/spa/progress-photos/$progressPhotoId/skin-analysis',
        data: analysisData,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Skin analysis updated',
        };
      }

      return {
        'success': false,
        'message': 'Failed to update analysis',
      };
    } catch (e) {
      print('Error updating skin analysis: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Delete progress photo
  Future<Map<String, dynamic>> deleteSpaProgressPhoto(String progressPhotoId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.baseUrl}/spa/progress-photos/$progressPhotoId',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Progress photo deleted',
        };
      }

      return {
        'success': false,
        'message': 'Failed to delete photo',
      };
    } catch (e) {
      print('Error deleting progress photo: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // GYM PROGRESS PHOTOS

  // Get gym progress photos (implementation depends on gym endpoints)
  Future<List<GymProgressPhoto>> getGymProgressPhotos(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/gym/progress-photos/customer/$customerId',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['photos'] ?? [];
        return data.map((json) => GymProgressPhoto.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching gym progress photos: $e');
      return [];
    }
  }

  // Create gym progress photo
  Future<Map<String, dynamic>> createGymProgressPhoto({
    required String customerId,
    required String photoPath,
    required String photoType,
    Map<String, double>? measurements,
    String? notes,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        '${ApiConstants.baseUrl}/gym/progress-photos',
        filePath: photoPath,
        fieldName: 'photo',
        data: {
          'customerId': customerId,
          'photoType': photoType,
          if (measurements != null) ...measurements,
          if (notes != null) 'notes': notes,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'photo': response.data['photo'] != null
              ? GymProgressPhoto.fromJson(response.data['photo'])
              : null,
        };
      }

      return {
        'success': false,
        'message': 'Failed to upload photo',
      };
    } catch (e) {
      print('Error creating gym progress photo: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Delete gym progress photo
  Future<Map<String, dynamic>> deleteGymProgressPhoto(String photoId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.baseUrl}/gym/progress-photos/$photoId',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Photo deleted',
        };
      }

      return {
        'success': false,
        'message': 'Failed to delete photo',
      };
    } catch (e) {
      print('Error deleting gym photo: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // NEW UPLOAD ENDPOINTS (using /progress/* routes)

  // Upload gym progress with measurements
  Future<Map<String, dynamic>> uploadGymProgress({
    required String customerId,
    required dynamic photoFile,
    required String photoType,
    Map<String, double>? measurements,
    String? notes,
    bool consentGiven = false,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        '${ApiConstants.baseUrl}/progress/gym/upload',
        filePath: photoFile.path,
        fieldName: 'photo',
        data: {
          'customerId': customerId,
          'photoType': photoType,
          'consentGiven': consentGiven.toString(),
          if (measurements != null) 'measurements': measurements,
          if (notes != null) 'notes': notes,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Progress photo uploaded successfully',
          'photo': response.data['progressPhoto'],
        };
      }

      return {
        'success': false,
        'message': response.data['error'] ?? 'Failed to upload photo',
      };
    } catch (e) {
      print('Error uploading gym progress: $e');
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  // Upload spa progress photo
  Future<Map<String, dynamic>> uploadSpaProgress({
    required String customerId,
    required dynamic photoFile,
    required String photoType,
    required String treatmentType,
    String? targetArea,
    int satisfactionRating = 5,
    String? notes,
    bool consentGiven = false,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        '${ApiConstants.baseUrl}/progress/spa/upload',
        filePath: photoFile.path,
        fieldName: 'photo',
        data: {
          'customerId': customerId,
          'photoType': photoType,
          'treatmentType': treatmentType,
          'satisfactionRating': satisfactionRating.toString(),
          'consentGiven': consentGiven.toString(),
          if (targetArea != null) 'targetArea': targetArea,
          if (notes != null) 'notes': notes,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Progress photo uploaded successfully',
          'photo': response.data['progressPhoto'],
        };
      }

      return {
        'success': false,
        'message': response.data['error'] ?? 'Failed to upload photo',
      };
    } catch (e) {
      print('Error uploading spa progress: $e');
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  // ENHANCED ANALYTICS

  // Get comprehensive gym analytics
  Future<Map<String, dynamic>?> getGymAnalytics(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/progress/gym/customer/$customerId/analytics',
      );

      if (response.statusCode == 200) {
        return response.data['analytics'];
      }
      return null;
    } catch (e) {
      print('Error fetching gym analytics: $e');
      return null;
    }
  }

  // Get spa treatment analytics
  Future<Map<String, dynamic>?> getSpaAnalytics({
    required String customerId,
    String? treatmentType,
  }) async {
    try {
      final url = '${ApiConstants.baseUrl}/progress/spa/customer/$customerId/analytics';
      final queryParams = treatmentType != null ? '?treatmentType=$treatmentType' : '';

      final response = await _apiService.get('$url$queryParams');

      if (response.statusCode == 200) {
        return response.data['analytics'];
      }
      return null;
    } catch (e) {
      print('Error fetching spa analytics: $e');
      return null;
    }
  }

  // Get progress gallery
  Future<Map<String, dynamic>?> getProgressGallery({
    required String customerId,
    String type = 'all',
    String sortBy = 'date',
    String order = 'desc',
    int limit = 50,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/progress/gallery/$customerId?type=$type&sortBy=$sortBy&order=$order&limit=$limit',
      );

      if (response.statusCode == 200) {
        return response.data['gallery'];
      }
      return null;
    } catch (e) {
      print('Error fetching progress gallery: $e');
      return null;
    }
  }

  // Get progress summary
  Future<Map<String, dynamic>?> getProgressSummary(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/progress/summary/$customerId',
      );

      if (response.statusCode == 200) {
        return response.data['summary'];
      }
      return null;
    } catch (e) {
      print('Error fetching progress summary: $e');
      return null;
    }
  }

  // Get my progress
  Future<Map<String, dynamic>?> getMyProgress({String? type}) async {
    try {
      final url = '${ApiConstants.baseUrl}/progress/my-progress';
      final queryParams = type != null ? '?type=$type' : '';

      final response = await _apiService.get('$url$queryParams');

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('Error fetching my progress: $e');
      return null;
    }
  }
}
