import '../config/env_config.dart';

class ApiConstants {
  // Base URL - configured from environment
  static String get baseUrl => EnvConfig.apiBaseUrl;

  // Socket URL for real-time features
  static String get socketUrl => EnvConfig.socketUrl;

  // Timeout durations
  static Duration get connectionTimeout => Duration(seconds: EnvConfig.apiTimeout);
  static Duration get receiveTimeout => Duration(seconds: EnvConfig.apiTimeout);

  // Auth Endpoints
  static const String login = '/customers/login';
  static const String register = '/customers/register';
  static const String me = '/customers/me';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';

  // Gym Endpoints
  static const String circuitQueueJoin = '/gym/circuit-queue/join';
  static const String circuitQueueStatus = '/gym/circuit-queue/status';
  static const String circuitQueueLeave = '/gym/circuit-queue/leave';
  static const String gymClasses = '/gym/classes';
  static const String bookClass = '/gym/classes/book';
  static const String myGymBookings = '/gym/classes/my-bookings';
  static const String workoutHistory = '/gym/workout-history';
  static const String startWorkout = '/gym/workout-sessions/start';

  // Spa Endpoints
  static const String treatments = '/spa-treatments/treatments';
  static const String therapists = '/spa/therapists';
  static const String spaAvailability = '/spa/availability';
  static const String spaBookings = '/spa/bookings';
  static const String mySpaBookings = '/spa/bookings/my-bookings';

  // Childcare Endpoints
  static const String children = '/childcare/children';
  static const String childcareAvailability = '/childcare/availability';
  static const String childcareBookings = '/childcare/bookings';
  static const String myChildcareBookings = '/childcare/bookings/my-bookings';

  // Shop Endpoints (using inventory)
  static const String products = '/inventory/items';
  static const String featuredProducts = '/inventory/items'; // Can filter by featured flag if needed
  static const String productSearch = '/inventory/items'; // Use query params for search
  static const String orders = '/orders';
  static const String myOrders = '/orders/my-orders';
  static const String wishlist = '/wishlist';
  static const String validateVoucher = '/vouchers/validate';

  // Payment Endpoints (Paynow)
  static const String paynowInitiate = '/payments/paynow/initiate';
  static const String paynowPoll = '/payments/paynow/poll';
  static const String paymentStatus = '/payments/status';

  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> authHeaders(String token) => {
    ...headers,
    'Authorization': 'Bearer $token',
  };
}
