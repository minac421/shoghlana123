import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/models/chat_message_model.dart';
import '../../domain/models/chat_model.dart';

abstract class ChatLocalDataSource {
  /// الحصول على قائمة المحادثات المخزنة محلياً
  Future<List<ChatModel>> getCachedChats();
  
  /// تخزين قائمة المحادثات محلياً
  Future<void> cacheChats(List<ChatModel> chats);
  
  /// الحصول على قائمة رسائل محادثة محددة المخزنة محلياً
  Future<List<ChatMessageModel>> getCachedChatMessages(String chatId);
  
  /// تخزين قائمة رسائل محادثة محددة محلياً
  Future<void> cacheChatMessages(String chatId, List<ChatMessageModel> messages);
  
  /// إضافة رسالة جديدة إلى المحادثة
  Future<ChatMessageModel> addMessageToChat(ChatMessageModel message);
  
  /// تحديث حالة قراءة الرسائل
  Future<bool> markMessagesAsRead(String chatId);
  
  /// حذف محادثة
  Future<bool> deleteChat(String chatId);
}

class ChatLocalDataSourceImpl implements ChatLocalDataSource {
  final SharedPreferences sharedPreferences;
  final Uuid uuid = const Uuid();
  
  static const String CACHED_CHATS = 'CACHED_CHATS';
  static const String CACHED_MESSAGES_PREFIX = 'CACHED_MESSAGES_';
  
  ChatLocalDataSourceImpl({required this.sharedPreferences});
  
  @override
  Future<List<ChatModel>> getCachedChats() async {
    final jsonString = sharedPreferences.getString(CACHED_CHATS);
    if (jsonString != null) {
      try {
        final jsonList = json.decode(jsonString) as List<dynamic>;
        return jsonList.map((json) => ChatModel.fromJson(json)).toList();
      } catch (e) {
        throw ServerException(message: 'خطأ في تحميل المحادثات: $e');
      }
    } else {
      // إرجاع قائمة محادثات وهمية للاختبار
      return _getDummyChats();
    }
  }
  
  @override
  Future<void> cacheChats(List<ChatModel> chats) async {
    try {
      final jsonList = chats.map((chat) => chat.toJson()).toList();
      await sharedPreferences.setString(CACHED_CHATS, json.encode(jsonList));
    } catch (e) {
      throw ServerException(message: 'خطأ في حفظ المحادثات: $e');
    }
  }
  
  @override
  Future<List<ChatMessageModel>> getCachedChatMessages(String chatId) async {
    final key = CACHED_MESSAGES_PREFIX + chatId;
    final jsonString = sharedPreferences.getString(key);
    if (jsonString != null) {
      try {
        final jsonList = json.decode(jsonString) as List<dynamic>;
        return jsonList.map((json) => ChatMessageModel.fromJson(json)).toList();
      } catch (e) {
        throw ServerException(message: 'خطأ في تحميل الرسائل: $e');
      }
    } else {
      // إرجاع قائمة رسائل وهمية للاختبار
      return _getDummyMessages(chatId);
    }
  }
  
  @override
  Future<void> cacheChatMessages(String chatId, List<ChatMessageModel> messages) async {
    try {
      final key = CACHED_MESSAGES_PREFIX + chatId;
      final jsonList = messages.map((message) => message.toJson()).toList();
      await sharedPreferences.setString(key, json.encode(jsonList));
    } catch (e) {
      throw ServerException(message: 'خطأ في حفظ الرسائل: $e');
    }
  }
  
  @override
  Future<ChatMessageModel> addMessageToChat(ChatMessageModel message) async {
    try {
      final chatId = _getChatIdFromMessage(message);
      final messages = await getCachedChatMessages(chatId);
      
      // إضافة الرسالة الجديدة
      messages.add(message);
      
      // تحديث الرسائل المخزنة
      await cacheChatMessages(chatId, messages);
      
      // تحديث المحادثة نفسها
      await _updateChatWithLastMessage(chatId, message);
      
      return message;
    } catch (e) {
      throw ServerException(message: 'خطأ في إضافة الرسالة: $e');
    }
  }
  
  @override
  Future<bool> markMessagesAsRead(String chatId) async {
    try {
      final messages = await getCachedChatMessages(chatId);
      
      // تحديث حالة القراءة لجميع الرسائل
      final updatedMessages = messages.map((message) {
        if (!message.isRead) {
          return message.copyWith(isRead: true);
        }
        return message;
      }).toList();
      
      // حفظ الرسائل المحدثة
      await cacheChatMessages(chatId, updatedMessages);
      
      // تحديث المحادثة لإزالة علامة وجود رسائل غير مقروءة
      await _updateChatReadStatus(chatId);
      
      return true;
    } catch (e) {
      throw ServerException(message: 'خطأ في تحديث حالة القراءة: $e');
    }
  }
  
  @override
  Future<bool> deleteChat(String chatId) async {
    try {
      // حذف المحادثة من القائمة
      final chats = await getCachedChats();
      final updatedChats = chats.where((chat) => chat.id != chatId).toList();
      await cacheChats(updatedChats);
      
      // حذف رسائل المحادثة
      final key = CACHED_MESSAGES_PREFIX + chatId;
      await sharedPreferences.remove(key);
      
      return true;
    } catch (e) {
      throw ServerException(message: 'خطأ في حذف المحادثة: $e');
    }
  }
  
  // الدوال المساعدة الخاصة
  
  /// الحصول على معرف المحادثة من رسالة
  String _getChatIdFromMessage(ChatMessageModel message) {
    return '${message.senderId}_${message.receiverId}';
  }
  
  /// تحديث المحادثة بآخر رسالة
  Future<void> _updateChatWithLastMessage(String chatId, ChatMessageModel message) async {
    final chats = await getCachedChats();
    
    // البحث عن المحادثة المتطابقة
    final chatIndex = chats.indexWhere((chat) => chat.id == chatId);
    
    if (chatIndex >= 0) {
      // تحديث المحادثة الموجودة
      final chat = chats[chatIndex];
      final updatedChat = chat.copyWith(
        lastMessage: message.content,
        lastMessageTime: message.timestamp,
        hasUnreadMessages: true,
        unreadCount: chat.unreadCount + 1,
      );
      
      // تحديث قائمة المحادثات
      chats[chatIndex] = updatedChat;
      await cacheChats(chats);
    }
  }
  
  /// تحديث حالة قراءة المحادثة
  Future<void> _updateChatReadStatus(String chatId) async {
    final chats = await getCachedChats();
    
    // البحث عن المحادثة المتطابقة
    final chatIndex = chats.indexWhere((chat) => chat.id == chatId);
    
    if (chatIndex >= 0) {
      // تحديث المحادثة الموجودة
      final updatedChat = chats[chatIndex].copyWith(
        hasUnreadMessages: false,
        unreadCount: 0,
      );
      
      // تحديث قائمة المحادثات
      chats[chatIndex] = updatedChat;
      await cacheChats(chats);
    }
  }
  
  // بيانات وهمية للاختبار
  
  List<ChatModel> _getDummyChats() {
    return [
      ChatModel(
        id: 'chat1',
        otherUserId: 'w1',
        otherUserName: 'أحمد محمد',
        otherUserImageUrl: 'https://example.com/profile1.jpg',
        lastMessage: 'شكراً على خدمتك السريعة',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
        hasUnreadMessages: true,
        unreadCount: 1,
        orderId: '1001',
        serviceName: 'سباكة',
      ),
      ChatModel(
        id: 'chat2',
        otherUserId: 'w2',
        otherUserName: 'خالد عبدالله',
        otherUserImageUrl: 'https://example.com/profile2.jpg',
        lastMessage: 'سأصل خلال ساعة',
        lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
        hasUnreadMessages: false,
        unreadCount: 0,
        orderId: '1002',
        serviceName: 'كهرباء',
      ),
    ];
  }
  
  List<ChatMessageModel> _getDummyMessages(String chatId) {
    if (chatId == 'chat1') {
      return [
        ChatMessageModel(
          id: 'm1',
          content: 'مرحباً، أنا بحاجة إلى إصلاح تسرب المياه في المطبخ',
          senderId: 'c1',
          receiverId: 'w1',
          orderId: '1001',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'm2',
          content: 'مرحباً، سأكون متواجد في العنوان غداً في الساعة 10 صباحاً',
          senderId: 'w1',
          receiverId: 'c1',
          orderId: '1001',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'm3',
          content: 'تم إصلاح التسرب. هل هناك أي شيء آخر تحتاجه؟',
          senderId: 'w1',
          receiverId: 'c1',
          orderId: '1001',
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'm4',
          content: 'شكراً على خدمتك السريعة',
          senderId: 'c1',
          receiverId: 'w1',
          orderId: '1001',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          isRead: false,
        ),
      ];
    } else if (chatId == 'chat2') {
      return [
        ChatMessageModel(
          id: 'm5',
          content: 'مرحباً، أريد تركيب مصابيح LED في غرفة المعيشة',
          senderId: 'c1',
          receiverId: 'w2',
          orderId: '1002',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'm6',
          content: 'مرحباً، يمكنني القيام بذلك. ما هو العنوان؟',
          senderId: 'w2',
          receiverId: 'c1',
          orderId: '1002',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 23)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'm7',
          content: 'الرياض، حي الملقا، شارع الأمير محمد بن سلمان',
          senderId: 'c1',
          receiverId: 'w2',
          orderId: '1002',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 22)),
          isRead: true,
        ),
        ChatMessageModel(
          id: 'm8',
          content: 'سأصل خلال ساعة',
          senderId: 'w2',
          receiverId: 'c1',
          orderId: '1002',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          isRead: true,
        ),
      ];
    }
    return [];
  }
} 