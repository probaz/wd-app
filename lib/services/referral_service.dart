import '../models/referral_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class ReferralService {
  final ApiService _apiService = ApiService();

  // Generate referral code for customer
  Future<Map<String, dynamic>> generateReferralCode(String customerId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/referrals/generate-code',
        data: {'customerId': customerId},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Referral code generated',
          'referralCode': response.data['referralCode'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to generate code',
      };
    } catch (e) {
      print('Error generating referral code: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Apply referral code during signup
  Future<Map<String, dynamic>> applyReferralCode({
    required String refereeId,
    required String referralCode,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/referrals/apply-code',
        data: {
          'refereeId': refereeId,
          'referralCode': referralCode,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Referral code applied',
          'referral': response.data['referral'] != null
              ? Referral.fromJson(response.data['referral'])
              : null,
          'incentive': response.data['incentive'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Invalid referral code',
      };
    } catch (e) {
      print('Error applying referral code: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Get customer's referral statistics
  Future<ReferralStats?> getReferralStats(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/referrals/customer/$customerId/stats',
      );

      if (response.statusCode == 200 && response.data['stats'] != null) {
        return ReferralStats.fromJson(response.data['stats']);
      }
      return null;
    } catch (e) {
      print('Error fetching referral stats: $e');
      return null;
    }
  }

  // Get customer's referral history
  Future<Map<String, dynamic>> getReferralHistory(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/referrals/customer/$customerId/history',
      );

      if (response.statusCode == 200) {
        final List<dynamic> asReferrerData = response.data['asReferrer'] ?? [];
        final asRefereeData = response.data['asReferee'];

        return {
          'asReferrer': asReferrerData
              .map((json) => Referral.fromJson(json))
              .toList(),
          'asReferee': asRefereeData != null
              ? Referral.fromJson(asRefereeData)
              : null,
        };
      }
      return {'asReferrer': [], 'asReferee': null};
    } catch (e) {
      print('Error fetching referral history: $e');
      return {'asReferrer': [], 'asReferee': null};
    }
  }

  // Get referral leaderboard
  Future<List<ReferralLeaderboardEntry>> getLeaderboard({
    String period = 'all_time',
    int limit = 50,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/referrals/leaderboard',
        queryParameters: {
          'period': period,
          'limit': limit.toString(),
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['leaderboard'] ?? [];
        return data
            .map((json) => ReferralLeaderboardEntry.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error fetching referral leaderboard: $e');
      return [];
    }
  }
}
