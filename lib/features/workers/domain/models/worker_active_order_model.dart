import 'package:equatable/equatable.dart';

class WorkerActiveOrderModel extends Equatable {
  final String id;
  final String clientId;
  final String clientName;
  final String service;
  final String address;
  final DateTime startedAt;
  final String status;
  final String description;
  final double price;
  final String? clientPhone;
  final List<String> notes;
  final List<String> images;
  final Duration totalTime;

  const WorkerActiveOrderModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.service,
    required this.address,
    required this.startedAt,
    required this.status,
    required this.description,
    required this.price,
    this.clientPhone,
    this.notes = const [],
    this.images = const [],
    required this.totalTime,
  });

  factory WorkerActiveOrderModel.fromJson(Map<String, dynamic> json) {
    return WorkerActiveOrderModel(
      id: json['id'],
      clientId: json['client_id'],
      clientName: json['client_name'],
      service: json['service'],
      address: json['address'],
      startedAt: DateTime.parse(json['started_at']),
      status: json['status'],
      description: json['description'],
      price: json['price'].toDouble(),
      clientPhone: json['client_phone'],
      notes:
          json['notes'] != null ? List<String>.from(json['notes']) : const [],
      images:
          json['images'] != null ? List<String>.from(json['images']) : const [],
      totalTime: Duration(seconds: json['total_time_seconds'] ?? 0),
    );
  }

  // Factory method for Supabase data
  factory WorkerActiveOrderModel.fromSupabase(Map<String, dynamic> data) {
    return WorkerActiveOrderModel(
      id: data['id'],
      clientId: data['client_id'],
      clientName: data['client_name'] ?? '',
      service: data['service_name'] ?? data['service'] ?? '',
      address: data['location'] ?? data['address'] ?? '',
      startedAt: DateTime.parse(
          data['accepted_date'] ?? data['started_date'] ?? data['created_at']),
      status: data['status'],
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      clientPhone: data['client_phone'],
      notes: data['notes'] != null ? [data['notes']] : const [],
      images:
          data['images'] != null ? List<String>.from(data['images']) : const [],
      totalTime:
          const Duration(seconds: 0), // سيتم حسابها لاحقاً من time_trackings
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'client_name': clientName,
      'service': service,
      'address': address,
      'started_at': startedAt.toIso8601String(),
      'status': status,
      'description': description,
      'price': price,
      'client_phone': clientPhone,
      'notes': notes,
      'images': images,
      'total_time_seconds': totalTime.inSeconds,
    };
  }

  // وقت العمل بصيغة سهلة القراءة (مثلاً: "ساعتان و 15 دقيقة")
  String get formattedTotalTime {
    final hours = totalTime.inHours;
    final minutes = totalTime.inMinutes.remainder(60);

    if (hours == 0) {
      return '$minutes دقيقة';
    } else if (hours == 1) {
      return 'ساعة ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    } else if (hours == 2) {
      return 'ساعتان ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    } else if (hours >= 3 && hours <= 10) {
      return '$hours ساعات ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    } else {
      return '$hours ساعة ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    }
  }

  // وقت مضى بصيغة سهلة القراءة (مثلاً: "منذ ساعتين")
  String get timeAgo {
    final difference = DateTime.now().difference(startedAt);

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
      return '${startedAt.year}-${startedAt.month}-${startedAt.day}';
    }
  }

  // حالة الطلب بصيغة مقروءة
  String get statusText {
    switch (status) {
      case 'accepted':
        return 'تم قبول الطلب';
      case 'on_the_way':
        return 'في الطريق';
      case 'arrived':
        return 'وصل للموقع';
      case 'in_progress':
        return 'قيد التنفيذ';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      default:
        return 'غير معروف';
    }
  }

  // نسخة محدثة من النموذج
  WorkerActiveOrderModel copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? service,
    String? address,
    DateTime? startedAt,
    String? status,
    String? description,
    double? price,
    String? clientPhone,
    List<String>? notes,
    List<String>? images,
    Duration? totalTime,
  }) {
    return WorkerActiveOrderModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      service: service ?? this.service,
      address: address ?? this.address,
      startedAt: startedAt ?? this.startedAt,
      status: status ?? this.status,
      description: description ?? this.description,
      price: price ?? this.price,
      clientPhone: clientPhone ?? this.clientPhone,
      notes: notes ?? this.notes,
      images: images ?? this.images,
      totalTime: totalTime ?? this.totalTime,
    );
  }

  @override
  List<Object?> get props => [
        id,
        clientId,
        clientName,
        service,
        address,
        startedAt,
        status,
        description,
        price,
        clientPhone,
        notes,
        images,
        totalTime,
      ];
}
