import 'package:flutter/foundation.dart';
import '../models/childcare_model.dart';
import '../services/childcare_service.dart';

class ChildcareProvider with ChangeNotifier {
  final ChildcareService _childcareService = ChildcareService();

  List<Child> _children = [];
  List<ChildcareBooking> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Child> get children => _children;
  List<ChildcareBooking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasChildren => _children.isNotEmpty;

  // Load children
  Future<void> loadChildren({String? parentId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _children = await _childcareService.getChildren(parentId: parentId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load children';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load bookings
  Future<void> loadBookings() async {
    try {
      _bookings = await _childcareService.getMyBookings();
      notifyListeners();
    } catch (e) {
      // Silently fail
    }
  }

  // Add child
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
    final result = await _childcareService.addChild(
      parentId: parentId,
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      allergies: allergies,
      medicalConditions: medicalConditions,
      dietaryRestrictions: dietaryRestrictions,
      emergencyContactName: emergencyContactName,
      emergencyContactRelationship: emergencyContactRelationship,
      emergencyContactPhone: emergencyContactPhone,
      photoConsent: photoConsent,
    );

    if (result['success']) {
      await loadChildren();
    }

    return result;
  }

  // Update child
  Future<Map<String, dynamic>> updateChild({
    required String childId,
    required DateTime dateOfBirth,
    String? firstName,
    String? lastName,
    String? gender,
    List<String>? allergies,
    List<String>? medicalConditions,
    List<String>? dietaryRestrictions,
    String? emergencyContactName,
    String? emergencyContactRelationship,
    String? emergencyContactPhone,
    bool? photoConsent,
  }) async {
    final result = await _childcareService.updateChild(
      childId: childId,
      dateOfBirth: dateOfBirth,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      allergies: allergies,
      medicalConditions: medicalConditions,
      dietaryRestrictions: dietaryRestrictions,
      emergencyContactName: emergencyContactName,
      emergencyContactRelationship: emergencyContactRelationship,
      emergencyContactPhone: emergencyContactPhone,
      photoConsent: photoConsent,
    );

    if (result['success']) {
      await loadChildren();
    }

    return result;
  }

  // Delete child
  Future<Map<String, dynamic>> deleteChild(String childId) async {
    final result = await _childcareService.deleteChild(childId);
    if (result['success']) {
      await loadChildren();
    }
    return result;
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
    final result = await _childcareService.bookChildcare(
      childId: childId,
      parentId: parentId,
      startTime: startTime,
      endTime: endTime,
      notes: notes,
      voucherCode: voucherCode,
    );

    if (result['success']) {
      await loadBookings();
    }

    return result;
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    final result = await _childcareService.cancelBooking(bookingId);
    if (result['success']) {
      await loadBookings();
    }
    return result;
  }

  // Get child by ID
  Child? getChildById(String id) {
    try {
      return _children.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get children with allergies
  List<Child> get childrenWithAllergies {
    return _children.where((c) => c.allergies.isNotEmpty).toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
