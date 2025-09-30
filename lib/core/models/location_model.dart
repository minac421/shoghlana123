import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart' as osm;

/// نموذج بيانات الموقع
class LocationModel extends Equatable {
  final double latitude;
  final double longitude;
  final String? address;
  final String? governorate;
  final String? district;
  final String? landmark;
  final String? details;

  const LocationModel({
    required this.latitude,
    required this.longitude,
    this.address,
    this.governorate,
    this.district,
    this.landmark,
    this.details,
  });
  
  // تحويل الموقع إلى LatLng لخرائط OSM
  osm.LatLng toOsmLatLng() => osm.LatLng(latitude, longitude);
  
  // تحويل الموقع إلى LatLng عامة
  osm.LatLng toLatLng() => osm.LatLng(latitude, longitude);
  
  // تحويل LatLng من OSM إلى LocationModel
  static LocationModel fromOsmLatLng(osm.LatLng osmLatLng, {String? address}) {
    return LocationModel(
      latitude: osmLatLng.latitude,
      longitude: osmLatLng.longitude,
      address: address,
    );
  }

  // الحصول على العنوان الكامل
  String get fullAddress {
    final parts = [
      details,
      landmark,
      district,
      governorate,
    ].where((part) => part != null && part.isNotEmpty).toList();
    
    return parts.isNotEmpty ? parts.join(', ') : address ?? '';
  }

  // تحويل النموذج إلى Map
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'governorate': governorate,
      'district': district,
      'landmark': landmark,
      'details': details,
    };
  }

  // إنشاء نموذج من Map
  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      address: json['address'],
      governorate: json['governorate'],
      district: json['district'],
      landmark: json['landmark'],
      details: json['details'],
    );
  }

  // نسخ النموذج مع تعديل بعض الخصائص
  LocationModel copyWith({
    double? latitude,
    double? longitude,
    String? address,
    String? governorate,
    String? district,
    String? landmark,
    String? details,
  }) {
    return LocationModel(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      governorate: governorate ?? this.governorate,
      district: district ?? this.district,
      landmark: landmark ?? this.landmark,
      details: details ?? this.details,
    );
  }

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    address,
    governorate,
    district,
    landmark,
    details,
  ];
} 