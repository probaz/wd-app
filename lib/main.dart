import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'config/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/gym_provider.dart';
import 'providers/spa_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/childcare_provider.dart';
import 'providers/pt_booking_provider.dart';
import 'providers/referral_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/membership_provider.dart';
import 'providers/loyalty_provider.dart';
import 'providers/voucher_provider.dart';
import 'providers/progress_photo_provider.dart';
import 'providers/notifications_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_screen.dart';
import 'screens/gym/gym_screen.dart';
import 'screens/gym/trainers_screen.dart';
import 'screens/gym/pt_bookings_screen.dart';
import 'screens/spa/spa_screen.dart';
import 'screens/childcare/childcare_screen.dart';
import 'screens/shop/shop_screen.dart';
import 'screens/shop/cart_screen.dart';
import 'screens/shop/order_history_screen.dart';
import 'screens/referrals/referral_screen.dart';
import 'screens/chat/conversations_screen.dart';
import 'screens/vouchers/vouchers_screen.dart';
import 'screens/loyalty/loyalty_screen.dart';
import 'screens/common/qr_scanner_screen.dart';
import 'screens/services/services_screen.dart';
import 'screens/bookings/check_in_screen.dart';
import 'screens/bookings/bookings_screen.dart';
import 'screens/membership/membership_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/payment_methods_screen.dart';
import 'screens/progress/progress_analytics_screen.dart';
import 'screens/progress/progress_gallery_screen.dart';
import 'screens/progress/upload_gym_progress_screen.dart';
import 'screens/progress/upload_spa_progress_screen.dart';
import 'screens/payments/payment_history_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'services/cache_service.dart';
import 'services/notification_service.dart';
import 'config/env_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize cache service
  await CacheService().init();

  // Initialize notifications
  await NotificationService().initialize();

  // Print environment configuration in development
  EnvConfig.printConfig();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth provider must be first
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        // Chat provider
        ChangeNotifierProvider(create: (_) => ChatProvider()),

        // Other providers
        ChangeNotifierProvider(create: (_) => GymProvider()),
        ChangeNotifierProvider(create: (_) => SpaProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
        ChangeNotifierProvider(create: (_) => ChildcareProvider()),
        ChangeNotifierProvider(create: (_) => PTBookingProvider()),
        ChangeNotifierProvider(create: (_) => ReferralProvider()),
        ChangeNotifierProvider(create: (_) => MembershipProvider()),
        ChangeNotifierProvider(create: (_) => LoyaltyProvider()),
        ChangeNotifierProvider(create: (_) => VoucherProvider()),
        ChangeNotifierProvider(create: (_) => ProgressPhotoProvider()),
        ChangeNotifierProxyProvider<AuthProvider, NotificationsProvider>(
          create: (_) => NotificationsProvider(),
          update: (_, authProvider, notificationsProvider) {
            notificationsProvider ??= NotificationsProvider();
            if (authProvider.isAuthenticated) {
              notificationsProvider.initialize();
            } else {
              notificationsProvider.reset();
            }
            return notificationsProvider;
          },
        ),

        // ProxyProvider to connect auth to chat and vouchers
        ProxyProvider3<AuthProvider, ChatProvider, VoucherProvider, void>(
          update: (context, authProvider, chatProvider, voucherProvider, _) {
            // Connect auth provider's onLoginSuccess to chat and voucher initialization
            authProvider.onLoginSuccess = (userId, userName) async {
              await chatProvider.initialize(userId, userName);
              voucherProvider.initialize(userId);
            };

            // Disconnect chat and clear vouchers on logout
            if (!authProvider.isAuthenticated) {
              chatProvider.disconnect();
              voucherProvider.clear();
            }

            return;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Women\'s Den',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthChecker(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/main': (context) => const MainScreen(),
          '/gym': (context) => const GymScreen(),
          '/spa': (context) => const SpaScreen(),
          '/childcare': (context) => const ChildcareScreen(),
          '/shop': (context) => const ShopScreen(),
          '/cart': (context) => const CartScreen(),
          '/trainers': (context) => const TrainersScreen(),
          '/pt-bookings': (context) => const PTBookingsScreen(),
          '/referrals': (context) => const ReferralScreen(),
          '/chat': (context) => const ConversationsScreen(),
          '/vouchers': (context) => const VouchersScreen(),
          '/loyalty': (context) => const LoyaltyScreen(),
          '/services': (context) => const ServicesScreen(),
          '/bookings': (context) => const BookingsScreen(),
          '/membership': (context) => const MembershipScreen(),
          '/check-in': (context) => const CheckInScreen(),
          '/edit-profile': (context) => const EditProfileScreen(),
          '/order-history': (context) => const OrderHistoryScreen(),
          '/payment-methods': (context) => const PaymentMethodsScreen(),
          '/progress-analytics': (context) => const ProgressAnalyticsScreen(),
          '/progress-gallery': (context) => const ProgressGalleryScreen(),
          '/upload-gym-progress': (context) => const UploadGymProgressScreen(),
          '/upload-spa-progress': (context) => const UploadSpaProgressScreen(),
          '/payment-history': (context) => const PaymentHistoryScreen(),
          '/notifications': (context) => const NotificationsScreen(),
          '/qr-scanner': (context) => QRScannerScreen(
                title: 'Scan QR Code',
                subtitle: 'Scan a QR code for check-in',
                onScanSuccess: (scannedCode) {
                  Navigator.pop(context);
                  // Handle scanned code - could be used for check-in
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Scanned: $scannedCode'),
                      backgroundColor: AppTheme.lightTheme.primaryColor,
                    ),
                  );
                },
              ),
        },
      ),
    );
  }
}

class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = await authProvider.checkAuth();

    if (mounted) {
      if (isLoggedIn) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Women\'s Den',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your Wellness Companion',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
