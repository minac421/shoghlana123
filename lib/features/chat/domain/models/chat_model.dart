import 'package:equatable/equatable.dart';

class ChatModel extends Equatable {
  final String id; // معرف المحادثة
  final String otherUserId; // معرف المستخدم الآخر
  final String otherUserName; // اسم المستخدم الآخر
  final String? otherUserImageUrl; // صورة المستخدم الآخر
  final String? lastMessage; // آخر رسالة في المحادثة
  final DateTime lastMessageTime; // وقت آخر رسالة
  final bool hasUnreadMessages; // هل توجد رسائل غير مقروءة
  final int unreadCount; // عدد الرسائل غير المقروءة
  final String? orderId; // معرف الطلب المرتبط (إن وجد)
  final String? serviceName; // اسم الخدمة المرتبطة (إن وجدت)

  const ChatModel({
    required this.id,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserImageUrl,
    this.lastMessage,
    required this.lastMessageTime,
    this.hasUnreadMessages = false,
    this.unreadCount = 0,
    this.orderId,
    this.serviceName,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      otherUserId: json['otherUserId'] as String,
      otherUserName: json['otherUserName'] as String,
      otherUserImageUrl: json['otherUserImageUrl'] as String?,
      lastMessage: json['lastMessage'] as String?,
      lastMessageTime: DateTime.parse(json['lastMessageTime'] as String),
      hasUnreadMessages: json['hasUnreadMessages'] as bool? ?? false,
      unreadCount: json['unreadCount'] as int? ?? 0,
      orderId: json['orderId'] as String?,
      serviceName: json['serviceName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'otherUserId': otherUserId,
      'otherUserName': otherUserName,
      'otherUserImageUrl': otherUserImageUrl,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime.toIso8601String(),
      'hasUnreadMessages': hasUnreadMessages,
      'unreadCount': unreadCount,
      'orderId': orderId,
      'serviceName': serviceName,
    };
  }

  ChatModel copyWith({
    String? id,
    String? otherUserId,
    String? otherUserName,
    String? otherUserImageUrl,
    String? lastMessage,
    DateTime? lastMessageTime,
    bool? hasUnreadMessages,
    int? unreadCount,
    String? orderId,
    String? serviceName,
  }) {
    return ChatModel(
      id: id ?? this.id,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserImageUrl: otherUserImageUrl ?? this.otherUserImageUrl,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      hasUnreadMessages: hasUnreadMessages ?? this.hasUnreadMessages,
      unreadCount: unreadCount ?? this.unreadCount,
      orderId: orderId ?? this.orderId,
      serviceName: serviceName ?? this.serviceName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        otherUserId,
        otherUserName,
        otherUserImageUrl,
        lastMessage,
        lastMessageTime,
        hasUnreadMessages,
        unreadCount,
        orderId,
        serviceName,
      ];
} 