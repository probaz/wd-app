import '../models/voucher_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class VoucherService {
  final ApiService _apiService = ApiService();

  // Get user's vouchers
  // Backend endpoint: GET /vouchers/customer/:customerId
  Future<List<Voucher>> getUserVouchers({
    required String userId,
    String? status, // available, redeemed, expired, all
    String? type, // childcare, spa
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null && status != 'all') {
        queryParams['status'] = status;
      }
      if (type != null) {
        queryParams['type'] = type;
      }

      final response = await _apiService.get(
        '/vouchers/customer/$userId',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['vouchers'] ?? [];
        return data.map((json) => Voucher.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching vouchers: $e');
      return [];
    }
  }

  // Get available vouchers (quick access)
  Future<List<Voucher>> getAvailableVouchers({
    required String userId,
    String? type,
  }) async {
    return await getUserVouchers(
      userId: userId,
      status: 'available',
      type: type,
    );
  }

  // Get voucher details
  // Backend endpoint: GET /vouchers/details/:voucherCode
  Future<Voucher?> getVoucher(String voucherCode) async {
    try {
      final response = await _apiService.get(
        '/vouchers/details/$voucherCode',
      );

      if (response.statusCode == 200) {
        return Voucher.fromJson(response.data['voucher']);
      }
      return null;
    } catch (e) {
      print('Error fetching voucher: $e');
      return null;
    }
  }

  // Redeem voucher
  // Backend endpoint: POST /vouchers/redeem
  Future<Map<String, dynamic>> redeemVoucher({
    required String voucherCode,
    required String businessUnit, // spa, childcare
    required double amount,
    String? bookingReference,
  }) async {
    try {
      final response = await _apiService.post(
        '/vouchers/redeem',
        data: {
          'voucherCode': voucherCode,
          'businessUnit': businessUnit,
          'amount': amount,
          'bookingReference': bookingReference,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Voucher redeemed successfully',
          'voucher': response.data['voucher'] != null
              ? Voucher.fromJson(response.data['voucher'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to redeem voucher',
      };
    } catch (e) {
      print('Error redeeming voucher: $e');
      return {
        'success': false,
        'message': 'An error occurred while redeeming voucher',
      };
    }
  }

  // Validate voucher for use
  // Backend endpoint: GET /vouchers/details/:voucherCode (includes validation)
  Future<Map<String, dynamic>> validateVoucher({
    required String voucherCode,
    required String businessUnit, // childcare, spa
    double? amount,
  }) async {
    try {
      final response = await _apiService.get(
        '/vouchers/details/$voucherCode',
      );

      if (response.statusCode == 200) {
        final voucher = response.data['voucher'] != null
            ? Voucher.fromJson(response.data['voucher'])
            : null;

        // Check if voucher is valid for use
        final bool isValid = voucher != null &&
            voucher.status == 'available' &&
            !voucher.isExpired &&
            voucher.type == businessUnit;

        // Check if amount is within remaining value
        final bool hasEnoughValue = amount == null ||
            (voucher?.value ?? 0) >= amount;

        return {
          'valid': isValid && hasEnoughValue,
          'message': isValid && hasEnoughValue
              ? 'Voucher is valid'
              : !isValid
                  ? 'Voucher is not available or expired'
                  : 'Insufficient voucher value',
          'voucher': voucher,
        };
      }

      return {
        'valid': false,
        'message': response.data['message'] ?? 'Voucher not found',
      };
    } catch (e) {
      print('Error validating voucher: $e');
      return {
        'valid': false,
        'message': 'An error occurred while validating voucher',
      };
    }
  }

  // Get voucher summary/statistics
  // Note: Backend doesn't have summary endpoint, calculate from full list
  Future<Map<String, int>> getVoucherSummary(String userId) async {
    try {
      // Get all vouchers and calculate summary
      final vouchers = await getUserVouchers(userId: userId, status: 'all');

      int available = 0;
      int redeemed = 0;
      int expired = 0;
      int childcare = 0;
      int spa = 0;

      for (var voucher in vouchers) {
        if (voucher.isAvailable) available++;
        if (voucher.isRedeemed) redeemed++;
        if (voucher.isExpired) expired++;
        if (voucher.type == 'childcare') childcare++;
        if (voucher.type == 'spa') spa++;
      }

      return {
        'available': available,
        'redeemed': redeemed,
        'expired': expired,
        'childcare': childcare,
        'spa': spa,
      };
    } catch (e) {
      print('Error calculating voucher summary: $e');
      return {
        'available': 0,
        'redeemed': 0,
        'expired': 0,
        'childcare': 0,
        'spa': 0,
      };
    }
  }

  // Get voucher summary from backend (if available)
  Future<Map<String, int>> _getVoucherSummaryFromBackend(String userId) async {
    try {
      final response = await _apiService.get(
        '/vouchers/customer/$userId/summary',
      );

      if (response.statusCode == 200) {
        return {
          'available': response.data['available'] as int? ?? 0,
          'redeemed': response.data['redeemed'] as int? ?? 0,
          'expired': response.data['expired'] as int? ?? 0,
          'childcare': response.data['childcare'] as int? ?? 0,
          'spa': response.data['spa'] as int? ?? 0,
        };
      }

      return {
        'available': 0,
        'redeemed': 0,
        'expired': 0,
        'childcare': 0,
        'spa': 0,
      };
    } catch (e) {
      print('Error fetching voucher summary: $e');
      return {
        'available': 0,
        'redeemed': 0,
        'expired': 0,
        'childcare': 0,
        'spa': 0,
      };
    }
  }

  // Purchase guest pass voucher
  // Note: Backend uses guest pass service, not voucher endpoint
  // May need to call /gym/guest-passes endpoints instead
  Future<Map<String, dynamic>> purchaseGuestPass({
    required String userId,
    required int quantity,
    required String paymentMethod,
  }) async {
    try {
      final response = await _apiService.post(
        '/gym/guest-passes/purchase',
        data: {
          'customerId': userId,
          'quantity': quantity,
          'paymentMethod': paymentMethod,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Guest pass purchased successfully',
          'vouchers': response.data['vouchers'] != null
              ? (response.data['vouchers'] as List)
                  .map((v) => Voucher.fromJson(v))
                  .toList()
              : [],
          'paymentReference': response.data['paymentReference'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to purchase guest pass',
      };
    } catch (e) {
      print('Error purchasing guest pass: $e');
      return {
        'success': false,
        'message': 'An error occurred while purchasing guest pass',
      };
    }
  }

  // Transfer voucher (if transferable)
  // Note: Backend may not have transfer endpoint implemented
  Future<Map<String, dynamic>> transferVoucher({
    required String voucherCode,
    required String recipientEmail,
    String? message,
  }) async {
    try {
      final response = await _apiService.post(
        '/vouchers/transfer',
        data: {
          'voucherCode': voucherCode,
          'recipientEmail': recipientEmail,
          'message': message,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Voucher transferred successfully',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to transfer voucher',
      };
    } catch (e) {
      print('Error transferring voucher: $e');
      return {
        'success': false,
        'message': 'An error occurred while transferring voucher',
      };
    }
  }

  // Group vouchers by type
  List<VoucherGroup> groupVouchers(List<Voucher> vouchers) {
    final Map<String, List<Voucher>> grouped = {};

    for (var voucher in vouchers) {
      if (!grouped.containsKey(voucher.type)) {
        grouped[voucher.type] = [];
      }
      grouped[voucher.type]!.add(voucher);
    }

    return grouped.entries
        .map((entry) => VoucherGroup(
              type: entry.key,
              vouchers: entry.value,
            ))
        .toList();
  }
}
