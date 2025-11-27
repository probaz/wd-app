import '../models/loyalty_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class LoyaltyService {
  final ApiService _apiService = ApiService();

  // Get user's loyalty account
  Future<LoyaltyAccount?> getLoyaltyAccount(String userId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/account/$userId',
      );

      if (response.statusCode == 200 && response.data['account'] != null) {
        return LoyaltyAccount.fromJson(response.data['account']);
      }
      return null;
    } catch (e) {
      print('Error fetching loyalty account: $e');
      return null;
    }
  }

  // Get loyalty transaction history
  Future<List<LoyaltyTransaction>> getTransactionHistory({
    required String accountId,
    String? type,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (type != null) {
        queryParams['type'] = type;
      }

      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/account/$accountId/transactions',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['transactions'] ?? [];
        return data.map((json) => LoyaltyTransaction.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching transaction history: $e');
      return [];
    }
  }

  // Get available reward options
  Future<List<RewardOption>> getRewardOptions({
    String? category,
    int? maxPoints,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (category != null) {
        queryParams['category'] = category;
      }
      if (maxPoints != null) {
        queryParams['maxPoints'] = maxPoints.toString();
      }

      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/rewards',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['rewards'] ?? [];
        return data.map((json) => RewardOption.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching reward options: $e');
      return [];
    }
  }

  // Get reward details
  Future<RewardOption?> getRewardDetails(String rewardId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/rewards/$rewardId',
      );

      if (response.statusCode == 200 && response.data['reward'] != null) {
        return RewardOption.fromJson(response.data['reward']);
      }
      return null;
    } catch (e) {
      print('Error fetching reward details: $e');
      return null;
    }
  }

  // Redeem reward
  Future<RedemptionResult> redeemReward({
    required String accountId,
    required String rewardId,
    Map<String, dynamic>? options,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/loyalty/redeem',
        data: {
          'accountId': accountId,
          'rewardId': rewardId,
          'options': options,
        },
      );

      if (response.statusCode == 200) {
        return RedemptionResult.fromJson(response.data);
      }

      return RedemptionResult(
        success: false,
        message: response.data['message'] ?? 'Failed to redeem reward',
      );
    } catch (e) {
      print('Error redeeming reward: $e');
      return RedemptionResult(
        success: false,
        message: 'An error occurred while redeeming reward',
      );
    }
  }

  // Check if user can afford reward
  Future<Map<String, dynamic>> checkRewardEligibility({
    required String accountId,
    required String rewardId,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/rewards/$rewardId/eligibility',
        queryParameters: {'accountId': accountId},
      );

      if (response.statusCode == 200) {
        return {
          'eligible': response.data['eligible'] ?? false,
          'message': response.data['message'],
          'pointsNeeded': response.data['pointsNeeded'],
        };
      }

      return {
        'eligible': false,
        'message': 'Unable to check eligibility',
      };
    } catch (e) {
      print('Error checking reward eligibility: $e');
      return {
        'eligible': false,
        'message': 'An error occurred',
      };
    }
  }

  // Get redemption history
  Future<List<Map<String, dynamic>>> getRedemptionHistory({
    required String accountId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/account/$accountId/redemptions',
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['redemptions'] ?? [];
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching redemption history: $e');
      return [];
    }
  }

  // Get loyalty tier benefits
  Future<Map<String, dynamic>> getTierBenefits(String tier) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/tiers/$tier',
      );

      if (response.statusCode == 200) {
        return response.data['benefits'] ?? {};
      }
      return {};
    } catch (e) {
      print('Error fetching tier benefits: $e');
      return {};
    }
  }

  // Get points earning rules
  Future<List<Map<String, dynamic>>> getPointsEarningRules() async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/loyalty/rules/earning',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['rules'] ?? [];
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching earning rules: $e');
      return [];
    }
  }

  // Transfer points (if enabled)
  Future<Map<String, dynamic>> transferPoints({
    required String fromAccountId,
    required String toEmail,
    required int points,
    String? message,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/loyalty/transfer',
        data: {
          'fromAccountId': fromAccountId,
          'toEmail': toEmail,
          'points': points,
          'message': message,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Points transferred successfully',
          'remainingPoints': response.data['remainingPoints'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to transfer points',
      };
    } catch (e) {
      print('Error transferring points: $e');
      return {
        'success': false,
        'message': 'An error occurred while transferring points',
      };
    }
  }
}
