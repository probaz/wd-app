import 'package:flutter/foundation.dart';
import '../models/child_profile_model.dart';
import '../services/child_profile_service.dart';

class ChildProfileProvider with ChangeNotifier {
  final ChildProfileService _childProfileService = ChildProfileService();

  List<ChildProfile> _children = [];
  ChildProfile? _selectedChild;
  List<PickupRecord> _pickupHistory = [];
  bool _isLoading = false;
  String? _error;

  List<ChildProfile> get children => _children;
  ChildProfile? get selectedChild => _selectedChild;
  List<PickupRecord> get pickupHistory => _pickupHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all children for parent
  Future<void> loadChildren(String parentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _children = await _childProfileService.getChildren(parentId);
    } catch (e) {
      _error = 'Failed to load children';
      debugPrint('Error loading children: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load single child profile
  Future<void> loadChildProfile(String childId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedChild = await _childProfileService.getChildProfile(childId);
    } catch (e) {
      _error = 'Failed to load child profile';
      debugPrint('Error loading child profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create child profile
  Future<Map<String, dynamic>> createChild(Map<String, dynamic> childData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.createChild(childData);

      if (result['success'] && result['child'] != null) {
        _children.add(result['child'] as ChildProfile);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to create child profile';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Update child profile
  Future<Map<String, dynamic>> updateChild({
    required String childId,
    required Map<String, dynamic> updates,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.updateChild(
        childId: childId,
        updates: updates,
      );

      if (result['success'] && result['child'] != null) {
        final updatedChild = result['child'] as ChildProfile;
        final index = _children.indexWhere((c) => c.childId == childId);
        if (index != -1) {
          _children[index] = updatedChild;
        }
        if (_selectedChild?.childId == childId) {
          _selectedChild = updatedChild;
        }
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to update profile';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Add authorized person
  Future<Map<String, dynamic>> addAuthorizedPerson({
    required String childId,
    required Map<String, dynamic> personData,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.addAuthorizedPerson(
        childId: childId,
        personData: personData,
      );

      if (result['success']) {
        // Reload child profile to get updated authorized persons
        await loadChildProfile(childId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to add authorized person';
      _isLoading = false;
      notifyListeners();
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
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.removeAuthorizedPerson(
        childId: childId,
        personId: personId,
      );

      if (result['success']) {
        await loadChildProfile(childId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to remove person';
      _isLoading = false;
      notifyListeners();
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
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.addEmergencyContact(
        childId: childId,
        contactData: contactData,
      );

      if (result['success']) {
        await loadChildProfile(childId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to add emergency contact';
      _isLoading = false;
      notifyListeners();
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
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.removeEmergencyContact(
        childId: childId,
        contactId: contactId,
      );

      if (result['success']) {
        await loadChildProfile(childId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to remove contact';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Load pickup history
  Future<void> loadPickupHistory(String childId) async {
    try {
      _pickupHistory = await _childProfileService.getPickupHistory(
        childId: childId,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading pickup history: $e');
    }
  }

  // Upload child photo
  Future<Map<String, dynamic>> uploadPhoto({
    required String childId,
    required String photoPath,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.uploadPhoto(
        childId: childId,
        photoPath: photoPath,
      );

      if (result['success']) {
        await loadChildProfile(childId);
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

  // Delete child
  Future<Map<String, dynamic>> deleteChild(String childId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _childProfileService.deleteChild(childId);

      if (result['success']) {
        _children.removeWhere((c) => c.childId == childId);
        if (_selectedChild?.childId == childId) {
          _selectedChild = null;
        }
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to delete profile';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Select child
  void selectChild(ChildProfile child) {
    _selectedChild = child;
    notifyListeners();
  }

  // Clear selected child
  void clearSelectedChild() {
    _selectedChild = null;
    notifyListeners();
  }
}
