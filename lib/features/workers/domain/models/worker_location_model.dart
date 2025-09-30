import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart' as osm;
import '../../../../core/utils/latlng_helper.dart';

/// نموذج بيانات موقع الصنايعي
class WorkerLocationModel extends Equatable {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String? address;
  final bool isActive;
  final double? accuracy;
  final double? heading;
  final double? speed;

  const WorkerLocationModel({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.address,
    this.isActive = true,
    this.accuracy,
    this.heading,
    this.speed,
  });

  // تحويل الموقع إلى LatLng للخرائط OSM
  osm.LatLng toOsmLatLng() => osm.LatLng(latitude, longitude);

  // تحويل الموقع إلى LatLng للخرائط OSM باستخدام المساعد
  osm.LatLng toLatLng() => LatLngHelper.create(latitude, longitude);

  // إنشاء نموذج من Map
  factory WorkerLocationModel.fromJson(Map<String, dynamic> json) {
    return WorkerLocationModel(
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      address: json['address'],
      isActive: json['is_active'] ?? true,
      accuracy: json['accuracy']?.toDouble(),
      heading: json['heading']?.toDouble(),
      speed: json['speed']?.toDouble(),
    );
  }

  // Factory method for Supabase data
  factory WorkerLocationModel.fromSupabase(Map<String, dynamic> data) {
    return WorkerLocationModel(
      latitude: data['latitude']?.toDouble() ?? 0.0,
      longitude: data['longitude']?.toDouble() ?? 0.0,
      timestamp: data['timestamp'] != null
          ? DateTime.parse(data['timestamp'])
          : DateTime.now(),
      address: data['address'],
      isActive: data['is_active'] ?? true,
      accuracy: data['accuracy']?.toDouble(),
      heading: data['heading']?.toDouble(),
      speed: data['speed']?.toDouble(),
    );
  }

  // تحويل النموذج إلى Map
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'address': address,
      'is_active': isActive,
      'accuracy': accuracy,
      'heading': heading,
      'speed': speed,
    };
  }

  // نسخ النموذج مع تعديل بعض الخصائص
  WorkerLocationModel copyWith({
    double? latitude,
    double? longitude,
    DateTime? timestamp,
    String? address,
    bool? isActive,
    double? accuracy,
    double? heading,
    double? speed,
  }) {
    return WorkerLocationModel(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timestamp: timestamp ?? this.timestamp,
      address: address ?? this.address,
      isActive: isActive ?? this.isActive,
      accuracy: accuracy ?? this.accuracy,
      heading: heading ?? this.heading,
      speed: speed ?? this.speed,
    );
  }

  @override
  List<Object?> get props => [
        latitude,
        longitude,
        timestamp,
        address,
        isActive,
        accuracy,
        heading,
        speed,
      ];
}
