import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/failures.dart';
// import '../../../../core/errors/exceptions.dart';
import '../../domain/models/chat_message_model.dart';
import '../../domain/models/chat_model.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositorySupabase implements ChatRepository {
  final SupabaseClient supabaseClient;
  final Uuid uuid = const Uuid();

  ChatRepositorySupabase({required this.supabaseClient});

  @override
  Future<Either<Failure, List<ChatModel>>> getChats() async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      final List<dynamic> data = await supabaseClient
          .from('chats')
          .select('''
            id,
            order_id,
            participant_1,
            participant_2,
            last_message,
            last_message_at,
            created_at,
            participant_1_user:users!chats_participant_1_fkey(id, name, avatar_url),
            participant_2_user:users!chats_participant_2_fkey(id, name, avatar_url)
          ''')
          .or('participant_1.eq.$currentUserId,participant_2.eq.$currentUserId')
          .order('last_message_at', ascending: false);

      final chats = data.map((item) {
        // تحديد المستخدم الآخر في المحادثة
        final isParticipant1 = item['participant_1'] == currentUserId;
        final otherUser = isParticipant1
            ? item['participant_2_user']
            : item['participant_1_user'];

        return ChatModel(
          id: item['id'],
          otherUserId: otherUser['id'],
          otherUserName: otherUser['name'] ?? 'مستخدم',
          otherUserImageUrl: otherUser['avatar_url'],
          lastMessage: item['last_message'] ?? '',
          lastMessageTime: item['last_message_at'] != null
              ? DateTime.parse(item['last_message_at'])
              : DateTime.now(),
          hasUnreadMessages: false, // سيتم تحديثها لاحقاً
          unreadCount: 0, // سيتم تحديثها لاحقاً
          orderId: item['order_id'],
          serviceName: null, // يمكن إضافتها من جدول الطلبات
        );
      }).toList();

      return Right(chats);
    } catch (e) {
      return Left(ServerFailure('فشل في جلب المحادثات: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ChatMessageModel>>> getChatMessages(
      String chatId) async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      // التحقق من أن المستخدم مشارك في المحادثة + جلب order_id
      final chatData = await supabaseClient
          .from('chats')
          .select('participant_1, participant_2, order_id')
          .eq('id', chatId)
          .single();

      if (chatData['participant_1'] != currentUserId &&
          chatData['participant_2'] != currentUserId) {
        return Left(ServerFailure('غير مسموح بالوصول لهذه المحادثة'));
      }

      final List<dynamic> data =
          await supabaseClient.from('messages').select('''
            id,
            chat_id,
            sender_id,
            content,
            message_type,
            file_url,
            is_read,
            created_at,
            sender:users!messages_sender_id_fkey(id, name, avatar_url)
          ''').eq('chat_id', chatId).order('created_at', ascending: true);

      // تحديد الطرف الآخر في المحادثة لحساب المستلم
      final String otherUserId = chatData['participant_1'] == currentUserId
          ? chatData['participant_2']
          : chatData['participant_1'];

      final messages = data
          .map((item) {
            final String senderId = item['sender_id'];
            final String receiverId =
                senderId == currentUserId ? otherUserId : currentUserId;
            return ChatMessageModel(
              id: item['id'],
              senderId: senderId,
              receiverId: receiverId,
              orderId: chatData['order_id'],
              content: item['content'] ?? '',
              type: _getMessageType(item['message_type']),
              isRead: item['is_read'] ?? false,
              timestamp: DateTime.parse(item['created_at']),
            );
          })
          .toList()
          .cast<ChatMessageModel>();

      // تحديث حالة قراءة الرسائل
      await _markMessagesAsRead(chatId, currentUserId);

      return Right(messages);
    } catch (e) {
      return Left(ServerFailure('فشل في جلب الرسائل: $e'));
    }
  }

  @override
  Future<Either<Failure, ChatMessageModel>> sendTextMessage({
    required String receiverId,
    required String message,
    String? orderId,
  }) async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      // البحث عن محادثة موجودة أو إنشاء جديدة
      final chatResult =
          await _getOrCreateChat(currentUserId, receiverId, orderId);
      if (chatResult.isLeft()) {
        return Left((chatResult as Left).value);
      }
      final chatId = (chatResult as Right).value;

      // إرسال الرسالة
      final messageData = await supabaseClient.from('messages').insert({
        'chat_id': chatId,
        'sender_id': currentUserId,
        'content': message,
        'message_type': 'text',
      }).select('''
            id,
            chat_id,
            sender_id,
            content,
            message_type,
            file_url,
            is_read,
            created_at,
            sender:users!messages_sender_id_fkey(id, name, avatar_url)
          ''').single();

      // تحديث آخر رسالة في المحادثة
      await supabaseClient.from('chats').update({
        'last_message': message,
        'last_message_at': DateTime.now().toIso8601String(),
      }).eq('id', chatId);

      final sentMessage = ChatMessageModel(
        id: messageData['id'],
        senderId: messageData['sender_id'],
        receiverId: receiverId, // من بارامترات الدالة
        orderId: orderId, // من بارامترات الدالة
        content: messageData['content'],
        type: MessageType.text,
        isRead: false,
        timestamp: DateTime.parse(messageData['created_at']),
      );

      return Right(sentMessage);
    } catch (e) {
      return Left(ServerFailure('فشل في إرسال الرسالة: $e'));
    }
  }

  @override
  Future<Either<Failure, ChatMessageModel>> sendImageMessage({
    required String receiverId,
    required String imagePath,
    String? orderId,
  }) async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      // رفع الصورة إلى Storage
      final fileName = '${uuid.v4()}.jpg';
      await supabaseClient.storage
          .from(SupabaseConfig.chatImagesBucket)
          .upload(fileName, File(imagePath));

      final imageUrl = supabaseClient.storage
          .from(SupabaseConfig.chatImagesBucket)
          .getPublicUrl(fileName);

      // البحث عن محادثة موجودة أو إنشاء جديدة
      final chatResult =
          await _getOrCreateChat(currentUserId, receiverId, orderId);
      if (chatResult.isLeft()) {
        return Left((chatResult as Left).value);
      }
      final chatId = (chatResult as Right).value;

      // إرسال الرسالة
      final messageData = await supabaseClient.from('messages').insert({
        'chat_id': chatId,
        'sender_id': currentUserId,
        'content': 'صورة',
        'message_type': 'image',
        'file_url': imageUrl,
      }).select('''
            id,
            chat_id,
            sender_id,
            content,
            message_type,
            file_url,
            is_read,
            created_at,
            sender:users!messages_sender_id_fkey(id, name, avatar_url)
          ''').single();

      // تحديث آخر رسالة في المحادثة
      await supabaseClient.from('chats').update({
        'last_message': 'صورة',
        'last_message_at': DateTime.now().toIso8601String(),
      }).eq('id', chatId);

      final sentMessage = ChatMessageModel(
        id: messageData['id'],
        senderId: messageData['sender_id'],
        receiverId: receiverId, // من بارامترات الدالة
        orderId: orderId, // من بارامترات الدالة
        content: messageData['content'],
        type: MessageType.image,
        isRead: false,
        timestamp: DateTime.parse(messageData['created_at']),
        imageUrl: imageUrl,
      );

      return Right(sentMessage);
    } catch (e) {
      return Left(ServerFailure('فشل في إرسال الصورة: $e'));
    }
  }

  @override
  Future<Either<Failure, ChatMessageModel>> sendLocationMessage({
    required String receiverId,
    required double latitude,
    required double longitude,
    String? orderId,
  }) async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      final locationContent = 'الموقع: $latitude, $longitude';

      // البحث عن محادثة موجودة أو إنشاء جديدة
      final chatResult =
          await _getOrCreateChat(currentUserId, receiverId, orderId);
      if (chatResult.isLeft()) {
        return Left((chatResult as Left).value);
      }
      final chatId = (chatResult as Right).value;

      // إرسال الرسالة
      final messageData = await supabaseClient.from('messages').insert({
        'chat_id': chatId,
        'sender_id': currentUserId,
        'content': locationContent,
        'message_type': 'location',
      }).select('''
            id,
            chat_id,
            sender_id,
            content,
            message_type,
            file_url,
            is_read,
            created_at,
            sender:users!messages_sender_id_fkey(id, name, avatar_url)
          ''').single();

      // تحديث آخر رسالة في المحادثة
      await supabaseClient.from('chats').update({
        'last_message': 'موقع',
        'last_message_at': DateTime.now().toIso8601String(),
      }).eq('id', chatId);

      final sentMessage = ChatMessageModel(
        id: messageData['id'],
        senderId: messageData['sender_id'],
        receiverId: receiverId, // من بارامترات الدالة
        orderId: orderId, // من بارامترات الدالة
        content: messageData['content'],
        type: MessageType.location,
        isRead: false,
        timestamp: DateTime.parse(messageData['created_at']),
        latitude: latitude,
        longitude: longitude,
      );

      return Right(sentMessage);
    } catch (e) {
      return Left(ServerFailure('فشل في إرسال الموقع: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> markMessagesAsRead(String chatId) async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      await _markMessagesAsRead(chatId, currentUserId);
      return Right(true);
    } catch (e) {
      return Left(ServerFailure('فشل في تحديث حالة القراءة: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteChat(String chatId) async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      // التحقق من أن المستخدم مشارك في المحادثة
      final chatData = await supabaseClient
          .from('chats')
          .select('participant_1, participant_2')
          .eq('id', chatId)
          .single();

      if (chatData['participant_1'] != currentUserId &&
          chatData['participant_2'] != currentUserId) {
        return Left(ServerFailure('غير مسموح بحذف هذه المحادثة'));
      }

      // حذف المحادثة (سيتم حذف الرسائل تلقائياً بسبب CASCADE)
      await supabaseClient.from('chats').delete().eq('id', chatId);

      return Right(true);
    } catch (e) {
      return Left(ServerFailure('فشل في حذف المحادثة: $e'));
    }
  }

  @override
  Future<Either<Failure, ChatModel>> createNewChat(
    String otherUserId, {
    String? orderId,
    String? serviceName,
  }) async {
    try {
      final currentUserId = supabaseClient.auth.currentUser?.id;
      if (currentUserId == null) {
        return Left(ServerFailure('المستخدم غير مسجل الدخول'));
      }

      // التحقق من وجود محادثة مسبقة
      final existingChat = await supabaseClient
          .from('chats')
          .select('id')
          .or('and(participant_1.eq.$currentUserId,participant_2.eq.$otherUserId),and(participant_1.eq.$otherUserId,participant_2.eq.$currentUserId)')
          .maybeSingle();

      if (existingChat != null) {
        return Left(ServerFailure('المحادثة موجودة مسبقاً'));
      }

      // إنشاء محادثة جديدة
      final chatData = await supabaseClient.from('chats').insert({
        'participant_1': currentUserId,
        'participant_2': otherUserId,
        'order_id': orderId,
      }).select('''
            id,
            order_id,
            participant_1,
            participant_2,
            last_message,
            last_message_at,
            created_at,
            participant_2_user:users!chats_participant_2_fkey(id, name, avatar_url)
          ''').single();

      final chat = ChatModel(
        id: chatData['id'],
        orderId: chatData['order_id'],
        otherUserId: chatData['participant_2'],
        otherUserName: chatData['participant_2_user']['name'] ?? 'مستخدم',
        otherUserImageUrl: chatData['participant_2_user']['avatar_url'],
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        hasUnreadMessages: false,
        unreadCount: 0,
        serviceName: serviceName,
      );

      return Right(chat);
    } catch (e) {
      return Left(ServerFailure('فشل في إنشاء المحادثة: $e'));
    }
  }

  // Helper methods
  Future<Either<Failure, String>> _getOrCreateChat(
    String currentUserId,
    String otherUserId,
    String? orderId,
  ) async {
    try {
      // البحث عن محادثة موجودة
      final existingChat = await supabaseClient
          .from('chats')
          .select('id')
          .or('and(participant_1.eq.$currentUserId,participant_2.eq.$otherUserId),and(participant_1.eq.$otherUserId,participant_2.eq.$currentUserId)')
          .maybeSingle();

      if (existingChat != null) {
        return Right(existingChat['id']);
      }

      // إنشاء محادثة جديدة
      final newChat = await supabaseClient
          .from('chats')
          .insert({
            'participant_1': currentUserId,
            'participant_2': otherUserId,
            'order_id': orderId,
          })
          .select('id')
          .single();

      return Right(newChat['id']);
    } catch (e) {
      return Left(ServerFailure('فشل في إنشاء أو العثور على المحادثة: $e'));
    }
  }

  Future<void> _markMessagesAsRead(String chatId, String currentUserId) async {
    await supabaseClient
        .from('messages')
        .update({'is_read': true})
        .eq('chat_id', chatId)
        .neq('sender_id', currentUserId)
        .eq('is_read', false);
  }

  MessageType _getMessageType(String? type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'location':
        return MessageType.location;
      default:
        return MessageType.text;
    }
  }
}
