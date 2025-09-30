import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shoglana/core/theme/app_theme.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../domain/models/document_model.dart';
import '../cubit/document_cubit.dart';
import '../cubit/document_state.dart';

class DocumentUploadWidget extends StatefulWidget {
  final String userId;
  final String documentType;
  final String title;
  final String description;
  final IconData icon;
  final bool isRequired;
  final Function(DocumentModel) onDocumentUploaded;

  const DocumentUploadWidget({
    Key? key,
    required this.userId,
    required this.documentType,
    required this.title,
    required this.description,
    required this.icon,
    this.isRequired = false,
    required this.onDocumentUploaded,
  }) : super(key: key);

  @override
  State<DocumentUploadWidget> createState() => _DocumentUploadWidgetState();
}

class _DocumentUploadWidgetState extends State<DocumentUploadWidget> {
  File? _selectedFile;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _errorMessage;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return BlocListener<DocumentCubit, DocumentState>(
      listener: (context, state) {
        if (state.status == DocumentStatus.uploading) {
          setState(() {
            _isUploading = true;
            _uploadProgress = state.uploadProgress ?? 0.0;
          });
        } else if (state.status == DocumentStatus.uploadSuccess) {
          setState(() {
            _isUploading = false;
            _errorMessage = null;
          });
          
          // إخطار الصفحة الأم بنجاح الرفع
          if (state.selectedDocument != null) {
            widget.onDocumentUploaded(state.selectedDocument!);
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم رفع المستند بنجاح'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state.status == DocumentStatus.uploadError) {
          setState(() {
            _isUploading = false;
            _errorMessage = state.errorMessage;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_errorMessage ?? 'حدث خطأ أثناء رفع المستند'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان المستند ووصفه
              Row(
                children: [
                  Icon(widget.icon, color: AppTheme.primaryColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.isRequired)
                              const Text(
                                ' *',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
                        const SizedBox(height: 4),
              Text(
                widget.description,
                style: TextStyle(
                            fontSize: 13,
                  color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // عرض الصورة المختارة أو زر الاختيار
              if (_selectedFile != null)
                Stack(
                  children: [
                    // الصورة المختارة
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
                      child: Image.file(
                        _selectedFile!,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    
                    // زر حذف الصورة
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.white),
                          onPressed: () {
                            setState(() {
                              _selectedFile = null;
                            });
                          },
                          iconSize: 20,
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(),
          ),
        ),
      ),
                  ],
                )
              else
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
        children: [
                                                Icon(
                          Icons.cloud_upload_outlined,
                          size: 48,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'انقر لاختيار صورة',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'يمكنك التقاط صورة أو اختيارها من المعرض',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                          textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
                ),
              
              // عرض شريط التقدم أثناء الرفع
              if (_isUploading)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Row(
        children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
          const SizedBox(width: 8),
                        Text(
                          'جارٍ رفع المستند... ${(_uploadProgress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _uploadProgress,
          backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
        ),
                  ],
                ),
              
              // عرض رسالة الخطأ إذا وجدت
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 13,
            ),
          ),
        ),
              
              // أزرار الرفع والإلغاء
              if (_selectedFile != null && !_isUploading)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedFile = null;
                          });
                        },
            style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
                        child: const Text('إلغاء'),
        ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _uploadDocument,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('رفع المستند'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // اختيار صورة من المعرض أو الكاميرا
  Future<void> _pickImage() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر مصدر الصورة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('الكاميرا'),
              onTap: () {
                Navigator.pop(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('معرض الصور'),
              onTap: () {
                Navigator.pop(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final pickedFile = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
      maxHeight: 1200,
    );

    if (pickedFile == null) return;

    setState(() {
      _selectedFile = File(pickedFile.path);
      _errorMessage = null;
    });
  }

  // رفع المستند إلى الخادم
  void _uploadDocument() {
    if (_selectedFile == null) {
      setState(() {
        _errorMessage = 'يرجى اختيار صورة أولاً';
      });
      return;
    }
    
      context.read<DocumentCubit>().uploadDocument(
        userId: widget.userId,
        type: widget.documentType,
        file: _selectedFile!,
      );
  }
} 