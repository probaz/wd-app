class Conversation {
  final String conversationId;
  final String type;
  final List<Participant> participants;
  final String? businessUnit;
  final String? title;
  final String? description;
  final String status;
  final LastMessage? lastMessage;
  final Map<String, int> unreadCounts;
  final List<String> tags;
  final String? priority;
  final AssignedTo? assignedTo;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.conversationId,
    required this.type,
    required this.participants,
    this.businessUnit,
    this.title,
    this.description,
    required this.status,
    this.lastMessage,
    required this.unreadCounts,
    this.tags = const [],
    this.priority,
    this.assignedTo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    try {
      return Conversation(
        conversationId: json['conversationId'] as String? ?? '',
        type: json['type'] as String? ?? 'customer_support',
        participants: (json['participants'] as List<dynamic>? ?? [])
            .map((p) => Participant.fromJson(p as Map<String, dynamic>))
            .toList(),
        businessUnit: json['businessUnit'] as String?,
        title: json['title'] as String?,
        description: json['description'] as String?,
        status: json['status'] as String? ?? 'active',
        lastMessage: json['lastMessage'] != null
            ? LastMessage.fromJson(json['lastMessage'] as Map<String, dynamic>)
            : null,
        unreadCounts: json['unreadCounts'] != null
            ? Map<String, int>.from(json['unreadCounts'] as Map)
            : {},
        tags: (json['tags'] as List<dynamic>?)?.map((t) => t.toString()).toList() ?? [],
        priority: json['priority'] as String?,
        assignedTo: json['assignedTo'] != null
            ? AssignedTo.fromJson(json['assignedTo'] as Map<String, dynamic>)
            : null,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : DateTime.now(),
      );
    } catch (e) {
      print('Error parsing Conversation from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Conversation copyWith({
    List<Participant>? participants,
    String? businessUnit,
    String? title,
    String? description,
    String? status,
    LastMessage? lastMessage,
    Map<String, int>? unreadCounts,
    List<String>? tags,
    String? priority,
    AssignedTo? assignedTo,
    DateTime? updatedAt,
  }) {
    return Conversation(
      conversationId: conversationId,
      type: type,
      participants: participants ?? this.participants,
      businessUnit: businessUnit ?? this.businessUnit,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCounts: unreadCounts != null
          ? Map<String, int>.from(unreadCounts)
          : Map<String, int>.from(this.unreadCounts),
      tags: tags ?? this.tags,
      priority: priority ?? this.priority,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int getUnreadCount(String userId) {
    return unreadCounts[userId] ?? 0;
  }

  String getDisplayTitle({String? currentUserId}) {
    if (title != null && title!.isNotEmpty) return title!;
    if (type == 'customer_support' || businessUnit == 'general') {
      return 'Support Team';
    }

    if (participants.length == 2 && currentUserId != null) {
      final other = participants.firstWhere(
        (participant) => participant.userId != currentUserId,
        orElse: () => participants.first,
      );
      return other.name;
    }

    if (businessUnit != null) {
      switch (businessUnit) {
        case 'gym':
          return 'Gym Support';
        case 'spa':
          return 'Spa Support';
        case 'childcare':
          return 'Childcare Support';
        case 'marketing':
          return 'Marketing Team';
        case 'manufacturing':
          return 'Shop & Manufacturing';
        default:
          return '${businessUnit![0].toUpperCase()}${businessUnit!.substring(1)} Team';
      }
    }

    return 'Group Chat';
  }

  Conversation withUpdatedLastMessage(
    LastMessage nextMessage, {
    String? currentUserId,
    bool markAsReadForCurrentUser = false,
  }) {
    final updatedCounts = Map<String, int>.from(unreadCounts);
    if (currentUserId != null) {
      if (markAsReadForCurrentUser || nextMessage.senderId == currentUserId) {
        updatedCounts[currentUserId] = 0;
      } else {
        updatedCounts[currentUserId] = (updatedCounts[currentUserId] ?? 0) + 1;
      }
    }

    return copyWith(
      lastMessage: nextMessage,
      unreadCounts: updatedCounts,
      updatedAt: DateTime.now(),
    );
  }
}

class Participant {
  final String userId;
  final String userType;
  final String name;
  final DateTime joinedAt;
  final DateTime? lastRead;

  Participant({
    required this.userId,
    required this.userType,
    required this.name,
    required this.joinedAt,
    this.lastRead,
  });

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      userId: json['userId'] as String? ?? '',
      userType: json['userType'] as String? ?? 'customer',
      name: json['name'] as String? ?? 'Unknown',
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'] as String)
          : DateTime.now(),
      lastRead: json['lastRead'] != null
          ? DateTime.parse(json['lastRead'] as String)
          : null,
    );
  }
}

class LastMessage {
  final String content;
  final String senderId;
  final String senderName;
  final DateTime timestamp;

  LastMessage({
    required this.content,
    required this.senderId,
    required this.senderName,
    required this.timestamp,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      content: json['content'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      timestamp: DateTime.parse(
        json['timestamp'] as String? ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  factory LastMessage.fromMessage(ChatMessage message) {
    return LastMessage(
      content: message.content,
      senderId: message.senderId,
      senderName: message.senderName,
      timestamp: message.createdAt,
    );
  }
}

class AssignedTo {
  final String userId;
  final String name;
  final DateTime assignedAt;

  AssignedTo({
    required this.userId,
    required this.name,
    required this.assignedAt,
  });

  factory AssignedTo.fromJson(Map<String, dynamic> json) {
    return AssignedTo(
      userId: json['userId'] as String,
      name: json['name'] as String,
      assignedAt: DateTime.parse(json['assignedAt'] as String),
    );
  }
}

class ChatMessage {
  final String messageId;
  final String conversationId;
  final String senderId;
  final String senderType;
  final String senderName;
  final String content;
  final String messageType;
  final List<Attachment> attachments;
  final SystemData? systemData;
  final List<ReadReceipt> readBy;
  final ReplyTo? replyTo;
  final String status;
  final DateTime? deletedAt;
  final String? deletedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatMessage({
    required this.messageId,
    required this.conversationId,
    required this.senderId,
    required this.senderType,
    required this.senderName,
    required this.content,
    this.messageType = 'text',
    this.attachments = const [],
    this.systemData,
    this.readBy = const [],
    this.replyTo,
    required this.status,
    this.deletedAt,
    this.deletedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      messageId: json['messageId'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      senderType: json['senderType'] as String,
      senderName: json['senderName'] as String,
      content: json['content'] as String,
      messageType: json['messageType'] as String? ?? 'text',
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((a) => Attachment.fromJson(a as Map<String, dynamic>))
              .toList() ??
          [],
      systemData: json['systemData'] != null
          ? SystemData.fromJson(json['systemData'] as Map<String, dynamic>)
          : null,
      readBy: (json['readBy'] as List<dynamic>?)
              ?.map((r) => ReadReceipt.fromJson(r as Map<String, dynamic>))
              .toList() ??
          [],
      replyTo: json['replyTo'] != null
          ? ReplyTo.fromJson(json['replyTo'] as Map<String, dynamic>)
          : null,
      status: json['status'] as String,
      deletedAt: json['deletedAt'] != null ? DateTime.parse(json['deletedAt'] as String) : null,
      deletedBy: json['deletedBy'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  bool get isDeleted => deletedAt != null;

  bool isReadBy(String userId) {
    return readBy.any((r) => r.userId == userId);
  }

  bool get isSentByMe => senderType == 'customer';
}

class Attachment {
  final String url;
  final String fileName;
  final int fileSize;
  final String mimeType;

  Attachment({
    required this.url,
    required this.fileName,
    required this.fileSize,
    required this.mimeType,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      url: json['url'] as String,
      fileName: json['fileName'] as String,
      fileSize: json['fileSize'] as int,
      mimeType: json['mimeType'] as String,
    );
  }

  bool get isImage => mimeType.startsWith('image/');
  bool get isVideo => mimeType.startsWith('video/');
  bool get isPDF => mimeType == 'application/pdf';
}

class SystemData {
  final String action;
  final Map<String, dynamic> metadata;

  SystemData({
    required this.action,
    required this.metadata,
  });

  factory SystemData.fromJson(Map<String, dynamic> json) {
    return SystemData(
      action: json['action'] as String,
      metadata: json['metadata'] as Map<String, dynamic>,
    );
  }
}

class ReadReceipt {
  final String userId;
  final DateTime readAt;

  ReadReceipt({
    required this.userId,
    required this.readAt,
  });

  factory ReadReceipt.fromJson(Map<String, dynamic> json) {
    return ReadReceipt(
      userId: json['userId'] as String,
      readAt: DateTime.parse(json['readAt'] as String),
    );
  }
}

class ReplyTo {
  final String messageId;
  final String content;
  final String senderName;

  ReplyTo({
    required this.messageId,
    required this.content,
    required this.senderName,
  });

  factory ReplyTo.fromJson(Map<String, dynamic> json) {
    return ReplyTo(
      messageId: json['messageId'] as String,
      content: json['content'] as String,
      senderName: json['senderName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'content': content,
      'senderName': senderName,
    };
  }
}
