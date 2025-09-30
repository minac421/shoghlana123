import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/document_repository.dart';
import 'document_state.dart';

class DocumentCubit extends Cubit<DocumentState> {
  final DocumentRepository documentRepository;
  
  DocumentCubit({required this.documentRepository}) 
      : super(const DocumentState());
  
  /// رفع مستند جديد
  Future<void> uploadDocument({
    required String userId,
    required String type,
    required File file,
  }) async {
    emit(state.copyWith(
      status: DocumentStatus.uploading,
      uploadProgress: 0.0,
    ));
    
    // محاكاة تقدم الرفع
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
      emit(state.copyWith(uploadProgress: i / 10));
    }
    
    final result = await documentRepository.uploadDocument(
      userId: userId,
      type: type,
      file: file,
    );
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: DocumentStatus.uploadError,
        errorMessage: failure.message,
      )),
      (document) {
        final updatedDocuments = [...state.documents, document];
        emit(state.copyWith(
          status: DocumentStatus.uploadSuccess,
          documents: updatedDocuments,
          selectedDocument: document,
        ));
      },
    );
  }
  
  /// الحصول على جميع مستندات المستخدم
  Future<void> getUserDocuments(String userId) async {
    emit(state.copyWith(status: DocumentStatus.loading));
    
    final result = await documentRepository.getUserDocuments(userId);
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: DocumentStatus.error,
        errorMessage: failure.message,
      )),
      (documents) => emit(state.copyWith(
        status: DocumentStatus.loaded,
        documents: documents,
      )),
    );
  }
  
  /// تحديث حالة التحقق من المستند
  Future<void> updateDocumentVerification({
    required String documentId,
    required bool isVerified,
    String? notes,
  }) async {
    emit(state.copyWith(status: DocumentStatus.verifying));
    
    final result = await documentRepository.updateDocumentVerification(
      documentId: documentId,
      isVerified: isVerified,
      notes: notes,
    );
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: DocumentStatus.verifyError,
        errorMessage: failure.message,
      )),
      (document) {
        final documentIndex = state.documents.indexWhere((d) => d.id == document.id);
        if (documentIndex != -1) {
          final updatedDocuments = [...state.documents];
          updatedDocuments[documentIndex] = document;
          
          emit(state.copyWith(
            status: DocumentStatus.verifySuccess,
            documents: updatedDocuments,
            selectedDocument: document,
          ));
        }
      },
    );
  }
  
  /// حذف مستند
  Future<void> deleteDocument(String documentId) async {
    emit(state.copyWith(status: DocumentStatus.deleting));
    
    final result = await documentRepository.deleteDocument(documentId);
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: DocumentStatus.deleteError,
        errorMessage: failure.message,
      )),
      (success) {
        final updatedDocuments = state.documents.where((d) => d.id != documentId).toList();
        emit(state.copyWith(
          status: DocumentStatus.deleteSuccess,
          documents: updatedDocuments,
          selectedDocument: null,
        ));
      },
    );
  }
  
  /// تحديد مستند معين
  void selectDocument(String documentId) {
    final document = state.documents.firstWhere(
      (d) => d.id == documentId,
      orElse: () => state.documents.first,
    );
    
    emit(state.copyWith(selectedDocument: document));
  }
  
  /// إعادة تعيين حالة المستندات
  void resetDocumentState() {
    emit(const DocumentState());
  }
} 