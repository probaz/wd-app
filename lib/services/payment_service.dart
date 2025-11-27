import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'api_service.dart';
import '../constants/api_constants.dart';

class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;

  PaymentService._internal();

  final ApiService _apiService = ApiService();
  bool _initialized = false;

  // Initialize Stripe
  Future<void> initialize({required String publishableKey}) async {
    if (_initialized) return;

    try {
      Stripe.publishableKey = publishableKey;
      Stripe.merchantIdentifier = 'merchant.com.womensden';
      await Stripe.instance.applySettings();
      _initialized = true;
    } catch (e) {
      debugPrint('Error initializing Stripe: $e');
    }
  }

  // Create payment intent on backend
  Future<Map<String, dynamic>?> createPaymentIntent({
    required double amount,
    required String currency,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/payments/create-intent',
        data: {
          'amount': (amount * 100).toInt(), // Convert to cents
          'currency': currency,
          'metadata': metadata,
        },
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      debugPrint('Error creating payment intent: $e');
      return null;
    }
  }

  // Process card payment
  Future<PaymentResult> processCardPayment({
    required double amount,
    required String currency,
    Map<String, dynamic>? metadata,
    BillingDetails? billingDetails,
  }) async {
    try {
      // Step 1: Create payment intent
      final paymentIntentData = await createPaymentIntent(
        amount: amount,
        currency: currency,
        metadata: metadata,
      );

      if (paymentIntentData == null) {
        return PaymentResult(
          success: false,
          message: 'Failed to create payment intent',
        );
      }

      final clientSecret = paymentIntentData['clientSecret'] as String;

      // Step 2: Present card form and confirm payment
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Women\'s Den',
          billingDetails: billingDetails,
          style: ThemeMode.light,
        ),
      );

      // Step 3: Display payment sheet
      await Stripe.instance.presentPaymentSheet();

      return PaymentResult(
        success: true,
        message: 'Payment successful',
        paymentIntentId: paymentIntentData['id'],
      );
    } on StripeException catch (e) {
      debugPrint('Stripe error: ${e.error.message}');
      return PaymentResult(
        success: false,
        message: e.error.message ?? 'Payment failed',
        errorCode: e.error.code.name,
      );
    } catch (e) {
      debugPrint('Payment error: $e');
      return PaymentResult(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Create and confirm payment with card element
  Future<PaymentResult> createAndConfirmPayment({
    required double amount,
    required String currency,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Create payment intent
      final paymentIntentData = await createPaymentIntent(
        amount: amount,
        currency: currency,
        metadata: metadata,
      );

      if (paymentIntentData == null) {
        return PaymentResult(
          success: false,
          message: 'Failed to create payment intent',
        );
      }

      final clientSecret = paymentIntentData['clientSecret'] as String;

      // Confirm payment
      final paymentIntent = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
      );

      return PaymentResult(
        success: paymentIntent.status == PaymentIntentsStatus.Succeeded,
        message: paymentIntent.status == PaymentIntentsStatus.Succeeded
            ? 'Payment successful'
            : 'Payment ${paymentIntent.status.name.toLowerCase()}',
        paymentIntentId: paymentIntent.id,
      );
    } on StripeException catch (e) {
      return PaymentResult(
        success: false,
        message: e.error.message ?? 'Payment failed',
        errorCode: e.error.code.name,
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Save card for future use
  Future<PaymentResult> saveCard({
    BillingDetails? billingDetails,
  }) async {
    try {
      // Create setup intent on backend
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/payments/create-setup-intent',
      );

      if (response.statusCode != 200) {
        return PaymentResult(
          success: false,
          message: 'Failed to initialize card setup',
        );
      }

      final clientSecret = response.data['clientSecret'] as String;

      // Initialize setup sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          setupIntentClientSecret: clientSecret,
          merchantDisplayName: 'Women\'s Den',
          billingDetails: billingDetails,
          style: ThemeMode.light,
        ),
      );

      // Present payment sheet
      await Stripe.instance.presentPaymentSheet();

      return PaymentResult(
        success: true,
        message: 'Card saved successfully',
      );
    } on StripeException catch (e) {
      return PaymentResult(
        success: false,
        message: e.error.message ?? 'Failed to save card',
        errorCode: e.error.code.name,
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Get saved payment methods
  Future<List<PaymentMethod>> getSavedPaymentMethods() async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/payments/payment-methods',
      );

      if (response.statusCode == 200) {
        final List<dynamic> methods = response.data['paymentMethods'] ?? [];
        return methods.map((m) => PaymentMethod.fromJson(m)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching payment methods: $e');
      return [];
    }
  }

  // Delete payment method
  Future<bool> deletePaymentMethod(String paymentMethodId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.baseUrl}/payments/payment-methods/$paymentMethodId',
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting payment method: $e');
      return false;
    }
  }

  // Process payment with saved card
  Future<PaymentResult> payWithSavedCard({
    required String paymentMethodId,
    required double amount,
    required String currency,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/payments/charge',
        data: {
          'paymentMethodId': paymentMethodId,
          'amount': (amount * 100).toInt(),
          'currency': currency,
          'metadata': metadata,
        },
      );

      if (response.statusCode == 200) {
        return PaymentResult(
          success: true,
          message: 'Payment successful',
          paymentIntentId: response.data['paymentIntentId'],
        );
      }

      return PaymentResult(
        success: false,
        message: response.data['message'] ?? 'Payment failed',
      );
    } catch (e) {
      debugPrint('Error processing payment: $e');
      return PaymentResult(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Refund payment
  Future<bool> refundPayment(String paymentIntentId, {int? amount}) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/payments/refund',
        data: {
          'paymentIntentId': paymentIntentId,
          if (amount != null) 'amount': amount,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error refunding payment: $e');
      return false;
    }
  }
}

// Payment result model
class PaymentResult {
  final bool success;
  final String message;
  final String? paymentIntentId;
  final String? errorCode;

  PaymentResult({
    required this.success,
    required this.message,
    this.paymentIntentId,
    this.errorCode,
  });
}

// Payment method model
class PaymentMethod {
  final String id;
  final String type;
  final String? last4;
  final String? brand;
  final int? expMonth;
  final int? expYear;

  PaymentMethod({
    required this.id,
    required this.type,
    this.last4,
    this.brand,
    this.expMonth,
    this.expYear,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    final card = json['card'] as Map<String, dynamic>?;
    return PaymentMethod(
      id: json['id'] as String,
      type: json['type'] as String,
      last4: card?['last4'] as String?,
      brand: card?['brand'] as String?,
      expMonth: card?['exp_month'] as int?,
      expYear: card?['exp_year'] as int?,
    );
  }

  String get displayName {
    if (brand != null && last4 != null) {
      return '${brand!.toUpperCase()} ****$last4';
    }
    return type;
  }
}
