/// Environment configuration for the Women's Den mobile app
///
/// Update these values based on your deployment environment:
/// - For local development: use your computer's local IP (e.g., http://192.168.1.100:5000)
/// - For production: use your production API URL
class EnvConfig {
  // Environment type
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  // API Configuration
  // Production backend hosted on Render
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://wd-enov.onrender.com/api/v1',
  );

  // Socket.IO Configuration (for real-time chat)
  // Use the same base URL without /api/v1
  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: 'https://wd-enov.onrender.com',
  );

  // Timeout configurations
  static const int apiTimeout = 30; // seconds
  static const int socketTimeout = 10; // seconds

  // Feature flags
  static const bool enableBiometricAuth = true;
  static const bool enablePushNotifications = true;
  static const bool enableCaching = true;
  static const bool enableAnalytics = false;

  // Cache durations (in minutes)
  static const int productsCacheDuration = 30;
  static const int classesCacheDuration = 15;
  static const int treatmentsCacheDuration = 60;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Helper methods
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  static bool get isStaging => environment == 'staging';

  // Get full endpoint URL
  static String getEndpoint(String path) {
    // Remove leading slash if present
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$apiBaseUrl/$cleanPath';
  }

  // Development helper: Print configuration
  static void printConfig() {
    if (isDevelopment) {
      print('=== Environment Configuration ===');
      print('Environment: $environment');
      print('API Base URL: $apiBaseUrl');
      print('Socket URL: $socketUrl');
      print('API Timeout: ${apiTimeout}s');
      print('Biometric Auth: $enableBiometricAuth');
      print('Push Notifications: $enablePushNotifications');
      print('Caching: $enableCaching');
      print('================================');
    }
  }
}
