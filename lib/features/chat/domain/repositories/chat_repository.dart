import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../models/chat_model.dart';
import '../models/chat_message_model.dart';

abstract class ChatRepository {
  /// الحصول على قائمة المحادثات للمستخدم الحالي
  Future<Either<Failure, List<ChatModel>>> getChats();
  
  /// الحصول على رسائل محادثة محددة
  Future<Either<Failure, List<ChatMessageModel>>> getChatMessages(String chatId);
  
  /// إرسال رسالة نصية
  Future<Either<Failure, ChatMessageModel>> sendTextMessage({
    required String receiverId,
    required String message,
    String? orderId,
  });
  
  /// إرسال رسالة صورة
  Future<Either<Failure, ChatMessageModel>> sendImageMessage({
    required String receiverId,
    required String imagePath,
    String? orderId,
  });
  
  /// إرسال رسالة موقع
  Future<Either<Failure, ChatMessageModel>> sendLocationMessage({
    required String receiverId,
    required double latitude,
    required double longitude,
    String? orderId,
  });
  
  /// تحديث حالة قراءة الرسائل
  Future<Either<Failure, bool>> markMessagesAsRead(String chatId);
  
  /// حذف محادثة
  Future<Either<Failure, bool>> deleteChat(String chatId);
  
  /// إنشاء محادثة جديدة (مثلاً عند بدء طلب جديد)
  Future<Either<Failure, ChatModel>> createNewChat(
    String otherUserId, 
    {String? orderId, String? serviceName}
  );
} 