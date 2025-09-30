import 'package:flutter/foundation.dart';

/// نموذج لتخزين بيانات المستندات المرفوعة
class DocumentModel {
  final String id;
  final String userId;
  final String type; // نوع المستند (هوية، رخصة، شهادة، إلخ)
  final String filePath; // مسار الملف
  final String fileName; // اسم الملف
  final bool isVerified; // حالة التحقق
  final String? notes; // ملاحظات حول المستند
  final DateTime uploadDate; // تاريخ الرفع
  final DateTime? verificationDate; // تاريخ التحقق

  DocumentModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.filePath,
    required this.fileName,
    this.isVerified = false,
    this.notes,
    required this.uploadDate,
    this.verificationDate,
  });

  // نسخ النموذج مع تحديث القيم
  DocumentModel copyWith({
    String? id,
    String? userId,
    String? type,
    String? filePath,
    String? fileName,
    bool? isVerified,
    String? notes,
    DateTime? uploadDate,
    DateTime? verificationDate,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      isVerified: isVerified ?? this.isVerified,
      notes: notes ?? this.notes,
      uploadDate: uploadDate ?? this.uploadDate,
      verificationDate: verificationDate ?? this.verificationDate,
    );
  }

  // تحويل النموذج إلى Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'file_path': filePath,
      'file_name': fileName,
      'is_verified': isVerified,
      'notes': notes,
      'upload_date': uploadDate.toIso8601String(),
      'verification_date': verificationDate?.toIso8601String(),
    };
  }

  // إنشاء نموذج من Map
  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'],
      userId: json['user_id'],
      type: json['type'],
      filePath: json['file_path'],
      fileName: json['file_name'],
      isVerified: json['is_verified'] ?? false,
      notes: json['notes'],
      uploadDate: DateTime.parse(json['upload_date']),
      verificationDate: json['verification_date'] != null 
        ? DateTime.parse(json['verification_date']) 
        : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is DocumentModel &&
        other.id == id &&
        other.userId == userId &&
        other.type == type &&
        other.filePath == filePath &&
        other.fileName == fileName &&
        other.isVerified == isVerified &&
        other.notes == notes &&
        other.uploadDate == uploadDate &&
        other.verificationDate == verificationDate;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        type.hashCode ^
        filePath.hashCode ^
        fileName.hashCode ^
        isVerified.hashCode ^
        notes.hashCode ^
        uploadDate.hashCode ^
        verificationDate.hashCode;
  }
} 