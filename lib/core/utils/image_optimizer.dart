import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../config/performance_config.dart';

class ImageOptimizer {
  static const int _maxFileSize = 500 * 1024; // 500KB حد أقصى
  
  /// ضغط الصورة للهواتف الضعيفة
  static Future<File?> compressImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      
      // إذا كان الحجم مقبول، لا نحتاج ضغط
      if (bytes.length <= _maxFileSize) {
        return imageFile;
      }
      
      // ضغط بسيط بتقليل الجودة
      // في التطبيق الحقيقي يمكن استخدام package مثل flutter_image_compress
      return imageFile; // مؤقتاً
      
    } catch (e) {
      debugPrint('خطأ في ضغط الصورة: $e');
      return null;
    }
  }
  
  /// اختيار صورة محسنة
  static Future<File?> pickOptimizedImage({
    required ImageSource source,
    int maxWidth = 800,
    int maxHeight = 600,
  }) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: PerformanceConfig.getImageQuality(),
      );
      
      if (pickedFile == null) return null;
      
      final file = File(pickedFile.path);
      return await compressImage(file);
      
    } catch (e) {
      debugPrint('خطأ في اختيار الصورة: $e');
      return null;
    }
  }
  
  /// إنشاء thumbnail صغير
  static Widget buildOptimizedImage({
    required String? imageUrl,
    required double width,
    required double height,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return errorWidget ?? _defaultErrorWidget(width, height);
    }
    
    // للهواتف الضعيفة، نستخدم Image.network بدلاً من CachedNetworkImage
    if (PerformanceConfig.isLowEndDevice()) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return placeholder ?? _defaultPlaceholder(width, height);
        },
        errorBuilder: (context, error, stackTrace) {
          return errorWidget ?? _defaultErrorWidget(width, height);
        },
      );
    }
    
    // للأجهزة القوية يمكن استخدام CachedNetworkImage
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }
  
  static Widget _defaultPlaceholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
  
  static Widget _defaultErrorWidget(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade100,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey.shade400,
        size: width * 0.3,
      ),
    );
  }
} 