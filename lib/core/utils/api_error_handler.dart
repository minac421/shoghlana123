import 'package:flutter/material.dart';
import '../errors/exceptions.dart';

/// فئة مساعدة لمعالجة أخطاء واجهة برمجة التطبيقات وعرض الرسائل المناسبة للمستخدم
class ApiErrorHandler {
  /// تحويل استثناء إلى رسالة خطأ مناسبة للمستخدم
  static String getMessage(dynamic error) {
    if (error is BadRequestException) {
      return error.message;
    } else if (error is UnauthorizedException) {
      return error.message;
    } else if (error is ForbiddenException) {
      return error.message;
    } else if (error is NotFoundException) {
      return error.message;
    } else if (error is ConnectivityException) {
      return error.message;
    } else if (error is ServerException) {
      return error.message;
    } else if (error is ClientException) {
      return error.message;
    } else if (error is ValidationException) {
      // في حالة وجود أخطاء تحقق متعددة، نعرض أول خطأ
      if (error.errors != null && error.errors!.isNotEmpty) {
        return error.errors!.values.first;
      }
      return error.message;
    } else {
      return 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى';
    }
  }

  /// عرض رسالة خطأ في شكل Snackbar
  static void showErrorSnackBar(BuildContext context, dynamic error) {
    final message = getMessage(error);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(8),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// عرض رسالة خطأ في شكل Dialog
  static Future<void> showErrorDialog(BuildContext context, dynamic error) async {
    final message = getMessage(error);
    
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  /// معالجة أخطاء التحقق وإرجاع خريطة من أسماء الحقول ورسائل الخطأ
  static Map<String, String> getValidationErrors(dynamic error) {
    if (error is ValidationException && error.errors != null) {
      return error.errors!;
    } else if (error is BadRequestException && error.errors != null) {
      // تحويل Map<String, dynamic> إلى Map<String, String>
      return error.errors!.map((key, value) => 
        MapEntry(key, value is String ? value : value.toString()));
    }
    
    return {};
  }

  /// معالجة خطأ وعرض الرسالة المناسبة بناءً على نوع الخطأ
  static void handleError(BuildContext context, dynamic error, {
    bool showDialog = false,
    VoidCallback? onUnauthorized,
  }) {
    // التحقق من الاستثناءات الخاصة
    if (error is UnauthorizedException && onUnauthorized != null) {
      // استدعاء وظيفة معالجة انتهاء صلاحية الجلسة
      onUnauthorized();
    }
    
    // عرض رسالة الخطأ
    if (showDialog) {
      ApiErrorHandler.showErrorDialog(context, error);
    } else {
      ApiErrorHandler.showErrorSnackBar(context, error);
    }
  }
} 