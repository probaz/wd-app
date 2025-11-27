import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/loyalty_provider.dart';
import '../../models/loyalty_model.dart';

class RewardDetailScreen extends StatefulWidget {
  final RewardOption reward;

  const RewardDetailScreen({super.key, required this.reward});

  @override
  State<RewardDetailScreen> createState() => _RewardDetailScreenState();
}

class _RewardDetailScreenState extends State<RewardDetailScreen> {
  bool _isRedeeming = false;

  @override
  Widget build(BuildContext context) {
    final loyaltyProvider = Provider.of<LoyaltyProvider>(context);
    final availablePoints = loyaltyProvider.availablePoints;
    final canAfford = availablePoints >= widget.reward.pointsCost;
    final isAvailable = widget.reward.isAvailable && !widget.reward.isOutOfStock;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reward Details'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  const Icon(Icons.stars, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '$availablePoints',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  if (widget.reward.imageUrl != null)
                    SizedBox(
                      height: 250,
                      width: double.infinity,
                      child: Image.network(
                        widget.reward.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.grey100,
                            child: Icon(
                              _getCategoryIcon(widget.reward.category),
                              size: 80,
                              color: AppColors.grey400,
                            ),
                          );
                        },
                      ),
                    )
                  else
                    Container(
                      height: 200,
                      color: AppColors.grey100,
                      child: Center(
                        child: Icon(
                          _getCategoryIcon(widget.reward.category),
                          size: 80,
                          color: AppColors.grey400,
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Category
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.reward.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.reward.category.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Points Cost
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.primaryDark],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.stars, color: AppColors.white),
                              const SizedBox(width: 8),
                              Text(
                                '${widget.reward.pointsCost} Points',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.white,
                                ),
                              ),
                              const Spacer(),
                              if (!canAfford)
                                Text(
                                  'Need ${widget.reward.pointsCost - availablePoints} more',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.white.withOpacity(0.9),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Stock Status
                        if (widget.reward.stockLimit != null) ...[
                          Row(
                            children: [
                              Icon(
                                widget.reward.isOutOfStock
                                    ? Icons.cancel
                                    : Icons.inventory,
                                color: widget.reward.isOutOfStock
                                    ? AppColors.error
                                    : AppColors.grey600,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.reward.isOutOfStock
                                    ? 'Out of Stock'
                                    : '${widget.reward.stockRemaining} remaining',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: widget.reward.isOutOfStock
                                      ? AppColors.error
                                      : AppColors.grey700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Description
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.reward.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.grey700,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Additional Info
                        if (widget.reward.metadata != null &&
                            widget.reward.metadata!.isNotEmpty) ...[
                          const Text(
                            'Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...widget.reward.metadata!.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${entry.key}: ${entry.value}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 24),
                        ],

                        // Terms
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.grey100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 18,
                                    color: AppColors.grey600,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Terms & Conditions',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                '• Rewards cannot be exchanged for cash\n'
                                '• Points are deducted upon redemption\n'
                                '• Rewards are non-transferable\n'
                                '• Vouchers may have expiration dates',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grey600,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Redeem Button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: canAfford && isAvailable && !_isRedeeming
                      ? _handleRedeem
                      : null,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isRedeeming
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(AppColors.white),
                          ),
                        )
                      : Text(
                          widget.reward.isOutOfStock
                              ? 'Out of Stock'
                              : !canAfford
                                  ? 'Not Enough Points'
                                  : 'Redeem Now',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'discount':
        return Icons.discount;
      case 'voucher':
        return Icons.card_giftcard;
      case 'upgrade':
        return Icons.arrow_upward;
      case 'product':
        return Icons.shopping_bag;
      default:
        return Icons.stars;
    }
  }

  Future<void> _handleRedeem() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Redemption'),
        content: Text(
          'Redeem ${widget.reward.name} for ${widget.reward.pointsCost} points?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isRedeeming = true);

    final loyaltyProvider = Provider.of<LoyaltyProvider>(context, listen: false);
    final result = await loyaltyProvider.redeemReward(
      rewardId: widget.reward.rewardId,
    );

    setState(() => _isRedeeming = false);

    if (!mounted) return;

    if (result.success) {
      // Show success dialog with voucher code if available
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success),
              SizedBox(width: 8),
              Text('Success!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(result.message),
              if (result.voucherCode != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Voucher Code:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    result.voucherCode!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
              if (result.remainingPoints != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Remaining Points: ${result.remainingPoints}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context); // Go back to rewards list
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
