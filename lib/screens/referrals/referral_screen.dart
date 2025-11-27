import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/app_theme.dart';
import '../../providers/referral_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/referral_model.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final referralProvider = Provider.of<ReferralProvider>(context, listen: false);

    if (authProvider.user != null) {
      await referralProvider.loadAllData(authProvider.user!.id);

      // Generate code if doesn't exist
      if (referralProvider.stats?.referralCode == null) {
        await referralProvider.generateCode(authProvider.user!.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReferralProvider>(context);
    final stats = provider.stats;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Refer & Earn'),
      ),
      body: provider.isLoading && stats == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Referral Code Card
                    if (stats?.referralCode != null)
                      _buildReferralCodeCard(stats!.referralCode!),

                    const SizedBox(height: 24),

                    // Stats Overview
                    _buildStatsOverview(stats),

                    const SizedBox(height: 24),

                    // Rewards Breakdown
                    if (stats != null && stats.totalReferrals > 0) ...[
                      const Text(
                        'Rewards Earned',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildRewardsBreakdown(stats.rewardBreakdown),
                      const SizedBox(height: 24),
                    ],

                    // Referral History
                    const Text(
                      'Your Referrals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (provider.myReferrals.isEmpty)
                      _buildEmptyState()
                    else
                      ...provider.myReferrals.map((referral) {
                        return _buildReferralCard(referral);
                      }),

                    // Referred By
                    if (provider.referredBy != null) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'You Were Referred By',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildReferredByCard(provider.referredBy!),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildReferralCodeCard(String code) {
    return Card(
      elevation: 4,
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.card_giftcard,
              size: 48,
              color: Colors.white,
            ),
            const SizedBox(height: 16),
            const Text(
              'Your Referral Code',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                code,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // QR Code
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: QrImageView(
                data: code,
                version: QrVersions.auto,
                size: 150,
              ),
            ),
            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _copyCode(code),
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copy'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _shareCode(code),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text('Share'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsOverview(ReferralStats? stats) {
    if (stats == null) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Referrals',
            stats.totalReferrals.toString(),
            Icons.people,
            AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Completed',
            stats.completedReferrals.toString(),
            Icons.check_circle,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Pending',
            stats.pendingReferrals.toString(),
            Icons.pending,
            AppColors.gold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardsBreakdown(RewardBreakdown breakdown) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (breakdown.points > 0)
              _buildRewardRow(
                Icons.stars,
                'Loyalty Points',
                '${breakdown.points}',
                AppColors.gold,
              ),
            if (breakdown.vouchers > 0) ...[
              if (breakdown.points > 0) const Divider(height: 24),
              _buildRewardRow(
                Icons.card_giftcard,
                'Vouchers',
                '${breakdown.vouchers}',
                AppColors.primary,
              ),
            ],
            if (breakdown.discounts > 0) ...[
              if (breakdown.points > 0 || breakdown.vouchers > 0)
                const Divider(height: 24),
              _buildRewardRow(
                Icons.local_offer,
                'Discounts',
                '${breakdown.discounts}',
                Colors.purple,
              ),
            ],
            if (breakdown.cash > 0) ...[
              if (breakdown.points > 0 ||
                  breakdown.vouchers > 0 ||
                  breakdown.discounts > 0)
                const Divider(height: 24),
              _buildRewardRow(
                Icons.attach_money,
                'Cash Rewards',
                '\$${breakdown.cash.toStringAsFixed(2)}',
                Colors.green,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRewardRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildReferralCard(Referral referral) {
    Color statusColor = AppColors.grey600;
    if (referral.status == 'rewarded' || referral.status == 'completed') {
      statusColor = Colors.green;
    } else if (referral.status == 'expired') {
      statusColor = Colors.red;
    } else if (referral.status == 'pending') {
      statusColor = AppColors.gold;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        referral.refereeName ?? 'New User',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (referral.refereeEmail != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          referral.refereeEmail!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    referral.statusDisplay,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            // Reward Info
            if (referral.referrerReward != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.card_giftcard, color: AppColors.gold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Reward: ${referral.referrerReward!.rewardDescription}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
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

  Widget _buildReferredByCard(Referral referral) {
    return Card(
      color: AppColors.primary.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Referred by',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Code: ${referral.referralCode}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Your Reward
            if (referral.refereeReward != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.card_giftcard, color: AppColors.gold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Your Reward: ${referral.refereeReward!.rewardDescription}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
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

  Widget _buildEmptyState() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: AppColors.grey400,
            ),
            SizedBox(height: 16),
            Text(
              'No Referrals Yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Share your referral code with friends to earn rewards!',
              style: TextStyle(
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Referral code copied to clipboard!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _shareCode(String code) {
    Share.share(
      'Join Women\'s Den using my referral code $code and get exclusive rewards! '
      'Download the app and start your fitness journey today.',
      subject: 'Join Women\'s Den',
    );
  }
}
