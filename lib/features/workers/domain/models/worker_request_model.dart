import 'package:equatable/equatable.dart';

class WorkerRequestModel extends Equatable {
  final String id;
  final String clientId;
  final String clientName;
  final String service;
  final String address;
  final DateTime createdAt;
  final double distance;
  final String status;
  final String description;
  final double price;
  final double? locationLat;
  final double? locationLng;
  final String? clientPhone;

  const WorkerRequestModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.service,
    required this.address,
    required this.createdAt,
    required this.distance,
    required this.status,
    required this.description,
    required this.price,
    this.locationLat,
    this.locationLng,
    this.clientPhone,
  });

  factory WorkerRequestModel.fromJson(Map<String, dynamic> json) {
    return WorkerRequestModel(
      id: json['id'],
      clientId: json['client_id'],
      clientName: json['client_name'],
      service: json['service'],
      address: json['address'],
      createdAt: DateTime.parse(json['created_at']),
      distance: json['distance'].toDouble(),
      status: json['status'],
      description: json['description'],
      price: json['price'].toDouble(),
      locationLat: json['location_lat']?.toDouble(),
      locationLng: json['location_lng']?.toDouble(),
      clientPhone: json['client_phone'],
    );
  }

  // Factory method for Supabase data (snake_case fields)
  factory WorkerRequestModel.fromSupabase(Map<String, dynamic> data) {
    try {
      return WorkerRequestModel(
        id: data['id'] ?? '',
        clientId: data['client_id'] ?? '',
        clientName: data['client_name'] ?? 'عميل غير محدد',
        service: data['service_name'] ??
            data['title'] ??
            data['category'] ??
            'خدمة غير محددة',
        address:
            data['location'] ?? data['location_address'] ?? 'عنوان غير محدد',
        createdAt: DateTime.parse(
            data['created_at'] ?? DateTime.now().toIso8601String()),
        distance: 0.0, // سيتم حسابها لاحقاً بناءً على الموقع
        status: data['status'] ?? 'pending',
        description: data['description'] ?? 'لا يوجد وصف',
        price: (data['price'] ?? 0).toDouble(),
        locationLat: data['location_lat']?.toDouble(),
        locationLng: data['location_lng']?.toDouble(),
        clientPhone: data['client_phone'],
      );
    } catch (e) {
      print('❌ خطأ في تحويل بيانات الطلب: $e');
      print('📊 البيانات المستلمة: $data');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'client_name': clientName,
      'service': service,
      'address': address,
      'created_at': createdAt.toIso8601String(),
      'distance': distance,
      'status': status,
      'description': description,
      'price': price,
      'location_lat': locationLat,
      'location_lng': locationLng,
      'client_phone': clientPhone,
    };
  }

  // وقت مضى بصيغة سهلة القراءة (مثلاً: "منذ 15 دقيقة")
  String get timeAgo {
    final difference = DateTime.now().difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 30) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return '${createdAt.year}-${createdAt.month}-${createdAt.day}';
    }
  }

  // نسخة محدثة من النموذج
  WorkerRequestModel copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? service,
    String? address,
    DateTime? createdAt,
    double? distance,
    String? status,
    String? description,
    double? price,
    double? locationLat,
    double? locationLng,
    String? clientPhone,
  }) {
    return WorkerRequestModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      service: service ?? this.service,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      distance: distance ?? this.distance,
      status: status ?? this.status,
      description: description ?? this.description,
      price: price ?? this.price,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      clientPhone: clientPhone ?? this.clientPhone,
    );
  }

  @override
  List<Object?> get props => [
        id,
        clientId,
        clientName,
        service,
        address,
        createdAt,
        distance,
        status,
        description,
        price,
        locationLat,
        locationLng,
        clientPhone,
      ];
}
