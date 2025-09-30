// استثناء خطأ الخادم
class ServerException implements Exception {
  final String message;
  final int? code;
  
  ServerException({this.message = 'حدث خطأ في الخادم', this.code});
  
  @override
  String toString() => 'ServerException: $message${code != null ? " (Code: $code)" : ""}';
}

// استثناء خطأ العميل (للأخطاء 4xx)
class ClientException implements Exception {
  final String message;
  final int? code;
  
  ClientException({this.message = 'حدث خطأ في الطلب', this.code});
  
  @override
  String toString() => 'ClientException: $message${code != null ? " (Code: $code)" : ""}';
}

// استثناء خطأ في طلب المستخدم (للخطأ 400)
class BadRequestException implements Exception {
  final String message;
  final Map<String, dynamic>? errors;
  
  BadRequestException({this.message = 'طلب غير صالح', this.errors});
  
  @override
  String toString() => 'BadRequestException: $message${errors != null ? ", الأخطاء: $errors" : ""}';
}

// استثناء عنصر غير موجود
class NotFoundException implements Exception {
  final String message;
  
  NotFoundException(this.message);
  
  @override
  String toString() => 'NotFoundException: $message';
}

// استثناء عدم التصريح (401)
class UnauthorizedException implements Exception {
  final String message;
  
  UnauthorizedException({this.message = 'غير مصرح به'});
  
  @override
  String toString() => 'UnauthorizedException: $message';
}

// استثناء ممنوع الوصول (403)
class ForbiddenException implements Exception {
  final String message;
  
  ForbiddenException({this.message = 'ممنوع الوصول'});
  
  @override
  String toString() => 'ForbiddenException: $message';
}

// استثناء خطأ في الشبكة
class NetworkException implements Exception {
  final String message;
  
  NetworkException({
    required this.message,
  });
  
  @override
  String toString() => 'NetworkException: $message';
}

// استثناء اتصال بالإنترنت
class ConnectivityException implements Exception {
  final String message;
  
  ConnectivityException({this.message = 'لا يوجد اتصال بالإنترنت'});
  
  @override
  String toString() => 'ConnectivityException: $message';
}

// استثناء خطأ في المصادقة
class AuthException implements Exception {
  final String message;
  
  AuthException({this.message = 'خطأ في المصادقة'});
  
  @override
  String toString() => 'AuthException: $message';
}

// استثناء خطأ في التحقق
class ValidationException implements Exception {
  final String message;
  final Map<String, String>? errors;
  
  ValidationException(this.message, [this.errors]);
  
  @override
  String toString() => 'ValidationException: $message, Errors: $errors';
}

class CacheException implements Exception {
  final String message;
  
  CacheException({this.message = 'حدث خطأ في ذاكرة التخزين المؤقت'});
  
  @override
  String toString() => 'CacheException: $message';
} 