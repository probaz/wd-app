import 'package:flutter/foundation.dart';
import '../models/membership_model.dart';
import '../services/membership_service.dart';

class MembershipProvider with ChangeNotifier {
  final MembershipService _membershipService = MembershipService();

  Membership? _currentMembership;
  List<MembershipHistory> _history = [];
  bool _isLoading = false;
  String? _error;

  Membership? get currentMembership => _currentMembership;
  List<MembershipHistory> get history => _history;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get hasMembership => _currentMembership != null;
  bool get isStandardMember => _currentMembership?.type == 'standard';
  bool get isPremiumMember => _currentMembership?.type == 'premium';
  bool get canUpgrade => isStandardMember && _currentMembership?.status == 'active';
  bool get canDowngrade => isPremiumMember && _currentMembership?.status == 'active';

  // Load user's membership
  Future<void> loadMembership(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentMembership = await _membershipService.getUserMembership(userId);

      if (_currentMembership != null) {
        await loadHistory(_currentMembership!.membershipId);
      }
    } catch (e) {
      _error = 'Failed to load membership';
      debugPrint('Error loading membership: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load membership history
  Future<void> loadHistory(String membershipId) async {
    try {
      _history = await _membershipService.getMembershipHistory(membershipId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading membership history: $e');
    }
  }

  // Upgrade membership
  Future<Map<String, dynamic>> upgradeMembership({
    required String membershipId,
    required String newType,
    required String paymentMethod,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _membershipService.upgradeMembership(
        membershipId: membershipId,
        newType: newType,
        paymentMethod: paymentMethod,
      );

      if (result['success'] && result['membership'] != null) {
        _currentMembership = result['membership'] as Membership;
        await loadHistory(membershipId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to upgrade membership';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred while upgrading',
      };
    }
  }

  // Downgrade membership
  Future<Map<String, dynamic>> downgradeMembership({
    required String membershipId,
    required String newType,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _membershipService.downgradeMembership(
        membershipId: membershipId,
        newType: newType,
      );

      if (result['success'] && result['membership'] != null) {
        _currentMembership = result['membership'] as Membership;
        await loadHistory(membershipId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to downgrade membership';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred while downgrading',
      };
    }
  }

  // Renew membership
  Future<Map<String, dynamic>> renewMembership({
    required String membershipId,
    required String paymentMethod,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _membershipService.renewMembership(
        membershipId: membershipId,
        paymentMethod: paymentMethod,
      );

      if (result['success'] && result['membership'] != null) {
        _currentMembership = result['membership'] as Membership;
        await loadHistory(membershipId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to renew membership';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred while renewing',
      };
    }
  }

  // Cancel membership
  Future<Map<String, dynamic>> cancelMembership({
    required String membershipId,
    required String reason,
    bool immediate = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _membershipService.cancelMembership(
        membershipId: membershipId,
        reason: reason,
        immediate: immediate,
      );

      if (result['success']) {
        // Reload membership to get updated status
        if (_currentMembership != null) {
          await loadMembership(_currentMembership!.userId);
        }
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to cancel membership';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred while cancelling',
      };
    }
  }

  // Request deposit refund
  Future<Map<String, dynamic>> requestDepositRefund(String membershipId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _membershipService.requestDepositRefund(membershipId);

      if (!result['success']) {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to process refund request';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred while processing refund',
      };
    }
  }

  // Suspend membership
  Future<Map<String, dynamic>> suspendMembership({
    required String membershipId,
    required String reason,
    required DateTime resumeDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _membershipService.suspendMembership(
        membershipId: membershipId,
        reason: reason,
        resumeDate: resumeDate,
      );

      if (result['success']) {
        // Reload membership to get updated status
        if (_currentMembership != null) {
          await loadMembership(_currentMembership!.userId);
        }
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to suspend membership';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred while suspending',
      };
    }
  }

  // Reactivate membership
  Future<Map<String, dynamic>> reactivateMembership(String membershipId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _membershipService.reactivateMembership(membershipId);

      if (result['success'] && result['membership'] != null) {
        _currentMembership = result['membership'] as Membership;
        await loadHistory(membershipId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to reactivate membership';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred while reactivating',
      };
    }
  }

  // Get upgrade quote
  Future<Map<String, dynamic>> getUpgradeQuote({
    required String membershipId,
    required String newType,
  }) async {
    try {
      return await _membershipService.getUpgradeQuote(
        membershipId: membershipId,
        newType: newType,
      );
    } catch (e) {
      debugPrint('Error getting upgrade quote: $e');
      return {
        'success': false,
        'message': 'Failed to calculate upgrade cost',
      };
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
