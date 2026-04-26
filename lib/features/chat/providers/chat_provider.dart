import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';
import 'package:uuid/uuid.dart';

/// Chat state manager using Supabase Realtime.
class ChatProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  
  List<ChatConversation> _conversations = [];
  bool _isLoading = false;
  
  // Map conversationId to list of messages
  final Map<String, List<MessageModel>> _messages = {};
  
  // Stream subscriptions
  StreamSubscription? _conversationsSubscription;
  final Map<String, StreamSubscription> _messageSubscriptions = {};

  List<ChatConversation> get conversations => _conversations;
  bool get isLoading => _isLoading;

  int get totalUnreadCount =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  @override
  void dispose() {
    _conversationsSubscription?.cancel();
    for (var sub in _messageSubscriptions.values) {
      sub.cancel();
    }
    super.dispose();
  }

  /// Load conversations from Supabase via stream.
  void loadConversations() {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    
    _isLoading = true;
    notifyListeners();

    _conversationsSubscription?.cancel();
    
    // Using RLS to filter conversations for the current user.
    _conversationsSubscription = _supabase
        .from('conversations')
        .stream(primaryKey: ['id'])
        .listen((data) {
      _conversations = data
          .map((json) => ChatConversation.fromJson(json, user.id))
          .toList()
        ..sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
      
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error loading conversations: $e');
    });
  }

  /// Listen to messages for a conversation.
  void _loadMessages(String chatId) {
    if (_messageSubscriptions.containsKey(chatId)) return;

    if (chatId.startsWith('mock_')) {
      _messages[chatId] = [];
      _messageSubscriptions[chatId] = const Stream.empty().listen((_) {});
      notifyListeners();
      return;
    }

    _messageSubscriptions[chatId] = _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', chatId)
        .listen((data) {
      final msgs = data.map((json) => MessageModel.fromJson(json)).toList();
      msgs.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      _messages[chatId] = msgs;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Error loading messages for $chatId: $e');
    });
  }

  /// Get messages for a conversation.
  List<MessageModel> getMessages(String chatId) {
    if (!_messageSubscriptions.containsKey(chatId)) {
      _loadMessages(chatId);
    }
    return _messages[chatId] ?? [];
  }

  /// Send a message.
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final now = DateTime.now().toIso8601String();

    if (chatId.startsWith('mock_')) {
      final msg = MessageModel(
        id: const Uuid().v4(),
        chatId: chatId,
        senderId: senderId,
        receiverId: receiverId,
        text: text,
        timestamp: DateTime.now(),
        isRead: false,
      );
      _messages[chatId] = [...(_messages[chatId] ?? []), msg];
      notifyListeners();
      return;
    }

    try {
      // Insert to messages
      await _supabase.from('messages').insert({
        'conversation_id': chatId,
        'sender_id': senderId,
        'receiver_id': receiverId,
        'text': text,
        'is_read': false,
      });

      // Update conversation last message
      await _supabase.from('conversations').update({
        'last_message': text,
        'last_message_time': now,
      }).eq('id', chatId);

    } catch (e) {
      debugPrint('Error sending message: $e');
    }
  }

  /// Start a new conversation for a product.
  Future<String?> startConversation({
    required String otherUserId,
    required String otherUserName,
    String? otherUserPhotoUrl,
    required String productId,
    required String productTitle,
    String? productImageUrl,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    // Check locally first
    final existing = _conversations.where(
      (c) => c.otherUserId == otherUserId && c.productId == productId,
    );
    if (existing.isNotEmpty) {
      return existing.first.id;
    }

    try {
      final buyerName = user.userMetadata?['name'] ?? 'User';
      final buyerPhotoUrl = user.userMetadata?['photo_url'];

      // Ensure otherUserId is a valid UUID for Supabase (fallback to zeroes if dummy data)
      String safeOtherUserId = otherUserId;
      if (safeOtherUserId.length != 36) {
        // Dummy user detected! Bypass Supabase entirely and create local mock.
        final mockChatId = 'mock_${const Uuid().v4()}';
        _conversations.insert(0, ChatConversation(
          id: mockChatId,
          productId: productId,
          productTitle: productTitle,
          productImageUrl: productImageUrl,
          otherUserId: otherUserId,
          otherUserName: otherUserName,
          otherUserPhotoUrl: otherUserPhotoUrl,
          lastMessage: 'Started a mock conversation',
          lastMessageTime: DateTime.now(),
          unreadCount: 0,
        ));
        notifyListeners();
        return mockChatId;
      }

      final response = await _supabase.from('conversations').insert({
        'product_id': productId,
        'product_title': productTitle,
        'product_image_url': productImageUrl,
        'buyer_id': user.id,
        'buyer_name': buyerName,
        'buyer_photo_url': buyerPhotoUrl,
        'seller_id': safeOtherUserId,
        'seller_name': otherUserName,
        'seller_photo_url': otherUserPhotoUrl,
        'last_message': 'Started a conversation',
        'last_message_time': DateTime.now().toIso8601String(),
      }).select().single();

      return response['id'] as String;
    } catch (e) {
      debugPrint('Error starting conversation: $e');
      return null;
    }
  }

  /// Mark conversation as read (local optimistic for now).
  void markAsRead(String chatId) {
    // In a full implementation, you'd update messages where receiver_id == currentUser.id to is_read = true.
    final idx = _conversations.indexWhere((c) => c.id == chatId);
    if (idx != -1) {
      final old = _conversations[idx];
      _conversations[idx] = ChatConversation(
        id: old.id,
        otherUserId: old.otherUserId,
        otherUserName: old.otherUserName,
        otherUserPhotoUrl: old.otherUserPhotoUrl,
        productId: old.productId,
        productTitle: old.productTitle,
        productImageUrl: old.productImageUrl,
        lastMessage: old.lastMessage,
        lastMessageTime: old.lastMessageTime,
        unreadCount: 0,
      );
      notifyListeners();
    }
  }
}
