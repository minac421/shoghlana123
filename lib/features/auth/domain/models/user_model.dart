import 'package:equatable/equatable.dart';

enum UserType {
  client,
  worker,
  delivery,
  admin,
  super_admin,
}

class UserModel extends Equatable {
  final String id;
  final String name;
  final String? email;
  final String phone;
  final String? imageUrl;
  final UserType type;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String>? permissions;

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    required this.phone,
    this.imageUrl,
    required this.type,
    this.createdAt,
    this.updatedAt,
    this.permissions,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String,
      imageUrl: json['imageUrl'] as String?,
      type: UserType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => UserType.client,
      ),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : null,
      permissions: json['permissions'] != null 
          ? List<String>.from(json['permissions'] as List<dynamic>) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'imageUrl': imageUrl,
      'type': type.toString().split('.').last,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'permissions': permissions,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? imageUrl,
    UserType? type,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? permissions,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      permissions: permissions ?? this.permissions,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        imageUrl,
        type,
        createdAt,
        updatedAt,
        permissions,
      ];

  bool get isClient => type == UserType.client;
  bool get isWorker => type == UserType.worker;
  bool get isDelivery => type == UserType.delivery;
  bool get isAdmin => type == UserType.admin;
  bool get isSuperAdmin => type == UserType.super_admin;

  bool hasPermission(String permission) {
    if (isSuperAdmin) return true;
    return permissions?.contains(permission) ?? false;
  }
} 