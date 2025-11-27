import 'package:flutter/material.dart';
import 'api_service.dart';
import '../constants/api_constants.dart';

class PaynowService {
  static final PaynowService _instance = PaynowService._internal();
  factory PaynowService() => _instance;

  PaynowService._internal();

  final ApiService _apiService = ApiService();

  // Initiate Paynow payment
  Future<PaynowPaymentResult> initiatePayment({
    required double amount,
    required String currency, // USD or ZWL
    required String paymentMethod, // ecocash, onemoney, card
    required String email,
    String? phone,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/payments/paynow/initiate',
        data: {
          'amount': amount,
          'currency': currency,
          'paymentMethod': paymentMethod,
          'email': email,
          'phone': phone,
          'metadata': metadata,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return PaynowPaymentResult.fromJson(response.data);
      }

      return PaynowPaymentResult(
        success: false,
        message: response.data['message'] ?? 'Payment initiation failed',
      );
    } catch (e) {
      debugPrint('Error initiating Paynow payment: $e');
      return PaynowPaymentResult(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Check payment status
  Future<PaynowPaymentStatus> checkPaymentStatus(String reference) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/payments/paynow/status/$reference',
      );

      if (response.statusCode == 200) {
        return PaynowPaymentStatus.fromJson(response.data);
      }

      return PaynowPaymentStatus(
        reference: reference,
        status: 'failed',
        message: 'Failed to check payment status',
      );
    } catch (e) {
      debugPrint('Error checking payment status: $e');
      return PaynowPaymentStatus(
        reference: reference,
        status: 'error',
        message: 'An unexpected error occurred',
      );
    }
  }

  // Poll payment status until complete or timeout
  Future<PaynowPaymentStatus> pollPaymentStatus({
    required String reference,
    int maxAttempts = 30,
    Duration interval = const Duration(seconds: 2),
  }) async {
    for (int i = 0; i < maxAttempts; i++) {
      final status = await checkPaymentStatus(reference);

      if (status.status == 'paid' || status.status == 'cancelled' || status.status == 'failed') {
        return status;
      }

      if (i < maxAttempts - 1) {
        await Future.delayed(interval);
      }
    }

    return PaynowPaymentStatus(
      reference: reference,
      status: 'timeout',
      message: 'Payment status check timed out',
    );
  }

  // Get supported payment methods
  List<PaynowPaymentMethod> getSupportedMethods() {
    return [
      PaynowPaymentMethod(
        code: 'ecocash',
        name: 'EcoCash',
        icon: Icons.phone_android,
        description: 'Pay with EcoCash mobile money',
        currencies: ['USD', 'ZWL'],
      ),
      PaynowPaymentMethod(
        code: 'onemoney',
        name: 'OneMoney',
        icon: Icons.phone_iphone,
        description: 'Pay with OneMoney mobile money',
        currencies: ['USD', 'ZWL'],
      ),
      PaynowPaymentMethod(
        code: 'card',
        name: 'Debit/Credit Card',
        icon: Icons.credit_card,
        description: 'Pay with Visa or Mastercard',
        currencies: ['USD', 'ZWL'],
      ),
    ];
  }

  // Format currency
  String formatCurrency(double amount, String currency) {
    if (currency == 'USD') {
      return '\$${amount.toStringAsFixed(2)}';
    } else if (currency == 'ZWL') {
      return 'ZWL ${amount.toStringAsFixed(2)}';
    }
    return '${amount.toStringAsFixed(2)} $currency';
  }
}

// Payment result model
class PaynowPaymentResult {
  final bool success;
  final String message;
  final String? reference;
  final String? pollUrl;
  final String? redirectUrl;
  final Map<String, dynamic>? instructions; // For mobile money USSD instructions

  PaynowPaymentResult({
    required this.success,
    required this.message,
    this.reference,
    this.pollUrl,
    this.redirectUrl,
    this.instructions,
  });

  factory PaynowPaymentResult.fromJson(Map<String, dynamic> json) {
    return PaynowPaymentResult(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      reference: json['reference'] as String?,
      pollUrl: json['pollUrl'] as String?,
      redirectUrl: json['redirectUrl'] as String?,
      instructions: json['instructions'] as Map<String, dynamic>?,
    );
  }
}

// Payment status model
class PaynowPaymentStatus {
  final String reference;
  final String status; // pending, paid, cancelled, failed, timeout, error
  final String? message;
  final double? amount;
  final String? currency;
  final String? paymentMethod;
  final String? paynowReference;
  final DateTime? paidAt;

  PaynowPaymentStatus({
    required this.reference,
    required this.status,
    this.message,
    this.amount,
    this.currency,
    this.paymentMethod,
    this.paynowReference,
    this.paidAt,
  });

  factory PaynowPaymentStatus.fromJson(Map<String, dynamic> json) {
    return PaynowPaymentStatus(
      reference: json['reference'] as String,
      status: json['status'] as String,
      message: json['message'] as String?,
      amount: json['amount'] != null ? (json['amount'] as num).toDouble() : null,
      currency: json['currency'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      paynowReference: json['paynowReference'] as String?,
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt'] as String) : null,
    );
  }

  bool get isPaid => status == 'paid';
  bool get isPending => status == 'pending' || status == 'sent' || status == 'awaiting-delivery';
  bool get isFailed => status == 'failed' || status == 'cancelled' || status == 'error' || status == 'timeout';
}

// Payment method model
class PaynowPaymentMethod {
  final String code;
  final String name;
  final IconData icon;
  final String description;
  final List<String> currencies;

  PaynowPaymentMethod({
    required this.code,
    required this.name,
    required this.icon,
    required this.description,
    required this.currencies,
  });

  bool supportsCurrency(String currency) {
    return currencies.contains(currency);
  }
}
