import 'package:flutter/foundation.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';
import '../services/socket_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();
  final SocketService _socketService = SocketService();

  List<Conversation> _conversations = [];
  final Map<String, List<ChatMessage>> _messages = {}; // conversationId -> messages
  final Map<String, List<String>> _typingUsers = {}; // conversationId -> userIds
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentUserId;
  String? _currentUserName;
  bool _listenersRegistered = false;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get currentUserId => _currentUserId;
  String? get currentUserName => _currentUserName;

  List<ChatMessage> getMessages(String conversationId) {
    return _messages[conversationId] ?? [];
  }

  bool hasLoadedMessages(String conversationId) => _messages.containsKey(conversationId);

  List<String> getTypingUsers(String conversationId) {
    return _typingUsers[conversationId] ?? [];
  }

  int get totalUnreadCount {
    if (_currentUserId == null) return 0;
    return _conversations.fold(
      0,
      (sum, conv) => sum + conv.getUnreadCount(_currentUserId!),
    );
  }

  // Initialize chat with user info
  Future<void> initialize(String userId, String userName) async {
    if (_currentUserId == userId && _socketService.isConnected) {
      return;
    }

    if (_currentUserId != null && _currentUserId != userId) {
      disconnect();
    }

    _currentUserId = userId;
    _currentUserName = userName;

    // Connect to Socket.IO
    await _socketService.connect(userId);

    // Setup socket event listeners
    if (!_listenersRegistered) {
      _setupSocketListeners();
      _listenersRegistered = true;
    }

    // Load conversations
    await loadConversations();
  }

  // Setup Socket.IO event listeners
  void _setupSocketListeners() {
    // New message received
    _socketService.on('message:new', (data) {
      final conversationId = data['conversationId'] as String;
      final message = ChatMessage.fromJson(data['message']);
      _handleIncomingMessage(
        conversationId,
        message,
        markAsReadForCurrentUser: message.senderId == _currentUserId,
      );
    });

    // Message deleted
    _socketService.on('message:deleted', (data) {
      final conversationId = data['conversationId'] as String;
      final messageId = data['messageId'] as String;

      if (_messages.containsKey(conversationId)) {
        _messages[conversationId]!.removeWhere((m) => m.messageId == messageId);
        notifyListeners();
      }
    });

    // Messages marked as read
    _socketService.on('messages:read', (data) {
      final conversationId = data['conversationId'] as String;
      _resetUnreadLocally(conversationId);
    });

    // New conversation created
    _socketService.on('conversation:created', (data) {
      final conversation = Conversation.fromJson(data['conversation']);
      final exists = _conversations.any((c) => c.conversationId == conversation.conversationId);
      if (!exists) {
        _conversations.insert(0, conversation);
        notifyListeners();
      }
    });

    // Conversation updated
    _socketService.on('conversation:updated', (data) {
      final updatedConv = Conversation.fromJson(data['conversation']);
      final index = _conversations.indexWhere((c) => c.conversationId == updatedConv.conversationId);
      if (index != -1) {
        _conversations[index] = updatedConv;
        notifyListeners();
      }
    });

    // User typing
    _socketService.on('user-typing', (data) {
      final conversationId = data['conversationId'] as String;
      final userId = data['userId'] as String;

      if (!_typingUsers.containsKey(conversationId)) {
        _typingUsers[conversationId] = [];
      }

      if (!_typingUsers[conversationId]!.contains(userId)) {
        _typingUsers[conversationId]!.add(userId);
        notifyListeners();
      }
    });

    // User stopped typing
    _socketService.on('user-stopped-typing', (data) {
      final conversationId = data['conversationId'] as String;
      final userId = data['userId'] as String;

      if (_typingUsers.containsKey(conversationId)) {
        _typingUsers[conversationId]!.remove(userId);
        notifyListeners();
      }
    });
  }

  // Load conversations
  Future<void> loadConversations() async {
    if (_currentUserId == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _conversations = await _chatService.getUserConversations(
        userId: _currentUserId!,
        status: 'active',
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load conversations';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load messages for a conversation
  Future<void> loadMessages(String conversationId) async {
    try {
      final messages = await _chatService.getMessages(
        conversationId: conversationId,
      );

      _messages[conversationId] = messages;
      notifyListeners();

      // Join conversation room
      _socketService.joinConversation(conversationId);

      // Mark as read
      if (_currentUserId != null) {
        await markAsRead(conversationId);
      }
    } catch (e) {
      print('Error loading messages: $e');
    }
  }

  // Send message
  Future<bool> sendMessage({
    required String conversationId,
    required String content,
    String messageType = 'text',
    List<Map<String, dynamic>> attachments = const [],
    ReplyTo? replyTo,
  }) async {
    if (_currentUserId == null || _currentUserName == null) return false;

    try {
      final message = await _chatService.sendMessage(
        conversationId: conversationId,
        senderId: _currentUserId!,
        senderType: 'customer',
        senderName: _currentUserName!,
        content: content,
        messageType: messageType,
        attachments: attachments,
        replyTo: replyTo?.toJson(),
      );

      if (message != null) {
        _handleIncomingMessage(
          conversationId,
          message,
          markAsReadForCurrentUser: true,
        );
        return true;
      }

      return false;
    } catch (e) {
      print('Error sending message: $e');
      return false;
    }
  }

  // Mark conversation as read
  Future<void> markAsRead(String conversationId) async {
    if (_currentUserId == null) return;

    final success = await _chatService.markAsRead(
      conversationId: conversationId,
      userId: _currentUserId!,
    );

    if (success) {
      _resetUnreadLocally(conversationId);
    }
  }

  // Delete message
  Future<bool> deleteMessage(String messageId, String conversationId) async {
    if (_currentUserId == null) return false;

    final success = await _chatService.deleteMessage(
      messageId: messageId,
      userId: _currentUserId!,
    );

    if (success && _messages.containsKey(conversationId)) {
      _messages[conversationId]!.removeWhere((m) => m.messageId == messageId);
      notifyListeners();
    }

    return success;
  }

  // Start typing indicator
  void startTyping(String conversationId) {
    if (_currentUserId == null || _currentUserName == null) return;

    _socketService.emitTypingStart(
      conversationId: conversationId,
      userId: _currentUserId!,
      userName: _currentUserName!,
    );
  }

  // Stop typing indicator
  void stopTyping(String conversationId) {
    if (_currentUserId == null) return;

    _socketService.emitTypingStop(
      conversationId: conversationId,
      userId: _currentUserId!,
    );
  }

  // Create support conversation
  Future<Conversation?> createSupportConversation({
    required String businessUnit,
    required String subject,
    String? initialMessage,
  }) async {
    if (_currentUserId == null || _currentUserName == null) return null;

    final conversation = await _chatService.createSupportConversation(
      userId: _currentUserId!,
      userName: _currentUserName!,
      businessUnit: businessUnit,
      subject: subject,
      initialMessage: initialMessage,
    );

    if (conversation != null) {
      final updatedConversation = _currentUserId != null
          ? conversation.copyWith(
              unreadCounts: {
                ...conversation.unreadCounts,
                _currentUserId!: 0,
              },
            )
          : conversation;
      _conversations.insert(0, updatedConversation);
      notifyListeners();
    }

    return conversation;
  }

  // Leave conversation room (when navigating away)
  void leaveConversation(String conversationId) {
    _socketService.leaveConversation(conversationId);
  }

  // Disconnect socket
  void disconnect() {
    _socketService.disconnect();
    _conversations.clear();
    _messages.clear();
    _typingUsers.clear();
    _currentUserId = null;
    _currentUserName = null;
    _listenersRegistered = false;
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }

  void _handleIncomingMessage(
    String conversationId,
    ChatMessage message, {
    bool markAsReadForCurrentUser = false,
  }) {
    final conversationMessages = _messages.putIfAbsent(conversationId, () => []);
    final alreadyExists =
        conversationMessages.any((existing) => existing.messageId == message.messageId);
    if (!alreadyExists) {
      conversationMessages.insert(0, message);
    }

    _updateConversationWithMessage(
      conversationId,
      message,
      markAsReadForCurrentUser: markAsReadForCurrentUser || message.senderId == _currentUserId,
    );
    notifyListeners();
  }

  void _updateConversationWithMessage(
    String conversationId,
    ChatMessage message, {
    required bool markAsReadForCurrentUser,
  }) {
    final convIndex = _conversations.indexWhere((c) => c.conversationId == conversationId);
    if (convIndex == -1) return;

    final conversation = _conversations.removeAt(convIndex);
    final updatedConversation = conversation.withUpdatedLastMessage(
      LastMessage.fromMessage(message),
      currentUserId: _currentUserId,
      markAsReadForCurrentUser: markAsReadForCurrentUser,
    );

    _conversations.insert(0, updatedConversation);
  }

  void _resetUnreadLocally(String conversationId) {
    if (_currentUserId == null) return;

    final index = _conversations.indexWhere((c) => c.conversationId == conversationId);
    if (index == -1) return;

    final conversation = _conversations[index];
    final updatedCounts = Map<String, int>.from(conversation.unreadCounts);
    updatedCounts[_currentUserId!] = 0;

    _conversations[index] = conversation.copyWith(
      unreadCounts: updatedCounts,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }
}
