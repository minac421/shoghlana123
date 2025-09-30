import 'package:equatable/equatable.dart';

import '../../domain/models/document_model.dart';

enum DocumentStatus {
  initial,
  loading,
  loaded,
  error,
  uploading,
  uploadSuccess,
  uploadError,
  verifying,
  verifySuccess,
  verifyError,
  deleting,
  deleteSuccess,
  deleteError,
}

class DocumentState extends Equatable {
  final DocumentStatus status;
  final List<DocumentModel> documents;
  final DocumentModel? selectedDocument;
  final String? errorMessage;
  final double? uploadProgress;

  const DocumentState({
    this.status = DocumentStatus.initial,
    this.documents = const [],
    this.selectedDocument,
    this.errorMessage,
    this.uploadProgress,
  });

  DocumentState copyWith({
    DocumentStatus? status,
    List<DocumentModel>? documents,
    DocumentModel? selectedDocument,
    String? errorMessage,
    double? uploadProgress,
  }) {
    return DocumentState(
      status: status ?? this.status,
      documents: documents ?? this.documents,
      selectedDocument: selectedDocument ?? this.selectedDocument,
      errorMessage: errorMessage ?? this.errorMessage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }

  @override
  List<Object?> get props => [
        status,
        documents,
        selectedDocument,
        errorMessage,
        uploadProgress,
      ];
} 