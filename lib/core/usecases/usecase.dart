import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// واجهة لجميع حالات الاستخدام في التطبيق
/// Type: نوع البيانات التي ستعيدها حالة الاستخدام
/// Params: نوع المعلمات التي تحتاجها حالة الاستخدام
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// فئة لحالات الاستخدام التي لا تحتاج إلى معلمات
class NoParams {
  const NoParams();
} 