import 'package:flutter/material.dart';

import 'api_service.dart';

class AppNotificationService {
  AppNotificationService._();
  static final AppNotificationService _instance = AppNotificationService._();
  factory AppNotificationService() => _instance;

  final ApiService _apiService = ApiService();

  Future<AppNotificationListResponse> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
    String? category,
    String? type,
  }) async {
    try {
      final response = await _apiService.get(
        '/notifications',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (unreadOnly) 'unreadOnly': 'true',
          if (category != null) 'category': category,
          if (type != null) 'type': type,
        },
      );

      if (response.statusCode == 200) {
        return AppNotificationListResponse.fromJson(
          response.data is Map<String, dynamic>
              ? response.data
              : {'data': response.data},
        );
      }

      throw Exception('Failed to load notifications');
    } catch (e) {
      debugPrint('Error getting notifications: $e');
      rethrow;
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _apiService.get('/notifications/unread-count');
      if (response.statusCode == 200) {
        final data = response.data is Map<String, dynamic>
            ? response.data
            : {'count': response.data};
        return data['count'] is num ? (data['count'] as num).toInt() : 0;
      }
      throw Exception('Failed to fetch unread count');
    } catch (e) {
      debugPrint('Error getting unread count: $e');
      rethrow;
    }
  }

  Future<bool> markAsRead(String notificationId) async {
    try {
      final response =
          await _apiService.put('/notifications/$notificationId/read');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
      return false;
    }
  }

  Future<bool> markAllAsRead() async {
    try {
      final response = await _apiService.put('/notifications/read-all');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
      return false;
    }
  }

  Future<bool> deleteNotification(String notificationId) async {
    try {
      final response = await _apiService.delete('/notifications/$notificationId');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting notification: $e');
      return false;
    }
  }

  Future<bool> deleteAllRead() async {
    try {
      final response = await _apiService.delete('/notifications/read');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting read notifications: $e');
      return false;
    }
  }
}

class AppNotificationListResponse {
  final List<AppNotification> notifications;
  final NotificationPagination pagination;
  final int unreadCount;

  AppNotificationListResponse({
    required this.notifications,
    required this.pagination,
    required this.unreadCount,
  });

  factory AppNotificationListResponse.fromJson(Map<String, dynamic> json) {
    final rootData = json['data'];

    dynamic listData;
    if (rootData is List) {
      listData = rootData;
    } else if (rootData is Map<String, dynamic>) {
      listData = rootData['data'] ?? rootData['notifications'];
    } else if (json['notifications'] is List) {
      listData = json['notifications'];
    }

    final notificationsList = (listData as List?) ?? const [];

    final paginationJson = json['pagination'] ??
        (rootData is Map<String, dynamic> ? rootData['pagination'] : null) ??
        const <String, dynamic>{};

    final unreadSource = json['unreadCount'] ??
        (rootData is Map<String, dynamic> ? rootData['unreadCount'] : null) ??
        json['count'] ??
        0;

    return AppNotificationListResponse(
      notifications: notificationsList
          .map((n) => AppNotification.fromJson(
              n is Map<String, dynamic> ? n : <String, dynamic>{}))
          .toList(),
      pagination: NotificationPagination.fromJson(
          paginationJson is Map<String, dynamic> ? paginationJson : const {}),
      unreadCount: unreadSource is num ? unreadSource.toInt() : 0,
    );
  }
}

class NotificationPagination {
  final int page;
  final int limit;
  final int total;
  final int pages;

  NotificationPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory NotificationPagination.fromJson(Map<String, dynamic> json) {
    return NotificationPagination(
      page: _parseInt(json['page'], fallback: 1),
      limit: _parseInt(json['limit'], fallback: 20),
      total: _parseInt(json['total']),
      pages: _parseInt(json['pages'], fallback: 1),
    );
  }

  bool get hasMore => page < pages;
}

class AppNotification {
  final String id;
  final String notificationId;
  final String title;
  final String message;
  final String type;
  final String category;
  final String priority;
  final bool read;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? actionLabel;
  final String? actionUrl;
  final Map<String, dynamic>? metadata;
  final Map<String, dynamic>? relatedEntity;

  AppNotification({
    required this.id,
    required this.notificationId,
    required this.title,
    required this.message,
    required this.type,
    required this.category,
    required this.priority,
    required this.read,
    required this.createdAt,
    this.readAt,
    this.actionLabel,
    this.actionUrl,
    this.metadata,
    this.relatedEntity,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['_id'] ?? json['id'] ?? '',
      notificationId: json['notificationId'] ?? '',
      title: json['title'] ?? 'Notification',
      message: json['message'] ?? '',
      type: json['type'] ?? 'info',
      category: json['category'] ?? 'other',
      priority: json['priority'] ?? 'medium',
      read: json['read'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      readAt:
          json['readAt'] != null ? DateTime.tryParse(json['readAt']) : null,
      actionLabel: json['actionLabel'],
      actionUrl: json['actionUrl'],
      metadata: (json['metadata'] as Map?)?.cast<String, dynamic>(),
      relatedEntity:
          (json['relatedEntity'] as Map?)?.cast<String, dynamic>(),
    );
  }

  AppNotification copyWith({
    bool? read,
    DateTime? readAt,
  }) {
    return AppNotification(
      id: id,
      notificationId: notificationId,
      title: title,
      message: message,
      type: type,
      category: category,
      priority: priority,
      read: read ?? this.read,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
      actionLabel: actionLabel,
      actionUrl: actionUrl,
      metadata: metadata,
      relatedEntity: relatedEntity,
    );
  }

  Color get accentColor {
    switch (type) {
      case 'success':
        return Colors.green;
      case 'warning':
        return Colors.orange;
      case 'error':
        return Colors.red;
      case 'system':
        return Colors.blueGrey;
      default:
        return Colors.blue;
    }
  }
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? fallback;
  }
  return fallback;
}
