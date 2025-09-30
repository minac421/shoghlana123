import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import '../../domain/models/review_model.dart';
import '../cubit/review_cubit.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';

class AddReviewPage extends StatefulWidget {
  final String orderId;
  final String workerId;
  final String workerName;
  final String? serviceType;
  final ReviewModel? existingReview; // إذا كان تعديل تقييم موجود
  
  const AddReviewPage({
    Key? key,
    required this.orderId,
    required this.workerId,
    required this.workerName,
    this.serviceType,
    this.existingReview,
  }) : super(key: key);

  @override
  State<AddReviewPage> createState() => _AddReviewPageState();
}

class _AddReviewPageState extends State<AddReviewPage> {
  final TextEditingController _commentController = TextEditingController();
  double _rating = 5.0;
  final List<File> _selectedImages = [];
  final List<String> _existingImageUrls = [];
  bool _isSubmitting = false;
  
  @override
  void initState() {
    super.initState();
    if (widget.existingReview != null) {
      _commentController.text = widget.existingReview!.comment;
      _rating = widget.existingReview!.rating;
      _existingImageUrls.addAll(widget.existingReview!.images);
    }
  }
  
  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
  
  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    
    try {
      final List<XFile> images = await picker.pickMultiImage();
      
      if (images.isNotEmpty) {
        setState(() {
          for (final image in images) {
            _selectedImages.add(File(image.path));
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في اختيار الصور: $e')),
        );
      }
    }
  }
  
  void _removeSelectedImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }
  
  void _removeExistingImage(int index) {
    setState(() {
      _existingImageUrls.removeAt(index);
    });
  }
  
  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى كتابة تعليق قبل الإرسال')),
      );
      return;
    }
    
    setState(() {
      _isSubmitting = true;
    });
    
    try {
      // في النسخة النهائية، سنقوم برفع الصور أولاً والحصول على روابطها
      // ثم إضافتها إلى الـ URLs الموجودة بالفعل
      final List<String> allImageUrls = [..._existingImageUrls];
      
      for (final imageFile in _selectedImages) {
        // هنا عادة سنرفع الصورة إلى السيرفر والحصول على الرابط
        // الآن سنقوم فقط بإضافة مسار وهمي كمثال
        allImageUrls.add('https://example.com/image_${DateTime.now().millisecondsSinceEpoch}.jpg');
      }
      
      if (widget.existingReview != null) {
        // تحديث تقييم موجود
        await context.read<ReviewCubit>().updateReview(
          reviewId: widget.existingReview!.id,
          rating: _rating,
          comment: _commentController.text.trim(),
          images: allImageUrls,
        );
      } else {
        // إضافة تقييم جديد
        await context.read<ReviewCubit>().addReview(
          orderId: widget.orderId,
          workerId: widget.workerId,
          clientId: 'current-user-id', // في التطبيق الحقيقي، سنحصل على معرف المستخدم الحالي
          clientName: 'اسم المستخدم الحالي', // في التطبيق الحقيقي، سنحصل على اسم المستخدم الحالي
          rating: _rating,
          comment: _commentController.text.trim(),
          serviceType: widget.serviceType,
          images: allImageUrls,
        );
      }
      
      if (mounted) {
        Navigator.of(context).pop(true); // أعد true للإشارة إلى نجاح العملية
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في إرسال التقييم: $e')),
        );
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existingReview != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل التقييم' : 'إضافة تقييم'),
        centerTitle: true,
      ),
      body: BlocListener<ReviewCubit, ReviewState>(
        listener: (context, state) {
          if (state is ReviewSubmitSuccess || state is ReviewUpdateSuccess) {
            Navigator.of(context).pop(true);
          } else if (state is ReviewError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            setState(() {
              _isSubmitting = false;
            });
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان التقييم
              Center(
                child: Text(
                  'تقييم خدمة: ${widget.workerName}',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 24),
              
              // تقييم النجوم
              Text(
                'التقييم',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _buildRatingSelector(),
              const SizedBox(height: 24),
              
              // حقل التعليق
              Text(
                'التعليق',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _commentController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'أخبرنا عن تجربتك مع هذه الخدمة...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // قسم الصور
              Text(
                'إضافة صور (اختياري)',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              
              // عرض الصور الموجودة بالفعل (في حالة التعديل)
              if (_existingImageUrls.isNotEmpty) ...[
                _buildExistingImagesGrid(),
                const SizedBox(height: 16),
              ],
              
              // عرض الصور المختارة للإضافة
              if (_selectedImages.isNotEmpty) ...[
                _buildSelectedImagesGrid(),
                const SizedBox(height: 16),
              ],
              
              // زر اختيار الصور
              OutlinedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('اختر صور من المعرض'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
              ),
              const SizedBox(height: 32),
              
              // زر الإرسال
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReview,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : Text(isEditing ? 'تحديث التقييم' : 'إرسال التقييم'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildRatingSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starValue = index + 1.0;
        
        return GestureDetector(
          onTap: () {
            setState(() {
              _rating = starValue;
            });
          },
          child: Icon(
            _rating >= starValue ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 36,
          ),
        );
      }),
    );
  }
  
  Widget _buildSelectedImagesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _selectedImages.length,
      itemBuilder: (context, index) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: FileImage(_selectedImages[index]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: InkWell(
                onTap: () => _removeSelectedImage(index),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildExistingImagesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _existingImageUrls.length,
      itemBuilder: (context, index) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(_existingImageUrls[index]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: InkWell(
                onTap: () => _removeExistingImage(index),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
} 