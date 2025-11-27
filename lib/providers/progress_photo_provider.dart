import 'package:flutter/foundation.dart';
import '../models/progress_photo_model.dart';
import '../services/progress_photo_service.dart';

class ProgressPhotoProvider with ChangeNotifier {
  final ProgressPhotoService _progressPhotoService = ProgressPhotoService();

  // Gym Progress
  List<GymProgressPhoto> _gymPhotos = [];

  // Spa Progress
  List<SpaProgressPhoto> _spaTimeline = [];
  final Map<String, ProgressComparison> _treatmentComparisons = {};

  bool _isLoading = false;
  String? _error;

  List<GymProgressPhoto> get gymPhotos => _gymPhotos;
  List<SpaProgressPhoto> get spaTimeline => _spaTimeline;
  Map<String, ProgressComparison> get treatmentComparisons => _treatmentComparisons;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load gym progress photos
  Future<void> loadGymPhotos(String customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _gymPhotos = await _progressPhotoService.getGymProgressPhotos(customerId);
    } catch (e) {
      _error = 'Failed to load gym progress photos';
      debugPrint('Error loading gym photos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load spa progress timeline
  Future<void> loadSpaTimeline(String customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _spaTimeline = await _progressPhotoService.getCustomerTimeline(customerId);
    } catch (e) {
      _error = 'Failed to load spa timeline';
      debugPrint('Error loading spa timeline: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load treatment comparison
  Future<void> loadTreatmentComparison({
    required String customerId,
    required String treatmentType,
  }) async {
    try {
      final comparison = await _progressPhotoService.getTreatmentComparison(
        customerId: customerId,
        treatmentType: treatmentType,
      );

      if (comparison != null) {
        _treatmentComparisons[treatmentType] = comparison;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading treatment comparison: $e');
    }
  }

  // Upload gym progress photo (legacy)
  Future<Map<String, dynamic>> uploadGymPhoto({
    required String customerId,
    required String photoPath,
    required String photoType,
    Map<String, double>? measurements,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _progressPhotoService.createGymProgressPhoto(
        customerId: customerId,
        photoPath: photoPath,
        photoType: photoType,
        measurements: measurements,
        notes: notes,
      );

      if (result['success'] && result['photo'] != null) {
        _gymPhotos.insert(0, result['photo'] as GymProgressPhoto);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to upload photo';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Upload gym progress with new endpoint
  Future<Map<String, dynamic>> uploadGymProgress({
    required String customerId,
    required dynamic photoFile,
    required String photoType,
    Map<String, double>? measurements,
    String? notes,
    bool consentGiven = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _progressPhotoService.uploadGymProgress(
        customerId: customerId,
        photoFile: photoFile,
        photoType: photoType,
        measurements: measurements,
        notes: notes,
        consentGiven: consentGiven,
      );

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to upload photo';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Upload spa progress with new endpoint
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
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _progressPhotoService.uploadSpaProgress(
        customerId: customerId,
        photoFile: photoFile,
        photoType: photoType,
        treatmentType: treatmentType,
        targetArea: targetArea,
        satisfactionRating: satisfactionRating,
        notes: notes,
        consentGiven: consentGiven,
      );

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to upload photo';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Create spa progress photo
  Future<Map<String, dynamic>> createSpaProgressPhoto({
    required String customerId,
    required String sessionId,
    required String treatmentType,
    required String stage,
    required Map<String, String> photoPaths,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Create progress photo record
      final createResult = await _progressPhotoService.createSpaProgressPhoto(
        customerId: customerId,
        sessionId: sessionId,
        treatmentType: treatmentType,
        stage: stage,
      );

      if (!createResult['success']) {
        _error = createResult['message'];
        _isLoading = false;
        notifyListeners();
        return createResult;
      }

      final progressPhoto = createResult['progressPhoto'] as SpaProgressPhoto;

      // Upload angle photos
      final uploadResult = await _progressPhotoService.uploadAnglePhotos(
        progressPhotoId: progressPhoto.photoId,
        photoPaths: photoPaths,
      );

      if (uploadResult['success']) {
        await loadSpaTimeline(customerId);
      } else {
        _error = uploadResult['message'];
      }

      _isLoading = false;
      notifyListeners();
      return uploadResult;
    } catch (e) {
      _error = 'Failed to create progress photo';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Delete gym photo
  Future<Map<String, dynamic>> deleteGymPhoto(String photoId) async {
    try {
      final result = await _progressPhotoService.deleteGymProgressPhoto(photoId);

      if (result['success']) {
        _gymPhotos.removeWhere((p) => p.photoId == photoId);
        notifyListeners();
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to delete photo',
      };
    }
  }

  // Delete spa photo
  Future<Map<String, dynamic>> deleteSpaPhoto(String photoId) async {
    try {
      final result = await _progressPhotoService.deleteSpaProgressPhoto(photoId);

      if (result['success']) {
        _spaTimeline.removeWhere((p) => p.photoId == photoId);
        notifyListeners();
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to delete photo',
      };
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
