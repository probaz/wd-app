import '../models/circuit_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class CircuitService {
  final ApiService _apiService = ApiService();

  // Join circuit queue
  Future<Map<String, dynamic>> joinQueue(String customerId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/gym/circuit/join-queue',
        data: {'customerId': customerId},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Joined queue successfully',
          'session': response.data['session'] != null
              ? CircuitSession.fromJson(response.data['session'])
              : null,
          'queueStatus': response.data['queueStatus'] != null
              ? CircuitQueueStatus.fromJson(response.data['queueStatus'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to join queue',
      };
    } catch (e) {
      print('Error joining queue: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Get queue status
  Future<CircuitQueueStatus?> getQueueStatus(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/gym/circuit/queue-status',
        queryParameters: {'customerId': customerId},
      );

      if (response.statusCode == 200 && response.data['queueStatus'] != null) {
        return CircuitQueueStatus.fromJson(response.data['queueStatus']);
      }
      return null;
    } catch (e) {
      print('Error fetching queue status: $e');
      return null;
    }
  }

  // Start circuit session
  Future<Map<String, dynamic>> startSession(String sessionId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/gym/circuit/start',
        data: {'sessionId': sessionId},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Session started',
          'session': response.data['session'] != null
              ? CircuitSession.fromJson(response.data['session'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to start session',
      };
    } catch (e) {
      print('Error starting session: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Complete circuit session
  Future<Map<String, dynamic>> completeSession({
    required String sessionId,
    required List<Map<String, dynamic>> roundsData,
  }) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/gym/circuit/complete',
        data: {
          'sessionId': sessionId,
          'rounds': roundsData,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Session completed!',
          'session': response.data['session'] != null
              ? CircuitSession.fromJson(response.data['session'])
              : null,
          'loyaltyPoints': response.data['loyaltyPoints'],
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to complete session',
      };
    } catch (e) {
      print('Error completing session: $e');
      return {
        'success': false,
        'message': 'An error occurred',
      };
    }
  }

  // Get circuit session history
  Future<List<CircuitSession>> getSessionHistory({
    required String customerId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/gym/circuit/sessions',
        queryParameters: {
          'customerId': customerId,
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['sessions'] ?? [];
        return data.map((json) => CircuitSession.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching session history: $e');
      return [];
    }
  }

  // Get circuit leaderboard
  Future<List<LeaderboardEntry>> getCircuitLeaderboard({
    String period = 'month', // day, week, month, all_time
    int limit = 50,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/leaderboard/circuit',
        queryParameters: {
          'period': period,
          'limit': limit.toString(),
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['leaderboard'] ?? [];
        return data.map((json) => LeaderboardEntry.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching circuit leaderboard: $e');
      return [];
    }
  }

  // Get gym leaderboard
  Future<List<LeaderboardEntry>> getGymLeaderboard({
    String period = 'month',
    int limit = 50,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/leaderboard/gym',
        queryParameters: {
          'period': period,
          'limit': limit.toString(),
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['leaderboard'] ?? [];
        return data.map((json) => LeaderboardEntry.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching gym leaderboard: $e');
      return [];
    }
  }

  // Get customer ranking
  Future<List<CustomerRanking>> getCustomerRanking(String customerId) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/leaderboard/customer/$customerId/ranking',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['rankings'] ?? [];
        return data.map((json) => CustomerRanking.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching customer ranking: $e');
      return [];
    }
  }

  // Get member of the month
  Future<LeaderboardEntry?> getMemberOfTheMonth() async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/leaderboard/member-of-month',
      );

      if (response.statusCode == 200 && response.data['member'] != null) {
        return LeaderboardEntry.fromJson(response.data['member']);
      }
      return null;
    } catch (e) {
      print('Error fetching member of the month: $e');
      return null;
    }
  }

  // Get achievements
  Future<List<Map<String, dynamic>>> getAchievements({
    String? customerId,
  }) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.baseUrl}/leaderboard/achievements',
        queryParameters: customerId != null ? {'customerId': customerId} : null,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['achievements'] ?? [];
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching achievements: $e');
      return [];
    }
  }
}
