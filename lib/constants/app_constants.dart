class AppConstants {
  // App Info
  static const String appName = "Women's Den";
  static const String appTagline = "Your Wellness Companion";

  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String onboardingCompleteKey = 'onboarding_complete';

  // Service Categories
  static const String serviceGym = 'gym';
  static const String serviceSpa = 'spa';
  static const String serviceChildcare = 'childcare';
  static const String serviceShop = 'shop';

  // Product Categories
  static const List<String> productCategories = [
    'All',
    'Apparel',
    'Supplements',
    'Equipment',
    'Accessories',
    'Beauty',
    'Wellness',
  ];

  // Treatment Categories
  static const List<String> treatmentCategories = [
    'All',
    'Massage',
    'Facial',
    'Body Treatment',
    'Nail Care',
    'Hair Care',
  ];

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Pagination
  static const int pageSize = 20;

  // Image Placeholders
  static const String placeholderImage = 'https://via.placeholder.com/400';

  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';
}
