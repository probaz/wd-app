import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/voucher_provider.dart';
import '../../services/payment_service.dart';
import '../../services/paynow_service.dart';

class PurchaseGuestPassScreen extends StatefulWidget {
  const PurchaseGuestPassScreen({super.key});

  @override
  State<PurchaseGuestPassScreen> createState() => _PurchaseGuestPassScreenState();
}

class _PurchaseGuestPassScreenState extends State<PurchaseGuestPassScreen> {
  int _quantity = 1;
  String _paymentMethod = 'stripe'; // stripe, paynow_ecocash, paynow_onemoney, paynow_card
  bool _isPurchasing = false;

  final double _pricePerPass = 10.0; // $10 per guest pass

  @override
  Widget build(BuildContext context) {
    final totalPrice = _pricePerPass * _quantity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Guest Pass'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Gym Guest Pass',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Give your friends access to The Ring for a day!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
            const SizedBox(height: 24),

            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.gym.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gym.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.fitness_center, color: AppColors.gym),
                      SizedBox(width: 8),
                      Text(
                        'What\'s Included',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildBulletPoint('Full gym access for 1 day'),
                  _buildBulletPoint('Circuit training'),
                  _buildBulletPoint('All classes'),
                  _buildBulletPoint('Valid for 30 days from purchase'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Quantity Selector
            const Text(
              'Quantity',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.grey300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                  ),
                  Text(
                    '$_quantity',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _quantity < 10
                        ? () => setState(() => _quantity++)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildPaymentOption(
              'stripe',
              'Credit/Debit Card (Stripe)',
              Icons.credit_card,
            ),
            _buildPaymentOption(
              'paynow_ecocash',
              'EcoCash',
              Icons.phone_android,
            ),
            _buildPaymentOption(
              'paynow_onemoney',
              'OneMoney',
              Icons.phone_iphone,
            ),
            _buildPaymentOption(
              'paynow_card',
              'Zimbabwean Cards',
              Icons.credit_card,
            ),
            const SizedBox(height: 32),

            // Price Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Price per pass:'),
                      Text(
                        '\$${_pricePerPass.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Quantity: $_quantity'),
                      Text(
                        '\$${totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Purchase Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isPurchasing ? null : _handlePurchase,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isPurchasing
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                        ),
                      )
                    : Text(
                        'Purchase for \$${totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 16, color: AppColors.gym),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData icon) {
    return RadioListTile<String>(
      value: value,
      groupValue: _paymentMethod,
      onChanged: (val) => setState(() => _paymentMethod = val!),
      title: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
      activeColor: AppColors.primary,
    );
  }

  Future<void> _handlePurchase() async {
    setState(() => _isPurchasing = true);

    final totalPrice = _pricePerPass * _quantity;

    try {
      // Process payment based on selected method
      bool paymentSuccess = false;

      if (_paymentMethod == 'stripe') {
        // Stripe payment
        final paymentService = PaymentService();
        final result = await paymentService.processCardPayment(
          amount: totalPrice,
          currency: 'usd',
          metadata: {
            'type': 'guest_pass',
            'quantity': _quantity.toString(),
          },
        );
        paymentSuccess = result.success;
      } else if (_paymentMethod.startsWith('paynow_')) {
        // Paynow payment
        final paynowService = PaynowService();
        final method = _paymentMethod.replaceFirst('paynow_', '');

        final result = await paynowService.initiatePayment(
          amount: totalPrice,
          currency: 'USD',
          paymentMethod: method,
          email: 'user@example.com', // Get from user profile
          metadata: {
            'type': 'guest_pass',
            'quantity': _quantity.toString(),
          },
        );

        if (result.success && result.reference != null) {
          // Poll for payment status
          final statusResult = await paynowService.pollPaymentStatus(
            reference: result.reference!,
          );
          paymentSuccess = statusResult.isPaid;
        }
      }

      if (paymentSuccess) {
        // Create guest pass vouchers
        if (mounted) {
          final voucherProvider = Provider.of<VoucherProvider>(context, listen: false);
          final voucherResult = await voucherProvider.purchaseGuestPass(
            quantity: _quantity,
            paymentMethod: _paymentMethod,
          );

          setState(() => _isPurchasing = false);

          if (voucherResult['success']) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Successfully purchased $_quantity guest pass${_quantity > 1 ? 'es' : ''}!'),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.pop(context);
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(voucherResult['message'] ?? 'Failed to create vouchers'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          }
        }
      } else {
        setState(() => _isPurchasing = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment failed. Please try again.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isPurchasing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An error occurred. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
