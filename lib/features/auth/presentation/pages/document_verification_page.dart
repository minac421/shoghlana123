import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shoglana/core/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../domain/models/document_model.dart';
import '../cubit/document_cubit.dart';
import '../cubit/document_state.dart';
import '../../../../injection_container.dart' as di;

class DocumentVerificationPage extends StatefulWidget {
  final String userId;
  final String userName;

  const DocumentVerificationPage({
    Key? key,
    required this.userId,
    required this.userName,
  }) : super(key: key);

  @override
  State<DocumentVerificationPage> createState() =>
      _DocumentVerificationPageState();
}

class _DocumentVerificationPageState extends State<DocumentVerificationPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<DocumentCubit>(
      create: (context) => di.sl<DocumentCubit>()..getUserDocuments(widget.userId),
      child: Scaffold(
        appBar: AppBar(
          title: Text('التحقق من المستندات'),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: BlocBuilder<DocumentCubit, DocumentState>(
          builder: (context, state) {
            if (state.status == DocumentStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state.status == DocumentStatus.error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage ?? 'حدث خطأ في تحميل المستندات',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context
                            .read<DocumentCubit>()
                            .getUserDocuments(widget.userId);
                      },
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            } else if (state.documents.isEmpty) {
              return const Center(
                child: Text(
                  'لا توجد مستندات لهذا المستخدم',
                  style: TextStyle(fontSize: 16),
                ),
              );
            } else {
              return _buildDocumentsList(state.documents);
            }
          },
        ),
      ),
    );
  }

  Widget _buildDocumentsList(List<DocumentModel> documents) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: documents.length,
      itemBuilder: (context, index) {
        final document = documents[index];
        return _buildDocumentCard(document);
      },
    );
  }

  Widget _buildDocumentCard(DocumentModel document) {
    String statusText;
    Color statusColor;

    if (document.isVerified) {
      statusText = 'تم التحقق';
      statusColor = Colors.green;
    } else {
      statusText = 'في انتظار التحقق';
      statusColor = Colors.orange;
    }

    String documentTypeText;
    IconData documentIcon;

    switch (document.type) {
      case 'profile_picture':
        documentTypeText = 'الصورة الشخصية';
        documentIcon = Icons.person;
        break;
      case 'id_card':
        documentTypeText = 'بطاقة الهوية';
        documentIcon = Icons.credit_card;
        break;
      case 'certificate':
        documentTypeText = 'شهادة';
        documentIcon = Icons.school;
        break;
      case 'work_permit':
        documentTypeText = 'تصريح عمل';
        documentIcon = Icons.work;
        break;
      case 'work_sample':
        documentTypeText = 'نموذج عمل';
        documentIcon = Icons.home_repair_service;
        break;
      default:
        documentTypeText = 'مستند';
        documentIcon = Icons.description;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
      ),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // صورة المستند
          ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimensions.borderRadius),
            ),
            child: Image.file(
              // في الإنتاج، سيكون هذا URL لصورة مخزنة في Firebase Storage أو خدمة مماثلة
              File(document.filePath),
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.broken_image,
                    size: 64,
                    color: Colors.grey,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // نوع المستند
                Row(
                  children: [
                    Icon(documentIcon, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      documentTypeText,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // حالة التحقق
                Row(
                  children: [
                    Icon(
                      document.isVerified
                          ? Icons.verified_user
                          : Icons.pending_actions,
                      color: statusColor,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // تاريخ الرفع
                Text(
                  'تاريخ الرفع: ${_formatDate(document.uploadDate)}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                if (document.verificationDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'تاريخ التحقق: ${_formatDate(document.verificationDate!)}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
                if (document.notes != null && document.notes!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'ملاحظات:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    document.notes!,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 14,
                    ),
                  ),
                ],
                // فقط المشرفين يمكنهم الوصول إلى أزرار التحقق (في الإنتاج)
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _verifyDocument(document.id, true),
                        icon: const Icon(Icons.check_circle),
                        label: const Text('قبول'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showRejectDialog(document.id),
                        icon: const Icon(Icons.cancel),
                        label: const Text('رفض'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showRejectDialog(String documentId) async {
    final notesController = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سبب الرفض'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(
            hintText: 'يرجى كتابة سبب رفض المستند...',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _verifyDocument(documentId, false, notes: notesController.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('رفض'),
          ),
        ],
      ),
    );
  }

  void _verifyDocument(String documentId, bool isVerified, {String? notes}) {
    context.read<DocumentCubit>().updateDocumentVerification(
          documentId: documentId,
          isVerified: isVerified,
          notes: notes,
        );
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month}/${date.day}';
  }
} 