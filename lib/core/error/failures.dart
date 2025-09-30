import 'package:equatable/equatable.dart';

/// الفئة الأساسية للفشل
abstract class Failure extends Equatable {
  final String message;
  
  const Failure(this.message);
  
  @override
  List<Object> get props => [message];
}

/// فشل من الخادم
class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

/// فشل في الشبكة
class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

/// فشل في المصادقة
class AuthFailure extends Failure {
  const AuthFailure(String message) : super(message);
}

/// عنصر غير موجود
class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'العنصر غير موجود']) : super(message);
}

/// فشل في التحقق من الصحة
class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}

/// فشل غير متوقع
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([String message = 'حدث خطأ غير متوقع']) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}

class PermissionFailure extends Failure {
  const PermissionFailure(String message) : super(message);
}

class LocationFailure extends Failure {
  const LocationFailure(String message) : super(message);
}

class ImageFailure extends Failure {
  const ImageFailure(String message) : super(message);
} 