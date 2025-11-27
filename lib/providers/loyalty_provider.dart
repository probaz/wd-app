import 'package:flutter/foundation.dart';
import '../models/loyalty_model.dart';
import '../services/loyalty_service.dart';

class LoyaltyProvider with ChangeNotifier {
  final LoyaltyService _loyaltyService = LoyaltyService();

  LoyaltyAccount? _account;
  List<LoyaltyTransaction> _transactions = [];
  List<RewardOption> _rewards = [];
  List<Map<String, dynamic>> _redemptions = [];
  bool _isLoading = false;
  String? _error;

  LoyaltyAccount? get account => _account;
  List<LoyaltyTransaction> get transactions => _transactions;
  List<RewardOption> get rewards => _rewards;
  List<Map<String, dynamic>> get redemptions => _redemptions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get availablePoints => _account?.availablePoints ?? 0;
  int get totalPoints => _account?.totalPoints ?? 0;
  String get tier => _account?.tier ?? 'bronze';

  // Get affordable rewards
  List<RewardOption> get affordableRewards {
    return _rewards.where((reward) {
      return reward.pointsCost <= availablePoints &&
          reward.isAvailable &&
          !reward.isOutOfStock;
    }).toList();
  }

  // Get rewards by category
  List<RewardOption> getRewardsByCategory(String category) {
    return _rewards.where((reward) => reward.category == category).toList();
  }

  // Load loyalty account
  Future<void> loadAccount(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _account = await _loyaltyService.getLoyaltyAccount(userId);

      if (_account != null) {
        await Future.wait([
          loadTransactions(_account!.accountId),
          loadRewards(),
          loadRedemptions(_account!.accountId),
        ]);
      }
    } catch (e) {
      _error = 'Failed to load loyalty account';
      debugPrint('Error loading loyalty account: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load transaction history
  Future<void> loadTransactions(String accountId, {String? type}) async {
    try {
      _transactions = await _loyaltyService.getTransactionHistory(
        accountId: accountId,
        type: type,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }
  }

  // Load available rewards
  Future<void> loadRewards({String? category, int? maxPoints}) async {
    try {
      _rewards = await _loyaltyService.getRewardOptions(
        category: category,
        maxPoints: maxPoints,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading rewards: $e');
    }
  }

  // Load redemption history
  Future<void> loadRedemptions(String accountId) async {
    try {
      _redemptions = await _loyaltyService.getRedemptionHistory(
        accountId: accountId,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading redemptions: $e');
    }
  }

  // Redeem reward
  Future<RedemptionResult> redeemReward({
    required String rewardId,
    Map<String, dynamic>? options,
  }) async {
    if (_account == null) {
      return RedemptionResult(
        success: false,
        message: 'No loyalty account found',
      );
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _loyaltyService.redeemReward(
        accountId: _account!.accountId,
        rewardId: rewardId,
        options: options,
      );

      if (result.success) {
        // Reload account to update points
        await loadAccount(_account!.userId);
      } else {
        _error = result.message;
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to redeem reward';
      _isLoading = false;
      notifyListeners();
      return RedemptionResult(
        success: false,
        message: 'An error occurred while redeeming',
      );
    }
  }

  // Check reward eligibility
  Future<Map<String, dynamic>> checkEligibility(String rewardId) async {
    if (_account == null) {
      return {
        'eligible': false,
        'message': 'No loyalty account found',
      };
    }

    try {
      return await _loyaltyService.checkRewardEligibility(
        accountId: _account!.accountId,
        rewardId: rewardId,
      );
    } catch (e) {
      debugPrint('Error checking eligibility: $e');
      return {
        'eligible': false,
        'message': 'Unable to check eligibility',
      };
    }
  }

  // Transfer points
  Future<Map<String, dynamic>> transferPoints({
    required String toEmail,
    required int points,
    String? message,
  }) async {
    if (_account == null) {
      return {
        'success': false,
        'message': 'No loyalty account found',
      };
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _loyaltyService.transferPoints(
        fromAccountId: _account!.accountId,
        toEmail: toEmail,
        points: points,
        message: message,
      );

      if (result['success']) {
        // Reload account to update points
        await loadAccount(_account!.userId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to transfer points';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred during transfer',
      };
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh all data
  Future<void> refresh() async {
    if (_account != null) {
      await loadAccount(_account!.userId);
    }
  }
}
