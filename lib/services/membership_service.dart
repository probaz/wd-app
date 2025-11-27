import '../models/membership_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class MembershipService {
  final ApiService _apiService = ApiService();

  // Get user's membership
  Future<Membership?> getUserMembership(String userId) async {
    try {
      final response = await _apiService.get('/memberships/user/$userId');

      if (response.statusCode == 200 && response.data['membership'] != null) {
        return Membership.fromJson(response.data['membership']);
      }
      return null;
    } catch (e) {
      print('Error fetching membership: $e');
      return null;
    }
  }

  // Get membership history
  Future<List<MembershipHistory>> getMembershipHistory(String membershipId) async {
    try {
      final response = await _apiService.get('/memberships/$membershipId/history');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['history'] ?? [];
        return data.map((json) => MembershipHistory.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching membership history: $e');
      return [];
    }
  }

  // Upgrade membership
  Future<Map<String, dynamic>> upgradeMembership({
    required String membershipId,
    required String newType,
    required String paymentMethod,
  }) async {
    try {
      final response = await _apiService.post(
        '/memberships/$membershipId/upgrade',
        data: {
          'newType': newType,
          'paymentMethod': paymentMethod,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Membership upgraded successfully',
          'membership': response.data['membership'] != null
              ? Membership.fromJson(response.data['membership'])
              : null,
          'prorationAmount': response.data['prorationAmount'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to upgrade membership',
      };
    } catch (e) {
      print('Error upgrading membership: $e');
      return {
        'success': false,
        'message': 'An error occurred while upgrading membership',
      };
    }
  }

  // Downgrade membership
  Future<Map<String, dynamic>> downgradeMembership({
    required String membershipId,
    required String newType,
  }) async {
    try {
      final response = await _apiService.post(
        '/memberships/$membershipId/downgrade',
        data: {
          'newType': newType,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Membership downgraded successfully',
          'membership': response.data['membership'] != null
              ? Membership.fromJson(response.data['membership'])
              : null,
          'effectiveDate': response.data['effectiveDate'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to downgrade membership',
      };
    } catch (e) {
      print('Error downgrading membership: $e');
      return {
        'success': false,
        'message': 'An error occurred while downgrading membership',
      };
    }
  }

  // Renew membership
  Future<Map<String, dynamic>> renewMembership({
    required String membershipId,
    required String paymentMethod,
  }) async {
    try {
      final response = await _apiService.post(
        '/memberships/$membershipId/renew',
        data: {
          'paymentMethod': paymentMethod,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Membership renewed successfully',
          'membership': response.data['membership'] != null
              ? Membership.fromJson(response.data['membership'])
              : null,
          'nextRenewalDate': response.data['nextRenewalDate'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to renew membership',
      };
    } catch (e) {
      print('Error renewing membership: $e');
      return {
        'success': false,
        'message': 'An error occurred while renewing membership',
      };
    }
  }

  // Cancel membership
  Future<Map<String, dynamic>> cancelMembership({
    required String membershipId,
    required String reason,
    bool immediate = false,
  }) async {
    try {
      final response = await _apiService.post(
        '/memberships/$membershipId/cancel',
        data: {
          'reason': reason,
          'immediate': immediate,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Membership cancelled successfully',
          'effectiveDate': response.data['effectiveDate'],
          'refundAmount': response.data['refundAmount'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to cancel membership',
      };
    } catch (e) {
      print('Error cancelling membership: $e');
      return {
        'success': false,
        'message': 'An error occurred while cancelling membership',
      };
    }
  }

  // Request deposit refund (for standard members with 3+ consecutive months)
  Future<Map<String, dynamic>> requestDepositRefund(String membershipId) async {
    try {
      final response = await _apiService.post(
        '/memberships/$membershipId/refund-deposit',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Deposit refund processed successfully',
          'refundAmount': response.data['refundAmount'],
          'refundMethod': response.data['refundMethod'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to process deposit refund',
      };
    } catch (e) {
      print('Error requesting deposit refund: $e');
      return {
        'success': false,
        'message': 'An error occurred while processing refund',
      };
    }
  }

  // Suspend membership (temporary hold)
  Future<Map<String, dynamic>> suspendMembership({
    required String membershipId,
    required String reason,
    required DateTime resumeDate,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/memberships/$membershipId/suspend',
        data: {
          'reason': reason,
          'resumeDate': resumeDate.toIso8601String(),
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Membership suspended successfully',
          'resumeDate': response.data['resumeDate'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to suspend membership',
      };
    } catch (e) {
      print('Error suspending membership: $e');
      return {
        'success': false,
        'message': 'An error occurred while suspending membership',
      };
    }
  }

  // Reactivate suspended membership
  Future<Map<String, dynamic>> reactivateMembership(String membershipId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/memberships/$membershipId/reactivate',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Membership reactivated successfully',
          'membership': response.data['membership'] != null
              ? Membership.fromJson(response.data['membership'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to reactivate membership',
      };
    } catch (e) {
      print('Error reactivating membership: $e');
      return {
        'success': false,
        'message': 'An error occurred while reactivating membership',
      };
    }
  }

  // Get upgrade options and pricing
  Future<Map<String, dynamic>> getUpgradeQuote({
    required String membershipId,
    required String newType,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/memberships/$membershipId/upgrade-quote',
        queryParameters: {'newType': newType},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'prorationAmount': response.data['prorationAmount'],
          'newMonthlyFee': response.data['newMonthlyFee'],
          'effectiveDate': response.data['effectiveDate'],
          'benefits': response.data['benefits'],
        };
      }

      return {
        'success': false,
        'message': 'Failed to get upgrade quote',
      };
    } catch (e) {
      print('Error getting upgrade quote: $e');
      return {
        'success': false,
        'message': 'An error occurred while calculating quote',
      };
    }
  }
}
