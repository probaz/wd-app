import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/loyalty_provider.dart';
import '../../models/loyalty_model.dart';
import 'reward_detail_screen.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  String _selectedCategory = 'all';

  final List<Map<String, dynamic>> _categories = [
    {'value': 'all', 'label': 'All Rewards', 'icon': Icons.stars},
    {'value': 'discount', 'label': 'Discounts', 'icon': Icons.discount},
    {'value': 'voucher', 'label': 'Vouchers', 'icon': Icons.card_giftcard},
    {'value': 'upgrade', 'label': 'Upgrades', 'icon': Icons.arrow_upward},
    {'value': 'product', 'label': 'Products', 'icon': Icons.shopping_bag},
  ];

  @override
  Widget build(BuildContext context) {
    final loyaltyProvider = Provider.of<LoyaltyProvider>(context);
    final availablePoints = loyaltyProvider.availablePoints;

    final filteredRewards = _selectedCategory == 'all'
        ? loyaltyProvider.rewards
        : loyaltyProvider.getRewardsByCategory(_selectedCategory);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Redeem Rewards'),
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
          // Category Filter
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category['value'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Row(
                      children: [
                        Icon(
                          category['icon'],
                          size: 16,
                          color: isSelected ? AppColors.white : AppColors.grey700,
                        ),
                        const SizedBox(width: 4),
                        Text(category['label']),
                      ],
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category['value'];
                      });
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.white : AppColors.grey700,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // Rewards List
          Expanded(
            child: filteredRewards.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.card_giftcard,
                          size: 64,
                          color: AppColors.grey400,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No rewards available',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loyaltyProvider.refresh,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredRewards.length,
                      itemBuilder: (context, index) {
                        final reward = filteredRewards[index];
                        return _buildRewardCard(reward, availablePoints);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardCard(RewardOption reward, int availablePoints) {
    final canAfford = availablePoints >= reward.pointsCost;
    final isAvailable = reward.isAvailable && !reward.isOutOfStock;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: canAfford && isAvailable
              ? AppColors.primary.withOpacity(0.3)
              : AppColors.grey300,
        ),
      ),
      child: InkWell(
        onTap: isAvailable
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RewardDetailScreen(reward: reward),
                  ),
                );
              }
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Image or Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: reward.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          reward.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              _getCategoryIcon(reward.category),
                              size: 40,
                              color: AppColors.grey400,
                            );
                          },
                        ),
                      )
                    : Icon(
                        _getCategoryIcon(reward.category),
                        size: 40,
                        color: AppColors.grey400,
                      ),
              ),
              const SizedBox(width: 16),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reward.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (reward.isLimitedStock && !reward.isOutOfStock)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Only ${reward.stockRemaining} left',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reward.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.grey600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.stars,
                          size: 16,
                          color: canAfford && isAvailable
                              ? AppColors.primary
                              : AppColors.grey400,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${reward.pointsCost} points',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: canAfford && isAvailable
                                ? AppColors.primary
                                : AppColors.grey400,
                          ),
                        ),
                        const Spacer(),
                        if (reward.isOutOfStock)
                          const Text(
                            'Out of Stock',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else if (!canAfford)
                          Text(
                            'Need ${reward.pointsCost - availablePoints} more',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grey500,
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Redeem',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
}
