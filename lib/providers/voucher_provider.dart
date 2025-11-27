import 'package:flutter/foundation.dart';
import '../models/voucher_model.dart';
import '../services/voucher_service.dart';

class VoucherProvider with ChangeNotifier {
  final VoucherService _voucherService = VoucherService();

  List<Voucher> _vouchers = [];
  Map<String, int> _summary = {};
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentUserId;

  List<Voucher> get vouchers => _vouchers;
  Map<String, int> get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Filtered vouchers
  List<Voucher> get availableVouchers =>
      _vouchers.where((v) => v.isAvailable).toList();
  List<Voucher> get redeemedVouchers =>
      _vouchers.where((v) => v.isRedeemed).toList();
  List<Voucher> get expiredVouchers =>
      _vouchers.where((v) => v.isExpired).toList();
  List<Voucher> get childcareVouchers =>
      _vouchers.where((v) => v.type == 'childcare' && v.isAvailable).toList();
  List<Voucher> get spaVouchers =>
      _vouchers.where((v) => v.type == 'spa' && v.isAvailable).toList();

  // Counts
  int get availableCount => summary['available'] ?? 0;
  int get redeemedCount => summary['redeemed'] ?? 0;
  int get expiredCount => summary['expired'] ?? 0;

  // Initialize with user ID
  void initialize(String userId) {
    _currentUserId = userId;
    loadVouchers();
  }

  // Load all vouchers
  Future<void> loadVouchers({String? status, String? type}) async {
    if (_currentUserId == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _vouchers = await _voucherService.getUserVouchers(
        userId: _currentUserId!,
        status: status,
        type: type,
      );

      // Load summary
      _summary = await _voucherService.getVoucherSummary(_currentUserId!);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load vouchers';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Redeem voucher
  Future<bool> redeemVoucher({
    required String voucherCode,
    required String businessUnit, // spa, childcare
    required double amount,
    String? bookingReference,
  }) async {
    try {
      final result = await _voucherService.redeemVoucher(
        voucherCode: voucherCode,
        businessUnit: businessUnit,
        amount: amount,
        bookingReference: bookingReference,
      );

      if (result['success']) {
        // Update local voucher status
        final index = _vouchers.indexWhere((v) => v.voucherId == voucherCode);
        if (index != -1 && result['voucher'] != null) {
          _vouchers[index] = result['voucher'];
          notifyListeners();
        }

        // Reload vouchers to get updated data
        await loadVouchers();
        return true;
      }

      return false;
    } catch (e) {
      print('Error redeeming voucher: $e');
      return false;
    }
  }

  // Validate voucher
  Future<Map<String, dynamic>> validateVoucher({
    required String voucherCode,
    required String businessUnit, // childcare, spa
    double? amount,
  }) async {
    return await _voucherService.validateVoucher(
      voucherCode: voucherCode,
      businessUnit: businessUnit,
      amount: amount,
    );
  }

  // Purchase guest pass
  Future<Map<String, dynamic>> purchaseGuestPass({
    required int quantity,
    required String paymentMethod,
  }) async {
    if (_currentUserId == null) {
      return {
        'success': false,
        'message': 'User not logged in',
      };
    }

    final result = await _voucherService.purchaseGuestPass(
      userId: _currentUserId!,
      quantity: quantity,
      paymentMethod: paymentMethod,
    );

    if (result['success']) {
      // Reload vouchers to include new guest passes
      await loadVouchers();
    }

    return result;
  }

  // Transfer voucher
  Future<Map<String, dynamic>> transferVoucher({
    required String voucherCode,
    required String recipientEmail,
    String? message,
  }) async {
    final result = await _voucherService.transferVoucher(
      voucherCode: voucherCode,
      recipientEmail: recipientEmail,
      message: message,
    );

    if (result['success']) {
      // Reload vouchers
      await loadVouchers();
    }

    return result;
  }

  // Group vouchers
  List<VoucherGroup> getGroupedVouchers() {
    return _voucherService.groupVouchers(_vouchers);
  }

  // Get vouchers expiring soon
  List<Voucher> getExpiringSoonVouchers() {
    return _vouchers.where((v) => v.isExpiringSoon).toList();
  }

  // Clear data on logout
  void clear() {
    _vouchers.clear();
    _summary.clear();
    _currentUserId = null;
    notifyListeners();
  }
}
