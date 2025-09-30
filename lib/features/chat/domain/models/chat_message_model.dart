import 'package:equatable/equatable.dart';

enum MessageType {
  text,
  image,
  location,
}

class ChatMessageModel extends Equatable {
  final String id;
  final String content; // نص الرسالة أو رابط الصورة
  final String senderId; // معرف المرسل
  final String receiverId; // معرف المستلم
  final String? orderId; // معرف الطلب المرتبط (إن وجد)
  final DateTime timestamp; // وقت الإرسال
  final bool isRead; // هل تمت قراءة الرسالة
  final MessageType type; // نوع الرسالة (نص، صورة، موقع)
  final double? latitude; // إحداثي خط العرض (في حالة الموقع)
  final double? longitude; // إحداثي خط الطول (في حالة الموقع)
  final String? imageUrl;

  const ChatMessageModel({
    required this.id,
    required this.content,
    required this.senderId,
    required this.receiverId,
    this.orderId,
    required this.timestamp,
    this.isRead = false,
    this.type = MessageType.text,
    this.latitude,
    this.longitude,
    this.imageUrl,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      content: json['content'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      orderId: json['orderId'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['isRead'] as bool? ?? false,
      type: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => MessageType.text,
      ),
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'senderId': senderId,
      'receiverId': receiverId,
      'orderId': orderId,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'type': type.toString().split('.').last,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrl': imageUrl,
    };
  }

  ChatMessageModel copyWith({
    String? id,
    String? content,
    String? senderId,
    String? receiverId,
    String? orderId,
    DateTime? timestamp,
    bool? isRead,
    MessageType? type,
    double? latitude,
    double? longitude,
    String? imageUrl,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      content: content ?? this.content,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      orderId: orderId ?? this.orderId,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        content,
        senderId,
        receiverId,
        orderId,
        timestamp,
        isRead,
        type,
        latitude,
        longitude,
        imageUrl,
      ];

  bool get isTextMessage => type == MessageType.text;
  bool get isImageMessage => type == MessageType.image;
  bool get isLocationMessage => type == MessageType.location;
} 