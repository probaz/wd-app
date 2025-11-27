import 'package:flutter/foundation.dart';

import '../services/app_notification_service.dart';

class NotificationsProvider with ChangeNotifier {
  final AppNotificationService _service = AppNotificationService();

  final List<AppNotification> _notifications = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  final int _limit = 20;
  String? _error;
  int _unreadCount = 0;
  bool _initialized = false;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  int get unreadCount => _unreadCount;

  Future<void> initialize() async {
    if (_initialized) return;
    await refresh();
    _initialized = true;
  }

  Future<void> refresh() async {
    _page = 1;
    _hasMore = true;
    _error = null;
    await _loadNotifications(reset: true);
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    _page += 1;
    try {
      final response = await _service.getNotifications(
        page: _page,
        limit: _limit,
      );
      _notifications.addAll(response.notifications);
      _unreadCount = response.unreadCount;
      _hasMore = response.pagination.hasMore;
    } catch (e) {
      _error = e.toString();
      _page -= 1;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> _loadNotifications({bool reset = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    if (reset) notifyListeners();

    try {
      final response = await _service.getNotifications(
        page: _page,
        limit: _limit,
      );
      if (reset) {
        _notifications
          ..clear()
          ..addAll(response.notifications);
      } else {
        _notifications.addAll(response.notifications);
      }
      _unreadCount = response.unreadCount;
      _hasMore = response.pagination.hasMore;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;

    if (!_notifications[index].read) {
      _notifications[index] =
          _notifications[index].copyWith(read: true, readAt: DateTime.now());
      _unreadCount = ((_unreadCount - 1).clamp(0, 999)).toInt();
      notifyListeners();
    }

    final success = await _service.markAsRead(id);
    if (!success) {
      // Revert change if API call failed
      _notifications[index] =
          _notifications[index].copyWith(read: false, readAt: null);
      _unreadCount += 1;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    if (_unreadCount == 0) return;
    final previousState = List<AppNotification>.from(_notifications);
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].read) {
        _notifications[i] =
            _notifications[i].copyWith(read: true, readAt: DateTime.now());
      }
    }
    _unreadCount = 0;
    notifyListeners();

    final success = await _service.markAllAsRead();
    if (!success) {
      _notifications
        ..clear()
        ..addAll(previousState);
      _unreadCount =
          previousState.where((n) => !n.read).length;
      notifyListeners();
    }
  }

  Future<void> deleteNotification(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final notification = _notifications[index];
    _notifications.removeAt(index);
    if (!notification.read) {
      _unreadCount = ((_unreadCount - 1).clamp(0, 999)).toInt();
    }
    notifyListeners();

    final success = await _service.deleteNotification(id);
    if (!success) {
      // Revert deletion
      _notifications.insert(index, notification);
      if (!notification.read) {
        _unreadCount += 1;
      }
      notifyListeners();
    }
  }

  Future<void> deleteAllRead() async {
    final readNotifications =
        _notifications.where((n) => n.read).toList(growable: false);
    if (readNotifications.isEmpty) return;

    _notifications.removeWhere((n) => n.read);
    notifyListeners();

    final success = await _service.deleteAllRead();
    if (!success) {
      _notifications.addAll(readNotifications);
      _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifyListeners();
    }
  }

  Future<void> refreshUnreadCount() async {
    try {
      _unreadCount = await _service.getUnreadCount();
      notifyListeners();
    } catch (_) {
      // Ignore errors for badge updates
    }
  }

  void reset() {
    _notifications.clear();
    _isLoading = false;
    _isLoadingMore = false;
    _hasMore = true;
    _page = 1;
    _error = null;
    _unreadCount = 0;
    _initialized = false;
    notifyListeners();
  }
}
