import '../models/chat_model.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

class ChatService {
  final ApiService _apiService = ApiService();

  // Get user's conversations
  Future<List<Conversation>> getUserConversations({
    required String userId,
    String status = 'active',
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _apiService.get(
        '/chat/conversations/user/$userId',
        queryParameters: {
          'status': status,
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['conversations'] ?? [];
        return data.map((json) => Conversation.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching conversations: $e');
      return [];
    }
  }

  // Get conversation by ID
  Future<Conversation?> getConversation(String conversationId) async {
    try {
      final response = await _apiService.get(
        '/chat/conversations/$conversationId',
      );

      if (response.statusCode == 200) {
        return Conversation.fromJson(response.data['conversation']);
      }
      return null;
    } catch (e) {
      print('Error fetching conversation: $e');
      return null;
    }
  }

  // Create new conversation
  Future<Conversation?> createConversation({
    required String type,
    required List<Map<String, dynamic>> participants,
    String? businessUnit,
    String? title,
    String? description,
    String priority = 'medium',
    List<String> tags = const [],
  }) async {
    try {
      print('Creating conversation with data: ${{
        'type': type,
        'participants': participants,
        'businessUnit': businessUnit,
        'title': title,
        'description': description,
        'priority': priority,
        'tags': tags,
      }}');

      final response = await _apiService.post(
        '/chat/conversations',
        data: {
          'type': type,
          'participants': participants,
          'businessUnit': businessUnit,
          'title': title,
          'description': description,
          'priority': priority,
          'tags': tags,
        },
      );

      print('Create conversation response status: ${response.statusCode}');
      print('Create conversation response data: ${response.data}');

      if (response.statusCode == 201) {
        if (response.data != null && response.data['conversation'] != null) {
          return Conversation.fromJson(response.data['conversation']);
        } else {
          print('Response missing conversation data');
          return null;
        }
      } else {
        print('Unexpected status code: ${response.statusCode}');
        return null;
      }
    } catch (e, stackTrace) {
      print('Error creating conversation: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  // Get messages for a conversation
  Future<List<ChatMessage>> getMessages({
    required String conversationId,
    int page = 1,
    int limit = 50,
    String? before,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (before != null) {
        queryParams['before'] = before;
      }

      final response = await _apiService.get(
        '/chat/conversations/$conversationId/messages',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['messages'] ?? [];
        return data.map((json) => ChatMessage.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching messages: $e');
      return [];
    }
  }

  // Send message
  Future<ChatMessage?> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderType,
    required String senderName,
    required String content,
    String messageType = 'text',
    List<Map<String, dynamic>> attachments = const [],
    Map<String, dynamic>? replyTo,
  }) async {
    try {
      final response = await _apiService.post(
        '/chat/conversations/$conversationId/messages',
        data: {
          'senderId': senderId,
          'senderType': senderType,
          'senderName': senderName,
          'content': content,
          'messageType': messageType,
          'attachments': attachments,
          if (replyTo != null) 'replyTo': replyTo,
        },
      );

      if (response.statusCode == 201) {
        return ChatMessage.fromJson(response.data['message']);
      }
      return null;
    } catch (e) {
      print('Error sending message: $e');
      return null;
    }
  }

  // Mark messages as read
  Future<bool> markAsRead({
    required String conversationId,
    required String userId,
  }) async {
    try {
      final response = await _apiService.post(
        '/chat/conversations/$conversationId/read',
        data: {'userId': userId},
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error marking as read: $e');
      return false;
    }
  }

  // Delete message
  Future<bool> deleteMessage({
    required String messageId,
    required String userId,
  }) async {
    try {
      final response = await _apiService.delete(
        '/chat/messages/$messageId',
        data: {'userId': userId},
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting message: $e');
      return false;
    }
  }

  // Search messages
  Future<List<ChatMessage>> searchMessages({
    required String query,
    String? conversationId,
    String? senderId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'query': query,
      };

      if (conversationId != null) queryParams['conversationId'] = conversationId;
      if (senderId != null) queryParams['senderId'] = senderId;
      if (startDate != null) queryParams['startDate'] = startDate;
      if (endDate != null) queryParams['endDate'] = endDate;

      final response = await _apiService.get(
        '/chat/messages/search',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['messages'] ?? [];
        return data.map((json) => ChatMessage.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error searching messages: $e');
      return [];
    }
  }

  // Create customer support conversation
  Future<Conversation?> createSupportConversation({
    required String userId,
    required String userName,
    required String businessUnit,
    required String subject,
    String? initialMessage,
  }) async {
    try {
      final response = await _apiService.post(
        '/chat/support/conversations',
        data: {
          'businessUnit': businessUnit,
          'subject': subject,
          if (initialMessage != null && initialMessage.trim().isNotEmpty)
            'initialMessage': initialMessage.trim(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data =
            response.data is Map<String, dynamic> ? response.data : <String, dynamic>{};
        if (data['conversation'] != null) {
          return Conversation.fromJson(
              Map<String, dynamic>.from(data['conversation']));
        }
      }
      return null;
    } catch (e, stackTrace) {
      print('Error creating support conversation: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }
}
