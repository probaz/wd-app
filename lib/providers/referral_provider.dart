import 'package:flutter/foundation.dart';
import '../models/referral_model.dart';
import '../services/referral_service.dart';

class ReferralProvider with ChangeNotifier {
  final ReferralService _referralService = ReferralService();

  ReferralStats? _stats;
  List<Referral> _myReferrals = [];
  Referral? _referredBy;
  List<ReferralLeaderboardEntry> _leaderboard = [];

  bool _isLoading = false;
  String? _error;

  ReferralStats? get stats => _stats;
  List<Referral> get myReferrals => _myReferrals;
  Referral? get referredBy => _referredBy;
  List<ReferralLeaderboardEntry> get leaderboard => _leaderboard;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Generate referral code
  Future<Map<String, dynamic>> generateCode(String customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _referralService.generateReferralCode(customerId);

      if (result['success']) {
        // Reload stats to get the new code
        await loadStats(customerId);
      } else {
        _error = result['message'];
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to generate code';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Apply referral code
  Future<Map<String, dynamic>> applyCode({
    required String refereeId,
    required String referralCode,
  }) async {
    try {
      final result = await _referralService.applyReferralCode(
        refereeId: refereeId,
        referralCode: referralCode,
      );

      if (result['success']) {
        // Reload data
        await loadHistory(refereeId);
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to apply code',
      };
    }
  }

  // Load referral statistics
  Future<void> loadStats(String customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await _referralService.getReferralStats(customerId);
    } catch (e) {
      _error = 'Failed to load stats';
      debugPrint('Error loading stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load referral history
  Future<void> loadHistory(String customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final history = await _referralService.getReferralHistory(customerId);

      _myReferrals = history['asReferrer'] ?? [];
      _referredBy = history['asReferee'];
    } catch (e) {
      _error = 'Failed to load history';
      debugPrint('Error loading history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load leaderboard
  Future<void> loadLeaderboard({String period = 'all_time'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _leaderboard = await _referralService.getLeaderboard(period: period);
    } catch (e) {
      _error = 'Failed to load leaderboard';
      debugPrint('Error loading leaderboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load all referral data
  Future<void> loadAllData(String customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.wait([
        loadStats(customerId),
        loadHistory(customerId),
      ]);
    } catch (e) {
      _error = 'Failed to load data';
      debugPrint('Error loading all data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
