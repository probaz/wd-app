import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/membership_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/membership_model.dart';
import 'upgrade_membership_screen.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMembership();
    });
  }

  Future<void> _loadMembership() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);

    if (authProvider.user != null) {
      await membershipProvider.loadMembership(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final membershipProvider = Provider.of<MembershipProvider>(context);
    final membership = membershipProvider.currentMembership;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Membership'),
      ),
      body: membershipProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : membership == null
              ? _buildNoMembership()
              : RefreshIndicator(
                  onRefresh: _loadMembership,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMembershipCard(membership),
                        const SizedBox(height: 24),

                        if (membership.isDueForRenewal)
                          _buildRenewalAlert(membership),

                        if (membership.isEligibleForDepositRefund)
                          _buildDepositRefundCard(membership),

                        const SizedBox(height: 24),
                        _buildBenefitsSection(membership),
                        const SizedBox(height: 24),
                        _buildHistorySection(membershipProvider.history),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildNoMembership() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.card_membership,
              size: 80,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Active Membership',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Join The Ring to unlock exclusive benefits',
              style: TextStyle(
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to membership purchase
              },
              child: const Text('Browse Memberships'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard(Membership membership) {
    final isPremium = membership.type == 'premium';
    final gradientColors = isPremium
        ? [const Color(0xFFFFD700), const Color(0xFFFFA500)]
        : [AppColors.primary, AppColors.primaryDark];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${membership.type.toUpperCase()} MEMBER',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                if (isPremium)
                  const Icon(
                    Icons.star,
                    color: AppColors.white,
                    size: 24,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '\$${membership.monthlyFee.toStringAsFixed(0)}/month',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (membership.depositAmount != null) ...[
              const SizedBox(height: 4),
              Text(
                'Deposit: \$${membership.depositAmount!.toStringAsFixed(0)}',
                style: TextStyle(
                  color: AppColors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 24),
            _buildMembershipInfoRow(
              Icons.event,
              'Renewal Date',
              DateFormat.yMMMd().format(membership.renewalDate),
            ),
            if (membership.daysUntilRenewal > 0) ...[
              const SizedBox(height: 8),
              _buildMembershipInfoRow(
                Icons.access_time,
                'Days Until Renewal',
                '${membership.daysUntilRenewal} days',
              ),
            ],
            if (membership.consecutiveMonths > 0) ...[
              const SizedBox(height: 8),
              _buildMembershipInfoRow(
                Icons.trending_up,
                'Consecutive Months',
                '${membership.consecutiveMonths} months',
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                if (membership.type == 'standard') ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const UpgradeMembershipScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: gradientColors[0],
                      ),
                      child: const Text('Upgrade to Premium'),
                    ),
                  ),
                ],
                if (membership.type == 'premium') ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showDowngradeDialog(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.white,
                        side: const BorderSide(color: AppColors.white),
                      ),
                      child: const Text('Downgrade'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.white.withOpacity(0.9), size: 16),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: AppColors.white.withOpacity(0.9),
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildRenewalAlert(Membership membership) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        border: Border.all(color: AppColors.warning),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Renewal Due Soon',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your membership renews on ${DateFormat.yMMMd().format(membership.renewalDate)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepositRefundCard(Membership membership) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        border: Border.all(color: AppColors.success),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.stars, color: AppColors.success),
              SizedBox(width: 8),
              Text(
                'Deposit Refund Available!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ve maintained your membership for ${membership.consecutiveMonths} consecutive months. You\'re eligible for a deposit refund of \$${membership.depositAmount!.toStringAsFixed(0)}.',
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _requestDepositRefund(membership),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
            ),
            child: const Text('Request Refund'),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsSection(Membership membership) {
    final benefits = membership.type == 'premium'
        ? [
            'Full gym access',
            'All classes included',
            'Circuit training',
            '2 spa vouchers per month',
            'No deposit required',
            'Priority booking',
          ]
        : [
            'Full gym access',
            'All classes included',
            'Circuit training',
            'Daily childcare voucher',
            '\$50 refundable deposit',
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Benefits',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.grey100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: benefits.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        benefits[index],
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.grey800,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHistorySection(List<MembershipHistory> history) {
    if (history.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Membership History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.grey100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = history[index];
              return ListTile(
                leading: Icon(
                  _getHistoryIcon(item.action),
                  color: AppColors.primary,
                ),
                title: Text(_getHistoryTitle(item.action)),
                subtitle: Text(DateFormat.yMMMd().format(item.date)),
                trailing: item.amount != null
                    ? Text(
                        '\$${item.amount!.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _getHistoryIcon(String action) {
    switch (action) {
      case 'created':
        return Icons.add_circle;
      case 'renewed':
        return Icons.refresh;
      case 'upgraded':
        return Icons.arrow_upward;
      case 'downgraded':
        return Icons.arrow_downward;
      case 'suspended':
        return Icons.pause;
      case 'reactivated':
        return Icons.play_arrow;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getHistoryTitle(String action) {
    switch (action) {
      case 'created':
        return 'Membership Created';
      case 'renewed':
        return 'Membership Renewed';
      case 'upgraded':
        return 'Upgraded to Premium';
      case 'downgraded':
        return 'Downgraded to Standard';
      case 'suspended':
        return 'Membership Suspended';
      case 'reactivated':
        return 'Membership Reactivated';
      case 'cancelled':
        return 'Membership Cancelled';
      default:
        return action;
    }
  }

  Future<void> _showDowngradeDialog() async {
    final membership = Provider.of<MembershipProvider>(context, listen: false).currentMembership;
    if (membership == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Downgrade Membership'),
        content: const Text(
          'Are you sure you want to downgrade to Standard membership? This change will take effect at the end of your current billing period.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Downgrade'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);
      final result = await membershipProvider.downgradeMembership(
        membershipId: membership.membershipId,
        newType: 'standard',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Membership downgraded'),
            backgroundColor: result['success'] ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _requestDepositRefund(Membership membership) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Deposit Refund'),
        content: Text(
          'Request a refund of your \$${membership.depositAmount!.toStringAsFixed(0)} deposit? This will be processed within 5-7 business days.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Request Refund'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);
      final result = await membershipProvider.requestDepositRefund(membership.membershipId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Refund request submitted'),
            backgroundColor: result['success'] ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }
}
