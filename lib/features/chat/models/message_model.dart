/// Chat message model.
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime timestamp;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    DateTime? timestamp,
    this.isRead = false,
  }) : timestamp = timestamp ?? DateTime.now();

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      chatId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      text: json['text'] as String,
      timestamp: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': chatId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'text': text,
      'created_at': timestamp.toIso8601String(),
      'is_read': isRead,
    };
  }
}

/// Chat conversation model.
class ChatConversation {
  final String id;
  final String otherUserId;
  final String otherUserName;
  final String? otherUserPhotoUrl;
  final String productId;
  final String productTitle;
  final String? productImageUrl;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatConversation({
    required this.id,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserPhotoUrl,
    required this.productId,
    required this.productTitle,
    this.productImageUrl,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json, String currentUserId) {
    final bool isBuyer = json['buyer_id'] == currentUserId;
    
    return ChatConversation(
      id: json['id'] as String,
      otherUserId: isBuyer ? json['seller_id'] : json['buyer_id'],
      otherUserName: isBuyer ? json['seller_name'] : json['buyer_name'],
      otherUserPhotoUrl: isBuyer ? json['seller_photo_url'] : json['buyer_photo_url'],
      productId: json['product_id'] as String,
      productTitle: json['product_title'] as String,
      productImageUrl: json['product_image_url'] as String?,
      lastMessage: json['last_message'] as String? ?? '',
      lastMessageTime: json['last_message_time'] != null 
          ? DateTime.parse(json['last_message_time']) 
          : DateTime.now(),
      unreadCount: 0, // Calculate later based on messages
    );
  }
}
