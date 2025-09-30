import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../domain/models/document_model.dart';

abstract class DocumentRepository {
  /// رفع مستند جديد
  Future<Either<Failure, DocumentModel>> uploadDocument({
    required String userId,
    required String type,
    required File file,
  });
  
  /// الحصول على جميع مستندات المستخدم
  Future<Either<Failure, List<DocumentModel>>> getUserDocuments(String userId);
  
  /// تحديث حالة التحقق من المستند
  Future<Either<Failure, DocumentModel>> updateDocumentVerification({
    required String documentId,
    required bool isVerified,
    String? notes,
  });
  
  /// حذف مستند
  Future<Either<Failure, bool>> deleteDocument(String documentId);
}

class DocumentRepositoryImpl implements DocumentRepository {
  final Uuid _uuid = const Uuid();
  
  // مؤقتًا، سنقوم بتخزين المستندات في الذاكرة
  final List<DocumentModel> _documents = [];
  
  @override
  Future<Either<Failure, DocumentModel>> uploadDocument({
    required String userId,
    required String type,
    required File file,
  }) async {
    try {
      // في التطبيق الفعلي، ستقوم برفع المستند إلى خدمة تخزين مثل Firebase Storage
      // هنا نقوم فقط بتخزين بيانات المستند محليًا للتجربة
      
      final fileName = file.path.split('/').last;
      
      final document = DocumentModel(
        id: _uuid.v4(),
        userId: userId,
        type: type,
        filePath: file.path,
        fileName: fileName,
        isVerified: false,
        uploadDate: DateTime.now(),
      );
      
      _documents.add(document);
      
      return Right(document);
    } catch (e) {
      return Left(ServerFailure('فشل في رفع المستند: $e'));
    }
  }
  
  @override
  Future<Either<Failure, List<DocumentModel>>> getUserDocuments(String userId) async {
    try {
      final userDocuments = _documents.where((doc) => doc.userId == userId).toList();
      return Right(userDocuments);
    } catch (e) {
      return Left(ServerFailure('فشل في الحصول على المستندات: $e'));
    }
  }
  
  @override
  Future<Either<Failure, DocumentModel>> updateDocumentVerification({
    required String documentId,
    required bool isVerified,
    String? notes,
  }) async {
    try {
      final index = _documents.indexWhere((doc) => doc.id == documentId);
      
      if (index == -1) {
        return Left(ServerFailure('المستند غير موجود'));
      }
      
      final updatedDocument = _documents[index].copyWith(
        isVerified: isVerified,
        notes: notes,
        verificationDate: DateTime.now(),
      );
      
      _documents[index] = updatedDocument;
      
      return Right(updatedDocument);
    } catch (e) {
      return Left(ServerFailure('فشل في تحديث حالة التحقق: $e'));
    }
  }
  
  @override
  Future<Either<Failure, bool>> deleteDocument(String documentId) async {
    try {
      final index = _documents.indexWhere((doc) => doc.id == documentId);
      
      if (index == -1) {
        return Left(ServerFailure('المستند غير موجود'));
      }
      
      _documents.removeAt(index);
      
      // في التطبيق الفعلي، ستقوم أيضًا بحذف الملف من خدمة التخزين
      
      return const Right(true);
    } catch (e) {
      return Left(ServerFailure('فشل في حذف المستند: $e'));
    }
  }
} 