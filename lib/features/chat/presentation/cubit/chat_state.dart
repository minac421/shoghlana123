import 'package:equatable/equatable.dart';

import '../../domain/models/chat_message_model.dart';
import '../../domain/models/chat_model.dart';

enum ChatStatus {
  initial,
  loading,
  loaded,
  error,
}

class ChatState extends Equatable {
  // حالة قائمة المحادثات
  final ChatStatus chatsStatus;
  final List<ChatModel> chats;
  
  // حالة محادثة محددة ورسائلها
  final ChatStatus messagesStatus;
  final String? currentChatId;
  final List<ChatMessageModel> messages;
  
  // معلومات المستخدم الآخر في المحادثة الحالية
  final String? otherUserId;
  final String? otherUserName;
  
  // معلومات خاصة بالطلب المرتبط (إن وجد)
  final String? orderId;
  final String? serviceName;
  
  // رسالة الخطأ
  final String? errorMessage;
  
  // حالة إرسال الرسائل
  final bool isSending;
  
  const ChatState({
    this.chatsStatus = ChatStatus.initial,
    this.messagesStatus = ChatStatus.initial,
    this.chats = const [],
    this.messages = const [],
    this.currentChatId,
    this.otherUserId,
    this.otherUserName,
    this.orderId,
    this.serviceName,
    this.isSending = false,
    this.errorMessage,
  });
  
  bool get isChatsLoading => chatsStatus == ChatStatus.loading;
  bool get isMessagesLoading => messagesStatus == ChatStatus.loading;
  
  ChatState copyWith({
    ChatStatus? chatsStatus,
    ChatStatus? messagesStatus,
    List<ChatModel>? chats,
    List<ChatMessageModel>? messages,
    String? currentChatId,
    String? otherUserId,
    String? otherUserName,
    String? orderId,
    String? serviceName,
    bool? isSending,
    String? errorMessage,
  }) {
    return ChatState(
      chatsStatus: chatsStatus ?? this.chatsStatus,
      messagesStatus: messagesStatus ?? this.messagesStatus,
      chats: chats ?? this.chats,
      messages: messages ?? this.messages,
      currentChatId: currentChatId ?? this.currentChatId,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      orderId: orderId ?? this.orderId,
      serviceName: serviceName ?? this.serviceName,
      isSending: isSending ?? this.isSending,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
  
  @override
  List<Object?> get props => [
    chatsStatus,
    chats,
    messagesStatus,
    currentChatId,
    messages,
    otherUserId,
    otherUserName,
    orderId,
    serviceName,
    errorMessage,
    isSending,
  ];
} 