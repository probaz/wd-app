import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();

  // Callback to initialize chat after successful login
  Function(String userId, String userName)? onLoginSuccess;

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  // Login
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(email, password);

    _isLoading = false;

    if (result['success']) {
      _user = result['user'];

      // Send FCM token to backend after successful login
      try {
        final fcmToken = await _notificationService.getToken();
        if (fcmToken != null) {
          await _notificationService.sendTokenToBackend(fcmToken);
        }
      } catch (e) {
        // Silently ignore FCM token errors on login - notifications are optional
        // This is expected on iOS simulator or devices without APNS setup
      }

      // Initialize chat with user info
      if (onLoginSuccess != null && _user != null) {
        final userName = '${_user!.firstName} ${_user!.lastName}';
        onLoginSuccess!(_user!.id, userName);
      }

      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Register
  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );

    _isLoading = false;

    if (result['success']) {
      _user = result['user'];

      // Initialize chat with user info after registration
      if (onLoginSuccess != null && _user != null) {
        final userName = '${_user!.firstName} ${_user!.lastName}';
        onLoginSuccess!(_user!.id, userName);
      }

      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Get Current User
  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();

    final user = await _authService.getCurrentUser();

    _isLoading = false;
    _user = user;

    // Save user ID if loaded successfully
    if (user != null && user.id.isNotEmpty) {
      await _authService.saveUserId(user.id);
    }

    notifyListeners();
  }

  // Logout
  Future<void> logout() async {
    // Delete FCM token before logout
    try {
      await _notificationService.deleteToken();
    } catch (e) {
      // Silently ignore FCM token deletion errors on logout
    }

    await _authService.logout();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Check if logged in
  Future<bool> checkAuth() async {
    final isLoggedIn = await _authService.isLoggedIn();
    if (isLoggedIn) {
      await loadUser();

      // Initialize chat if user is already logged in
      if (onLoginSuccess != null && _user != null) {
        final userName = '${_user!.firstName} ${_user!.lastName}';
        onLoginSuccess!(_user!.id, userName);
      }
    }
    return isLoggedIn;
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
