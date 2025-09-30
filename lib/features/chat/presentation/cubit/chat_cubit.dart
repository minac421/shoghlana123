import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/models/chat_model.dart';
import '../../domain/models/chat_message_model.dart';
import '../../domain/usecases/get_chats_usecase.dart';
import '../../domain/usecases/get_chat_messages_usecase.dart';
import '../../domain/usecases/send_text_message_usecase.dart';
import '../../domain/usecases/send_image_message_usecase.dart';
import '../../domain/usecases/send_location_message_usecase.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final GetChatsUseCase _getChatsUseCase;
  final GetChatMessagesUseCase _getChatMessagesUseCase;
  final SendTextMessageUseCase _sendTextMessageUseCase;
  final SendImageMessageUseCase _sendImageMessageUseCase;
  final SendLocationMessageUseCase _sendLocationMessageUseCase;
  
  ChatCubit({
    required GetChatsUseCase getChatsUseCase,
    required GetChatMessagesUseCase getChatMessagesUseCase,
    required SendTextMessageUseCase sendTextMessageUseCase,
    required SendImageMessageUseCase sendImageMessageUseCase,
    required SendLocationMessageUseCase sendLocationMessageUseCase,
  }) : _getChatsUseCase = getChatsUseCase,
       _getChatMessagesUseCase = getChatMessagesUseCase,
       _sendTextMessageUseCase = sendTextMessageUseCase,
       _sendImageMessageUseCase = sendImageMessageUseCase,
       _sendLocationMessageUseCase = sendLocationMessageUseCase,
       super(const ChatState());
  
  // تحميل قائمة المحادثات
  Future<void> loadChats() async {
    try {
      emit(state.copyWith(
        chatsStatus: ChatStatus.loading,
        errorMessage: null,
      ));
      
      final result = await _getChatsUseCase(NoParams());
      
      result.fold(
        (failure) => emit(state.copyWith(
          chatsStatus: ChatStatus.error,
          errorMessage: failure.message,
        )),
        (chats) => emit(state.copyWith(
          chatsStatus: ChatStatus.loaded,
          chats: chats,
        )),
      );
    } catch (e) {
      emit(state.copyWith(
        chatsStatus: ChatStatus.error,
        errorMessage: 'خطأ غير متوقع: ${e.toString()}',
      ));
    }
  }
  
  // اختيار محادثة وتحميل رسائلها
  Future<void> selectChat(ChatModel chat) async {
    try {
      // تحديث حالة المحادثة المحددة
      emit(state.copyWith(
        messagesStatus: ChatStatus.loading,
        currentChatId: chat.id,
        otherUserId: chat.otherUserId,
        otherUserName: chat.otherUserName,
        orderId: chat.orderId,
        serviceName: chat.serviceName,
        errorMessage: null,
      ));
      
      // تحميل رسائل المحادثة
      final result = await _getChatMessagesUseCase(
        ChatMessagesParams(chatId: chat.id)
      );
      
      result.fold(
        (failure) => emit(state.copyWith(
          messagesStatus: ChatStatus.error,
          errorMessage: failure.message,
        )),
        (messages) => emit(state.copyWith(
          messagesStatus: ChatStatus.loaded,
          messages: messages,
        )),
      );
      
      // تحديث حالة قراءة المحادثة في قائمة المحادثات
      if (chat.hasUnreadMessages) {
        final updatedChats = List<ChatModel>.from(state.chats);
        final chatIndex = updatedChats.indexWhere((c) => c.id == chat.id);
        
        if (chatIndex >= 0) {
          updatedChats[chatIndex] = chat.copyWith(
            hasUnreadMessages: false,
            unreadCount: 0,
          );
          
          emit(state.copyWith(chats: updatedChats));
        }
      }
    } catch (e) {
      emit(state.copyWith(
        messagesStatus: ChatStatus.error,
        errorMessage: 'خطأ غير متوقع: ${e.toString()}',
      ));
    }
  }
  
  // إرسال رسالة نصية
  Future<void> sendTextMessage(String message) async {
    if (message.trim().isEmpty || state.otherUserId == null) return;
    
    try {
      emit(state.copyWith(
        isSending: true,
        errorMessage: null,
      ));
      
      final result = await _sendTextMessageUseCase(
        SendTextMessageParams(
          receiverId: state.otherUserId!,
          message: message,
          orderId: state.orderId,
        ),
      );
      
      result.fold(
        (failure) => emit(state.copyWith(
          isSending: false,
          errorMessage: failure.message,
        )),
        (sentMessage) {
          final updatedMessages = List<ChatMessageModel>.from(state.messages)
            ..add(sentMessage);
          
          final updatedChats = List<ChatModel>.from(state.chats);
          final chatIndex = updatedChats.indexWhere(
            (chat) => chat.id == state.currentChatId
          );
          
          if (chatIndex >= 0) {
            updatedChats[chatIndex] = updatedChats[chatIndex].copyWith(
              lastMessage: message,
              lastMessageTime: DateTime.now(),
            );
          }
          
          emit(state.copyWith(
            isSending: false,
            messages: updatedMessages,
            chats: updatedChats,
          ));
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isSending: false,
        errorMessage: 'خطأ غير متوقع: ${e.toString()}',
      ));
    }
  }
  
  // إرسال صورة
  Future<void> sendImageMessage(String imagePath) async {
    if (state.otherUserId == null) return;
    
    try {
      emit(state.copyWith(
        isSending: true,
        errorMessage: null,
      ));
      
      final result = await _sendImageMessageUseCase(
        SendImageMessageParams(
          receiverId: state.otherUserId!,
          imagePath: imagePath,
          orderId: state.orderId,
        ),
      );
      
      result.fold(
        (failure) => emit(state.copyWith(
          isSending: false,
          errorMessage: failure.message,
        )),
        (sentMessage) {
          final updatedMessages = List<ChatMessageModel>.from(state.messages)
            ..add(sentMessage);
          
          final updatedChats = List<ChatModel>.from(state.chats);
          final chatIndex = updatedChats.indexWhere(
            (chat) => chat.id == state.currentChatId
          );
          
          if (chatIndex >= 0) {
            updatedChats[chatIndex] = updatedChats[chatIndex].copyWith(
              lastMessage: 'صورة',
              lastMessageTime: DateTime.now(),
            );
          }
          
          emit(state.copyWith(
            isSending: false,
            messages: updatedMessages,
            chats: updatedChats,
          ));
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isSending: false,
        errorMessage: 'خطأ غير متوقع: ${e.toString()}',
      ));
    }
  }
  
  // إرسال موقع
  Future<void> sendLocationMessage() async {
    if (state.otherUserId == null) return;
    
    try {
      emit(state.copyWith(
        isSending: true,
        errorMessage: null,
      ));
      
      // التحقق من صلاحيات الموقع
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requestPermission = await Geolocator.requestPermission();
        if (requestPermission == LocationPermission.denied) {
          emit(state.copyWith(
            isSending: false,
            errorMessage: 'تم رفض الوصول إلى الموقع',
          ));
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        emit(state.copyWith(
          isSending: false,
          errorMessage: 'تم رفض الوصول إلى الموقع بشكل دائم. يرجى تفعيله من إعدادات الجهاز',
        ));
        return;
      }
      
      // الحصول على الموقع الحالي
      final position = await Geolocator.getCurrentPosition();
      
      final result = await _sendLocationMessageUseCase(
        SendLocationMessageParams(
          receiverId: state.otherUserId!,
          latitude: position.latitude,
          longitude: position.longitude,
          orderId: state.orderId,
        ),
      );
      
      result.fold(
        (failure) => emit(state.copyWith(
          isSending: false,
          errorMessage: failure.message,
        )),
        (sentMessage) {
          final updatedMessages = List<ChatMessageModel>.from(state.messages)
            ..add(sentMessage);
          
          final updatedChats = List<ChatModel>.from(state.chats);
          final chatIndex = updatedChats.indexWhere(
            (chat) => chat.id == state.currentChatId
          );
          
          if (chatIndex >= 0) {
            updatedChats[chatIndex] = updatedChats[chatIndex].copyWith(
              lastMessage: 'موقع',
              lastMessageTime: DateTime.now(),
            );
          }
          
          emit(state.copyWith(
            isSending: false,
            messages: updatedMessages,
            chats: updatedChats,
          ));
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isSending: false,
        errorMessage: 'خطأ غير متوقع: ${e.toString()}',
      ));
    }
  }
  
  // مسح رسالة الخطأ
  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }
} 