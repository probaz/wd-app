import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/loyalty_provider.dart';

class RedemptionHistoryScreen extends StatefulWidget {
  const RedemptionHistoryScreen({super.key});

  @override
  State<RedemptionHistoryScreen> createState() => _RedemptionHistoryScreenState();
}

class _RedemptionHistoryScreenState extends State<RedemptionHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final loyaltyProvider = Provider.of<LoyaltyProvider>(context);
    final redemptions = loyaltyProvider.redemptions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Redemption History'),
      ),
      body: redemptions.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: AppColors.grey400,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No redemptions yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.grey600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Redeem rewards to see them here',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: loyaltyProvider.refresh,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: redemptions.length,
                itemBuilder: (context, index) {
                  final redemption = redemptions[index];
                  return _buildRedemptionCard(redemption);
                },
              ),
            ),
    );
  }

  Widget _buildRedemptionCard(Map<String, dynamic> redemption) {
    final rewardName = redemption['rewardName'] ?? 'Unknown Reward';
    final pointsRedeemed = redemption['pointsRedeemed'] ?? 0;
    final redeemedAt = redemption['redeemedAt'] != null
        ? DateTime.parse(redemption['redeemedAt'])
        : DateTime.now();
    final status = redemption['status'] ?? 'completed';
    final voucherCode = redemption['voucherCode'];
    final expiresAt = redemption['expiresAt'] != null
        ? DateTime.parse(redemption['expiresAt'])
        : null;

    final isExpired = expiresAt != null && DateTime.now().isAfter(expiresAt);
    final isExpiringSoon = expiresAt != null &&
        !isExpired &&
        expiresAt.difference(DateTime.now()).inDays <= 7;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isExpired
              ? AppColors.error.withOpacity(0.3)
              : isExpiringSoon
                  ? AppColors.warning.withOpacity(0.3)
                  : AppColors.grey300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    rewardName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Points
            Row(
              children: [
                const Icon(Icons.stars, size: 16, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  '$pointsRedeemed points',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 16, color: AppColors.grey500),
                const SizedBox(width: 4),
                Text(
                  DateFormat.yMMMd().format(redeemedAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),

            // Voucher Code
            if (voucherCode != null) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Voucher Code',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          voucherCode,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      // TODO: Copy to clipboard
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Code copied to clipboard'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],

            // Expiry
            if (expiresAt != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isExpired
                      ? AppColors.error.withOpacity(0.1)
                      : isExpiringSoon
                          ? AppColors.warning.withOpacity(0.1)
                          : AppColors.grey100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      isExpired ? Icons.error : Icons.schedule,
                      size: 16,
                      color: isExpired
                          ? AppColors.error
                          : isExpiringSoon
                              ? AppColors.warning
                              : AppColors.grey600,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isExpired
                          ? 'Expired on ${DateFormat.yMMMd().format(expiresAt)}'
                          : 'Expires on ${DateFormat.yMMMd().format(expiresAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isExpired
                            ? AppColors.error
                            : isExpiringSoon
                                ? AppColors.warning
                                : AppColors.grey600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'active':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'expired':
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.grey500;
    }
  }
}
