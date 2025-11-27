import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('=== Login Attempt ===');
      print('Email: $email');
      print('API URL: ${ApiConstants.baseUrl}${ApiConstants.login}');

      final response = await _apiService.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      print('Login response status: ${response.statusCode}');
      print('Login response data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['token'] ?? data['accessToken'];
        final userData = data['customer'] ?? data['user'] ?? {};
        final user = User.fromJson(userData);

        if (token != null) {
          await _apiService.saveToken(token);
        }

        // Save user ID for API calls
        if (user.id.isNotEmpty) {
          await _apiService.saveUserId(user.id);
        }

        print('Login successful!');
        return {
          'success': true,
          'user': user,
          'token': token,
        };
      } else {
        print('Login failed with status: ${response.statusCode}');
        return {
          'success': false,
          'message': 'Login failed',
        };
      }
    } on DioException catch (e) {
      print('=== DioException during login ===');
      print('Error type: ${e.type}');
      print('Error message: ${e.message}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');

      String errorMessage = 'An error occurred';

      // Handle different error types
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        errorMessage = 'Connection timeout. Please check your internet connection.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Cannot connect to server. Please check if the backend is running and your network connection.';
      } else if (e.response?.data != null) {
        errorMessage = e.response?.data['error'] ??
                      e.response?.data['message'] ??
                      'An error occurred';
      }

      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e, stackTrace) {
      print('=== Unexpected error during login ===');
      print('Error: $e');
      print('Stack trace: $stackTrace');

      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.register,
        data: {
          'email': email,
          'password': password,
          'firstName': firstName,
          'lastName': lastName,
          'phone': phone,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final token = data['token'] ?? data['accessToken'];
        final userData = data['customer'] ?? data['user'] ?? {};
        final user = User.fromJson(userData);

        if (token != null) {
          await _apiService.saveToken(token);
        }

        // Save user ID for API calls
        if (user.id.isNotEmpty) {
          await _apiService.saveUserId(user.id);
        }

        return {
          'success': true,
          'user': user,
          'token': token,
        };
      } else {
        return {
          'success': false,
          'message': 'Registration failed',
        };
      }
    } on DioException catch (e) {
      String errorMessage = 'An error occurred';
      if (e.response?.data != null) {
        errorMessage = e.response?.data['error'] ??
                      e.response?.data['message'] ??
                      'An error occurred';
      }
      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final response = await _apiService.get(ApiConstants.me);

      if (response.statusCode == 200) {
        return User.fromJson(response.data['customer'] ?? response.data['user']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    await _apiService.clearToken();
    await _apiService.clearUserId();
  }

  Future<void> saveUserId(String userId) async {
    await _apiService.saveUserId(userId);
  }

  Future<bool> isLoggedIn() async {
    final token = await _apiService.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _apiService.post(
        ApiConstants.forgotPassword,
        data: {'email': email},
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Password reset email sent',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'An error occurred',
      };
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _apiService.put(
        ApiConstants.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Password changed successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'An error occurred',
      };
    }
  }
}
