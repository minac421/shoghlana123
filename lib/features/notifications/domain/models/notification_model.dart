import 'package:equatable/equatable.dart';

enum NotificationType {
  order,     // إشعارات متعلقة بالطلبات
  message,   // إشعارات المراسلات
  promotion, // إشعارات العروض والتخفيضات
  system,    // إشعارات النظام
}

class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationType type;
  final String? imageUrl;
  final String? actionLink;
  final bool isRead;
  final Map<String, dynamic>? data;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.type,
    this.imageUrl,
    this.actionLink,
    this.isRead = false,
    this.data,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdAt,
    NotificationType? type,
    String? imageUrl,
    String? actionLink,
    bool? isRead,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
      actionLink: actionLink ?? this.actionLink,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      type: _parseNotificationType(json['type'] as String),
      imageUrl: json['imageUrl'] as String?,
      actionLink: json['actionLink'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      data: json['data'] != null ? Map<String, dynamic>.from(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'type': type.toString().split('.').last,
      'imageUrl': imageUrl,
      'actionLink': actionLink,
      'isRead': isRead,
      'data': data,
    };
  }

  static NotificationType _parseNotificationType(String type) {
    switch (type) {
      case 'order':
        return NotificationType.order;
      case 'message':
        return NotificationType.message;
      case 'promotion':
        return NotificationType.promotion;
      case 'system':
      default:
        return NotificationType.system;
    }
  }

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        createdAt,
        type,
        imageUrl,
        actionLink,
        isRead,
        data,
      ];
} 