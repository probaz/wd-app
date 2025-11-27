import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              _showComingSoonDialog(context, 'Settings');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.white,
                    child: Text(
                      user?.firstName.substring(0, 1).toUpperCase() ?? 'G',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.fullName ?? 'Guest User',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.stars,
                          color: AppColors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${user?.loyaltyPoints ?? 0} Loyalty Points',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if ((user?.qrCode ?? '').isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        _showQrDialog(context, user!.qrCode!);
                      },
                      icon: const Icon(Icons.qr_code_rounded),
                      label: const Text('Show QR Code'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Menu Items
            _MenuItem(
              icon: Icons.person_outline,
              title: 'Personal Information',
              onTap: () {
                Navigator.pushNamed(context, '/edit-profile');
              },
            ),
            _MenuItem(
              icon: Icons.card_membership,
              title: 'Membership',
              subtitle: user?.membershipType ?? 'Standard',
              onTap: () {
                Navigator.pushNamed(context, '/membership');
              },
            ),
            _MenuItem(
              icon: Icons.calendar_today,
              title: 'My Bookings',
              subtitle: 'View all your bookings',
              onTap: () {
                Navigator.pushNamed(context, '/bookings');
              },
            ),
            _MenuItem(
              icon: Icons.show_chart,
              title: 'Progress Tracking',
              subtitle: 'View your gym & spa progress',
              onTap: () {
                Navigator.pushNamed(context, '/progress-analytics');
              },
            ),
            _MenuItem(
              icon: Icons.stars,
              title: 'Loyalty Points',
              subtitle: '${user?.loyaltyPoints ?? 0} points',
              onTap: () {
                Navigator.pushNamed(context, '/loyalty');
              },
            ),
            _MenuItem(
              icon: Icons.chat_bubble_outline,
              title: 'Messages',
              subtitle: 'Chat with support',
              onTap: () {
                Navigator.pushNamed(context, '/chat');
              },
            ),
            _MenuItem(
              icon: Icons.card_giftcard,
              title: 'Refer & Earn',
              subtitle: 'Share your referral code',
              onTap: () {
                Navigator.pushNamed(context, '/referrals');
              },
            ),
            _MenuItem(
              icon: Icons.local_offer,
              title: 'Vouchers',
              subtitle: 'View and redeem vouchers',
              onTap: () {
                Navigator.pushNamed(context, '/vouchers');
              },
            ),
            _MenuItem(
              icon: Icons.history,
              title: 'Order History',
              onTap: () {
                Navigator.pushNamed(context, '/order-history');
              },
            ),
            _MenuItem(
              icon: Icons.payment,
              title: 'Payment Methods',
              onTap: () {
                Navigator.pushNamed(context, '/payment-methods');
              },
            ),
            _MenuItem(
              icon: Icons.notifications_none,
              title: 'Notifications',
              onTap: () {
                Navigator.pushNamed(context, '/notifications');
              },
            ),
            _MenuItem(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'Chat with our team',
              onTap: () {
                Navigator.pushNamed(context, '/chat');
              },
            ),
            _MenuItem(
              icon: Icons.info_outline,
              title: 'About',
              onTap: () {
                _showAboutDialog(context);
              },
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    _showLogoutDialog(context, authProvider);
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog first
              await authProvider.logout();
              if (context.mounted) {
                // Navigate to login and clear all previous routes
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
}

void _showComingSoonDialog(BuildContext context, String feature) {
  showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming Soon'),
        content: Text('$feature will be available in a future update.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
  );
}

void _showQrDialog(BuildContext context, String qrCode) {
  Uint8List? qrImageBytes;
  final sanitizedCode = qrCode.trim();
  final isDataUrl = sanitizedCode.startsWith('data:image');

  if (isDataUrl) {
    try {
      final uriData = UriData.parse(sanitizedCode);
      qrImageBytes = uriData.contentAsBytes();
    } catch (_) {
      qrImageBytes = null;
    }
  }

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Your Member QR Code'),
        content: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.grey50,
                  borderRadius: BorderRadius.circular(16),
                ),
              child: SizedBox(
                width: 200,
                height: 200,
                child: (isDataUrl && qrImageBytes != null)
                    ? Image.memory(
                        qrImageBytes,
                        fit: BoxFit.contain,
                      )
                    : QrImageView(
                        data: sanitizedCode,
                        version: QrVersions.auto,
                        size: 200,
                        gapless: false,
                      ),
              ),
            ),
              const SizedBox(height: 12),
              const Text(
                'Scan this QR code at our kiosks or reception for quick check-in.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Women\'s Den'),
        content: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Women\'s Den ERP',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text('Version 1.0.0'),
              const SizedBox(height: 16),
              const Text(
                'A comprehensive wellness platform offering gym, spa, childcare services and more.',
              ),
              const SizedBox(height: 16),
              const Text(
                '© 2025 Women\'s Den. All rights reserved.',
                style: TextStyle(fontSize: 12, color: AppColors.grey600),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
        ),
      ),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.grey400,
      ),
      onTap: onTap,
    );
  }
}
