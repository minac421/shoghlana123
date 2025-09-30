import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String type; // worker or client
  final String token;
  final String? profileImage;
  final String? bio;
  final double? rating;
  final int? completedOrders;
  final String? address;
  final double? latitude;
  final double? longitude;
  final List<String>? specializations;
  final Map<String, dynamic>? additionalInfo;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.type,
    required this.token,
    this.profileImage,
    this.bio,
    this.rating,
    this.completedOrders,
    this.address,
    this.latitude,
    this.longitude,
    this.specializations,
    this.additionalInfo,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        type,
        token,
        profileImage,
        bio,
        rating,
        completedOrders,
        address,
        latitude,
        longitude,
        specializations,
        additionalInfo,
      ];

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? type,
    String? token,
    String? profileImage,
    String? bio,
    double? rating,
    int? completedOrders,
    String? address,
    double? latitude,
    double? longitude,
    List<String>? specializations,
    Map<String, dynamic>? additionalInfo,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      token: token ?? this.token,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      rating: rating ?? this.rating,
      completedOrders: completedOrders ?? this.completedOrders,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      specializations: specializations ?? this.specializations,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'type': type,
      'token': token,
      'profileImage': profileImage,
      'bio': bio,
      'rating': rating,
      'completedOrders': completedOrders,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'specializations': specializations,
      'additionalInfo': additionalInfo,
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      type: json['type'] ?? 'client',
      token: json['token'] ?? '',
      profileImage: json['profileImage'],
      bio: json['bio'],
      rating: json['rating'] != null
          ? double.parse(json['rating'].toString())
          : null,
      completedOrders: json['completedOrders'],
      address: json['address'],
      latitude: json['latitude'] != null
          ? double.parse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.parse(json['longitude'].toString())
          : null,
      specializations: json['specializations'] != null
          ? List<String>.from(json['specializations'])
          : null,
      additionalInfo: json['additionalInfo'],
    );
  }

  static AuthUser empty() {
    return const AuthUser(
      id: '',
      name: '',
      email: '',
      phone: '',
      type: 'client',
      token: '',
    );
  }

  bool get isEmpty => id.isEmpty;
  bool get isNotEmpty => id.isNotEmpty;
  bool get isWorker => type == 'worker';
  bool get isClient => type == 'client';
  bool get isAdmin => type == 'admin';
  bool get isSuperAdmin => type == 'super_admin';
  bool get isDelivery => type == 'delivery';

  // إضافة property جديد للتحقق من المستخدمين الذين يحتاجون اختيار نوع
  bool get needsUserTypeSelection => type == 'pending_selection';
}
