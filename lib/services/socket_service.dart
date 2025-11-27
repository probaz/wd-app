import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/api_constants.dart';
import 'api_service.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;

  // Event callbacks
  final Map<String, List<Function(dynamic)>> _eventListeners = {};

  bool get isConnected => _isConnected;

  // Connect to Socket.IO server
  Future<void> connect(String userId) async {
    if (_socket != null && _isConnected) {
      debugPrint('Socket already connected');
      return;
    }

    _currentUserId = userId;

    try {
      // Get auth token
      final token = await ApiService().getToken();

      // Initialize socket with configuration
      // Use socketUrl (without /api/v1) for socket connection
      _socket = IO.io(
        ApiConstants.socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .build(),
      );

      // Connection events
      _socket!.onConnect((_) {
        _isConnected = true;
        debugPrint('Socket connected');
        _subscribeToUserChannel(userId);
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        debugPrint('Socket disconnected');
      });

      _socket!.onConnectError((error) {
        debugPrint('Socket connection error: $error');
      });

      _socket!.onError((error) {
        debugPrint('Socket error: $error');
      });

      // Setup chat event listeners
      _setupChatListeners();

      // Connect
      _socket!.connect();
    } catch (e) {
      debugPrint('Error connecting socket: $e');
    }
  }

  // Disconnect socket
  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      _currentUserId = null;
      _eventListeners.clear();
      debugPrint('Socket disconnected and disposed');
    }
  }

  // Setup chat event listeners
  void _setupChatListeners() {
    // New message received
    _socket!.on('message:new', (data) {
      _triggerEvent('message:new', data);
    });

    // Message deleted
    _socket!.on('message:deleted', (data) {
      _triggerEvent('message:deleted', data);
    });

    // Messages marked as read
    _socket!.on('messages:read', (data) {
      _triggerEvent('messages:read', data);
    });

    // Conversation created
    _socket!.on('conversation:created', (data) {
      _triggerEvent('conversation:created', data);
    });

    // Conversation updated
    _socket!.on('conversation:updated', (data) {
      _triggerEvent('conversation:updated', data);
    });

    // User typing
    _socket!.on('user-typing', (data) {
      _triggerEvent('user-typing', data);
    });

    // User stopped typing
    _socket!.on('user-stopped-typing', (data) {
      _triggerEvent('user-stopped-typing', data);
    });
  }

  // Subscribe to user's personal chat channel
  void _subscribeToUserChannel(String userId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('subscribe-chat', userId);
      debugPrint('Subscribed to chat for user: $userId');
    }
  }

  // Join a conversation room
  void joinConversation(String conversationId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('join-conversation', conversationId);
      debugPrint('Joined conversation: $conversationId');
    }
  }

  // Leave a conversation room
  void leaveConversation(String conversationId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('leave-conversation', conversationId);
      debugPrint('Left conversation: $conversationId');
    }
  }

  // Emit typing start
  void emitTypingStart({
    required String conversationId,
    required String userId,
    required String userName,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing-start', {
        'conversationId': conversationId,
        'userId': userId,
        'userName': userName,
      });
    }
  }

  // Emit typing stop
  void emitTypingStop({
    required String conversationId,
    required String userId,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing-stop', {
        'conversationId': conversationId,
        'userId': userId,
      });
    }
  }

  // Register event listener
  void on(String event, Function(dynamic) callback) {
    if (!_eventListeners.containsKey(event)) {
      _eventListeners[event] = [];
    }
    _eventListeners[event]!.add(callback);
  }

  // Remove event listener
  void off(String event, Function(dynamic) callback) {
    if (_eventListeners.containsKey(event)) {
      _eventListeners[event]!.remove(callback);
    }
  }

  // Remove all listeners for an event
  void removeAllListeners(String event) {
    _eventListeners.remove(event);
  }

  // Trigger event to all registered listeners
  void _triggerEvent(String event, dynamic data) {
    if (_eventListeners.containsKey(event)) {
      for (var callback in _eventListeners[event]!) {
        callback(data);
      }
    }
  }

  // Reconnect with current user
  Future<void> reconnect() async {
    if (_currentUserId != null) {
      disconnect();
      await connect(_currentUserId!);
    }
  }
}
