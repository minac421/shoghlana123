part of 'review_cubit.dart';

abstract class ReviewState extends Equatable {
  const ReviewState();
  
  @override
  List<Object?> get props => [];
}

// الحالة الابتدائية
class ReviewInitial extends ReviewState {}

// حالة التحميل
class ReviewLoading extends ReviewState {}

// حالة جلب التقييمات بنجاح
class ReviewsLoaded extends ReviewState {
  final List<ReviewModel> reviews;
  
  const ReviewsLoaded({required this.reviews});
  
  @override
  List<Object> get props => [reviews];
}

// حالة خطأ
class ReviewError extends ReviewState {
  final String message;
  
  const ReviewError({required this.message});
  
  @override
  List<Object> get props => [message];
}

// حالة تقديم تقييم جديد
class ReviewSubmitting extends ReviewState {}

// حالة نجاح تقديم تقييم
class ReviewSubmitSuccess extends ReviewState {
  final ReviewModel review;
  
  const ReviewSubmitSuccess({required this.review});
  
  @override
  List<Object> get props => [review];
}

// حالة عملية قيد التنفيذ (حذف، تحديث)
class ReviewActionInProgress extends ReviewState {}

// حالة نجاح عملية
class ReviewActionSuccess extends ReviewState {
  final String message;
  
  const ReviewActionSuccess({required this.message});
  
  @override
  List<Object> get props => [message];
}

// حالة نجاح تحديث تقييم
class ReviewUpdateSuccess extends ReviewState {
  final ReviewModel review;
  
  const ReviewUpdateSuccess({required this.review});
  
  @override
  List<Object> get props => [review];
} 