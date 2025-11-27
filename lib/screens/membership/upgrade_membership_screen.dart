import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/membership_provider.dart';
import '../../models/membership_model.dart';
import '../../services/payment_service.dart';
import '../../services/paynow_service.dart';

class UpgradeMembershipScreen extends StatefulWidget {
  const UpgradeMembershipScreen({super.key});

  @override
  State<UpgradeMembershipScreen> createState() => _UpgradeMembershipScreenState();
}

class _UpgradeMembershipScreenState extends State<UpgradeMembershipScreen> {
  String _paymentMethod = 'stripe';
  bool _isLoading = false;
  Map<String, dynamic>? _upgradeQuote;

  @override
  void initState() {
    super.initState();
    _loadUpgradeQuote();
  }

  Future<void> _loadUpgradeQuote() async {
    final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);
    final membership = membershipProvider.currentMembership;

    if (membership != null) {
      setState(() => _isLoading = true);
      final quote = await membershipProvider.getUpgradeQuote(
        membershipId: membership.membershipId,
        newType: 'premium',
      );
      setState(() {
        _upgradeQuote = quote;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final membershipProvider = Provider.of<MembershipProvider>(context);
    final currentMembership = membershipProvider.currentMembership;

    if (currentMembership == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Upgrade Membership')),
        body: const Center(child: Text('No membership found')),
      );
    }

    final standardOption = MembershipOption.getAllOptions()
        .firstWhere((opt) => opt.type == 'standard');
    final premiumOption = MembershipOption.getAllOptions()
        .firstWhere((opt) => opt.type == 'premium');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade to Premium'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Compare Plans',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'See what you\'ll gain by upgrading',
                    style: TextStyle(
                      color: AppColors.grey600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Comparison Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildPlanCard(
                          option: standardOption,
                          isCurrent: true,
                          isRecommended: false,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildPlanCard(
                          option: premiumOption,
                          isCurrent: false,
                          isRecommended: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Upgrade Quote
                  if (_upgradeQuote != null && _upgradeQuote!['success']) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Upgrade Cost',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildQuoteRow(
                            'Prorated amount for this month',
                            '\$${(_upgradeQuote!['prorationAmount'] ?? 0).toStringAsFixed(2)}',
                          ),
                          const Divider(height: 24),
                          _buildQuoteRow(
                            'New monthly fee (starting next month)',
                            '\$${(_upgradeQuote!['newMonthlyFee'] ?? 0).toStringAsFixed(2)}',
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Benefits
                  const Text(
                    'Premium Benefits',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildBenefitItem(
                    Icons.spa,
                    '2 Spa Vouchers Monthly',
                    'Enjoy 2 spa sessions every month',
                  ),
                  _buildBenefitItem(
                    Icons.payments,
                    'No Deposit Required',
                    'Your \$50 deposit will be refunded',
                  ),
                  _buildBenefitItem(
                    Icons.star,
                    'Priority Booking',
                    'Get first access to popular time slots',
                  ),
                  _buildBenefitItem(
                    Icons.discount,
                    'Exclusive Discounts',
                    'Special offers on shop products',
                  ),
                  const SizedBox(height: 32),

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

                  // Upgrade Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: membershipProvider.isLoading ? null : _handleUpgrade,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD700),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: membershipProvider.isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                              ),
                            )
                          : const Text(
                              'Upgrade to Premium',
                              style: TextStyle(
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

  Widget _buildPlanCard({
    required MembershipOption option,
    required bool isCurrent,
    required bool isRecommended,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isCurrent ? AppColors.grey100 : const Color(0xFFFFF9E6),
        border: Border.all(
          color: isCurrent ? AppColors.grey300 : const Color(0xFFFFD700),
          width: isCurrent ? 1 : 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCurrent)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.grey400,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'CURRENT',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (isRecommended)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'RECOMMENDED',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              option.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${option.monthlyFee.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'per month',
              style: TextStyle(fontSize: 12),
            ),
            if (option.depositAmount != null) ...[
              const SizedBox(height: 4),
              Text(
                '+ \$${option.depositAmount!.toStringAsFixed(0)} deposit',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.grey600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            color: bold ? AppColors.primary : null,
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9E6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFFFFD700), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
          ),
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

  Future<void> _handleUpgrade() async {
    final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);
    final membership = membershipProvider.currentMembership;

    if (membership == null || _upgradeQuote == null) return;

    final prorationAmount = (_upgradeQuote!['prorationAmount'] ?? 0).toDouble();

    try {
      // Process payment based on selected method
      bool paymentSuccess = false;

      if (_paymentMethod == 'stripe') {
        // Stripe payment
        final paymentService = PaymentService();
        final result = await paymentService.processCardPayment(
          amount: prorationAmount,
          currency: 'usd',
          metadata: {
            'type': 'membership_upgrade',
            'membershipId': membership.membershipId,
            'newType': 'premium',
          },
        );
        paymentSuccess = result.success;
      } else if (_paymentMethod.startsWith('paynow_')) {
        // Paynow payment
        final paynowService = PaynowService();
        final method = _paymentMethod.replaceFirst('paynow_', '');

        final result = await paynowService.initiatePayment(
          amount: prorationAmount,
          currency: 'USD',
          paymentMethod: method,
          email: 'user@example.com', // Get from user profile
          metadata: {
            'type': 'membership_upgrade',
            'membershipId': membership.membershipId,
            'newType': 'premium',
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
        // Upgrade membership
        if (mounted) {
          final upgradeResult = await membershipProvider.upgradeMembership(
            membershipId: membership.membershipId,
            newType: 'premium',
            paymentMethod: _paymentMethod,
          );

          if (mounted) {
            if (upgradeResult['success']) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Successfully upgraded to Premium!'),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.pop(context);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(upgradeResult['message'] ?? 'Failed to upgrade membership'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          }
        }
      } else {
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
