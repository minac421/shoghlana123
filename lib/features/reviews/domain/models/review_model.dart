import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  final String id;
  final String orderId;
  final String clientId;
  final String workerId;
  final String clientName;
  final String? clientImageUrl;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final List<String> images;
  final String? serviceType;

  const ReviewModel({
    required this.id,
    required this.orderId,
    required this.clientId,
    required this.workerId,
    required this.clientName,
    this.clientImageUrl,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.images = const [],
    this.serviceType,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      orderId: json['order_id'],
      clientId: json['client_id'],
      workerId: json['worker_id'],
      clientName: json['client_name'],
      clientImageUrl: json['client_image_url'],
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at']),
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      serviceType: json['service_type'],
    );
  }

  // Factory method for Supabase data
  factory ReviewModel.fromSupabase(Map<String, dynamic> data) {
    return ReviewModel(
      id: data['id'],
      orderId: data['order_id'],
      clientId: data['client_id'],
      workerId: data['worker_id'],
      clientName: data['client_name'],
      clientImageUrl: data['client_image_url'],
      rating: (data['rating'] as num).toDouble(),
      comment: data['comment'],
      createdAt: DateTime.parse(data['created_at']),
      images: data['images'] != null ? List<String>.from(data['images']) : [],
      serviceType: data['service_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'client_id': clientId,
      'worker_id': workerId,
      'client_name': clientName,
      'client_image_url': clientImageUrl,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
      'images': images,
      'service_type': serviceType,
    };
  }

  // نسخة محدثة من النموذج
  ReviewModel copyWith({
    String? id,
    String? orderId,
    String? clientId,
    String? workerId,
    String? clientName,
    String? clientImageUrl,
    double? rating,
    String? comment,
    DateTime? createdAt,
    List<String>? images,
    String? serviceType,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      clientId: clientId ?? this.clientId,
      workerId: workerId ?? this.workerId,
      clientName: clientName ?? this.clientName,
      clientImageUrl: clientImageUrl ?? this.clientImageUrl,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      images: images ?? this.images,
      serviceType: serviceType ?? this.serviceType,
    );
  }

  // وصف الوقت بصيغة سهلة القراءة (مثلاً: "منذ 3 أيام")
  String get timeAgo {
    final difference = DateTime.now().difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      if (difference.inHours == 1) {
        return 'منذ ساعة';
      } else if (difference.inHours == 2) {
        return 'منذ ساعتين';
      } else if (difference.inHours >= 3 && difference.inHours <= 10) {
        return 'منذ ${difference.inHours} ساعات';
      } else {
        return 'منذ ${difference.inHours} ساعة';
      }
    } else if (difference.inDays < 30) {
      if (difference.inDays == 1) {
        return 'منذ يوم';
      } else if (difference.inDays == 2) {
        return 'منذ يومين';
      } else if (difference.inDays >= 3 && difference.inDays <= 10) {
        return 'منذ ${difference.inDays} أيام';
      } else {
        return 'منذ ${difference.inDays} يوم';
      }
    } else {
      final month = createdAt.month;
      final day = createdAt.day;
      final year = createdAt.year;
      return '$day/$month/$year';
    }
  }

  @override
  List<Object?> get props => [
        id,
        orderId,
        clientId,
        workerId,
        clientName,
        clientImageUrl,
        rating,
        comment,
        createdAt,
        images,
        serviceType,
      ];
}
