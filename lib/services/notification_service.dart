import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

// Top-level function for background message handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print('Background message received: ${message.messageId}');
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Initialize notifications
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Request permission
      await _requestPermission();

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Setup message handlers
      _setupMessageHandlers();

      // Get FCM token
      await _getFCMToken();

      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing notifications: $e');
      }
    }
  }

  // Request notification permissions
  Future<void> _requestPermission() async {
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      announcement: false,
      carPlay: false,
      criticalAlert: false,
    );

    if (kDebugMode) {
      print('Notification permission: ${settings.authorizationStatus}');
    }
  }

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      'womens_den_channel',
      'Women\'s Den Notifications',
      description: 'Notifications for bookings, classes, and spa appointments',
      importance: Importance.high,
      playSound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  // Setup message handlers
  void _setupMessageHandlers() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Handle when user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check for initial message (app opened from terminated state)
    _firebaseMessaging.getInitialMessage().then((message) {
      if (message != null) {
        _handleNotificationTap(message);
      }
    });
  }

  // Handle foreground messages
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (kDebugMode) {
      print('Foreground message received: ${message.messageId}');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
    }

    // Show local notification
    await _showLocalNotification(message);
  }

  // Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'womens_den_channel',
      'Women\'s Den Notifications',
      channelDescription: 'Notifications for bookings, classes, and spa appointments',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: message.data.toString(),
    );
  }

  // Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    if (kDebugMode) {
      print('Notification tapped: ${message.messageId}');
      print('Data: ${message.data}');
    }

    // Navigate based on notification type
    final notificationType = message.data['type'] as String?;
    final itemId = message.data['id'] as String?;

    // TODO: Implement navigation based on notification type
    // This requires access to Navigator context which should be passed
    // through a global key or navigation service
    // Example:
    // if (notificationType == 'pt_booking') {
    //   navigatorKey.currentState?.pushNamed('/pt-bookings');
    // } else if (notificationType == 'referral') {
    //   navigatorKey.currentState?.pushNamed('/referrals');
    // } else if (notificationType == 'booking') {
    //   navigatorKey.currentState?.pushNamed('/bookings');
    // } else if (notificationType == 'class') {
    //   navigatorKey.currentState?.pushNamed('/gym');
    // }
  }

  // Handle local notification tap
  void _onNotificationTapped(NotificationResponse response) {
    if (kDebugMode) {
      print('Local notification tapped: ${response.payload}');
    }
  }

  // Get FCM token
  Future<String?> _getFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      if (kDebugMode) {
        print('FCM Token: $token');
      }
      return token;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting FCM token: $e');
      }
      return null;
    }
  }

  // Get current FCM token (public method)
  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      // Silently fail on iOS simulator or devices without APNS
      return null;
    }
  }

  // Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      if (kDebugMode) {
        print('Subscribed to topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error subscribing to topic: $e');
      }
    }
  }

  // Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      if (kDebugMode) {
        print('Unsubscribed from topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error unsubscribing from topic: $e');
      }
    }
  }

  // Show a test notification
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'womens_den_channel',
      'Women\'s Den Notifications',
      channelDescription: 'Notifications for bookings, classes, and spa appointments',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      0,
      'Test Notification',
      'This is a test notification from Women\'s Den',
      details,
    );
  }

  // Send FCM token to backend
  Future<void> sendTokenToBackend(String token) async {
    // TODO: Implement API call to send token to backend
    // Example:
    // await ApiService().post('/users/fcm-token', data: {'token': token});
    if (kDebugMode) {
      print('Sending token to backend: $token');
    }
  }

  // Delete FCM token (for logout)
  Future<void> deleteToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      if (kDebugMode) {
        print('FCM token deleted');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting FCM token: $e');
      }
    }
  }

  // ==================== PT BOOKING NOTIFICATIONS ====================

  /// Schedule PT session reminder notification
  /// Reminds user 1 hour before their PT session
  Future<void> schedulePTSessionReminder({
    required int notificationId,
    required String title,
    required String body,
    required DateTime sessionTime,
  }) async {
    final reminderTime = sessionTime.subtract(const Duration(hours: 1));

    const androidDetails = AndroidNotificationDetails(
      'pt_bookings_channel',
      'PT Session Reminders',
      channelDescription: 'Reminders for upcoming personal training sessions',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Note: This requires flutter_local_notifications with scheduling support
    // You may need to add timezone package and configure accordingly
    if (kDebugMode) {
      print('PT session reminder scheduled for: $reminderTime');
      print('Title: $title, Body: $body');
    }

    // For now, show immediate notification in debug mode
    if (kDebugMode && reminderTime.isBefore(DateTime.now())) {
      await _localNotifications.show(
        notificationId,
        title,
        body,
        details,
      );
    }
  }

  /// Show PT session check-in reminder
  Future<void> showPTCheckInReminder({
    required String trainerName,
    required String time,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'pt_bookings_channel',
      'PT Session Reminders',
      channelDescription: 'Reminders for upcoming personal training sessions',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'PT Session Starting Soon!',
      'Your session with $trainerName starts at $time. Don\'t forget to check in!',
      details,
    );
  }

  /// Show PT session completion notification with loyalty points
  Future<void> showPTCompletionNotification({
    required int loyaltyPoints,
    required String trainerName,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'pt_rewards_channel',
      'PT Rewards',
      channelDescription: 'Notifications for PT session rewards and achievements',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Session Complete! 🎉',
      'Great job! You earned $loyaltyPoints loyalty points from your session with $trainerName.',
      details,
    );
  }

  // ==================== REFERRAL NOTIFICATIONS ====================

  /// Show referral code generated notification
  Future<void> showReferralCodeGenerated({
    required String referralCode,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'referral_channel',
      'Referral Rewards',
      channelDescription: 'Notifications for referral rewards and bonuses',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Your Referral Code is Ready! 🎁',
      'Share your code $referralCode with friends and earn rewards!',
      details,
    );
  }

  /// Show referral conversion notification
  Future<void> showReferralConversionNotification({
    required String refereeName,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'referral_channel',
      'Referral Rewards',
      channelDescription: 'Notifications for referral rewards and bonuses',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'New Referral! 🎊',
      '$refereeName just joined using your referral code!',
      details,
    );
  }

  /// Show referral reward earned notification
  Future<void> showReferralRewardNotification({
    required String rewardType,
    required String rewardValue,
    required String refereeName,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'referral_channel',
      'Referral Rewards',
      channelDescription: 'Notifications for referral rewards and bonuses',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    String rewardMessage;
    if (rewardType == 'points') {
      rewardMessage = 'You earned $rewardValue loyalty points';
    } else if (rewardType == 'voucher') {
      rewardMessage = 'You received a $rewardValue voucher';
    } else if (rewardType == 'discount') {
      rewardMessage = 'You unlocked a $rewardValue discount';
    } else if (rewardType == 'cash') {
      rewardMessage = 'You earned \$$rewardValue cash reward';
    } else {
      rewardMessage = 'You earned a reward';
    }

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Referral Reward Unlocked! 💰',
      '$rewardMessage for referring $refereeName!',
      details,
    );
  }

  /// Show referral milestone notification
  Future<void> showReferralMilestoneNotification({
    required int totalReferrals,
    required String milestone,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'referral_channel',
      'Referral Rewards',
      channelDescription: 'Notifications for referral rewards and bonuses',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Milestone Achieved! 🏆',
      'Congratulations! You\'ve referred $totalReferrals friends. $milestone',
      details,
    );
  }

  // ==================== NOTIFICATION CHANNELS ====================

  /// Create all notification channels (Android)
  Future<void> createNotificationChannels() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    // PT Bookings Channel
    const ptBookingsChannel = AndroidNotificationChannel(
      'pt_bookings_channel',
      'PT Session Reminders',
      description: 'Reminders for upcoming personal training sessions',
      importance: Importance.high,
      playSound: true,
    );

    // PT Rewards Channel
    const ptRewardsChannel = AndroidNotificationChannel(
      'pt_rewards_channel',
      'PT Rewards',
      description: 'Notifications for PT session rewards and achievements',
      importance: Importance.high,
      playSound: true,
    );

    // Referral Channel
    const referralChannel = AndroidNotificationChannel(
      'referral_channel',
      'Referral Rewards',
      description: 'Notifications for referral rewards and bonuses',
      importance: Importance.high,
      playSound: true,
    );

    await androidPlugin.createNotificationChannel(ptBookingsChannel);
    await androidPlugin.createNotificationChannel(ptRewardsChannel);
    await androidPlugin.createNotificationChannel(referralChannel);

    if (kDebugMode) {
      print('All notification channels created');
    }
  }
}
