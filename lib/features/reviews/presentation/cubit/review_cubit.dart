import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/models/review_model.dart';
import '../../data/repositories/review_repository.dart';

part 'review_state.dart';

class ReviewCubit extends Cubit<ReviewState> {
  final ReviewRepository reviewRepository;

  ReviewCubit({required this.reviewRepository}) : super(ReviewInitial());

  // جلب تقييمات العامل
  Future<void> getWorkerReviews(String workerId, {int limit = 10, int offset = 0}) async {
    try {
      emit(ReviewLoading());
      final reviews = await reviewRepository.getWorkerReviews(workerId, limit: limit, offset: offset);
      emit(ReviewsLoaded(reviews: reviews));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  // جلب تقييمات طلب محدد
  Future<void> getOrderReviews(String orderId) async {
    try {
      emit(ReviewLoading());
      final reviews = await reviewRepository.getOrderReviews(orderId);
      emit(ReviewsLoaded(reviews: reviews));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  // إضافة تقييم جديد
  Future<void> addReview({
    required String orderId,
    required String workerId,
    required String clientId,
    required String clientName,
    required double rating,
    required String comment,
    String? clientImageUrl,
    List<String> images = const [],
    String? serviceType,
  }) async {
    try {
      emit(ReviewSubmitting());
      
      final newReview = await reviewRepository.addReview(
        orderId: orderId,
        workerId: workerId,
        clientId: clientId,
        clientName: clientName,
        rating: rating,
        comment: comment,
        clientImageUrl: clientImageUrl,
        images: images,
        serviceType: serviceType,
      );
      
      emit(ReviewSubmitSuccess(review: newReview));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  // حذف تقييم
  Future<void> deleteReview(String reviewId) async {
    try {
      emit(ReviewActionInProgress());
      final success = await reviewRepository.deleteReview(reviewId);
      
      if (success) {
        emit(ReviewActionSuccess(message: 'تم حذف التقييم بنجاح'));
      } else {
        emit(ReviewError(message: 'فشل حذف التقييم'));
      }
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  // تحديث تقييم
  Future<void> updateReview({
    required String reviewId,
    double? rating,
    String? comment,
    List<String>? images,
  }) async {
    try {
      emit(ReviewActionInProgress());
      
      final updatedReview = await reviewRepository.updateReview(
        reviewId: reviewId,
        rating: rating,
        comment: comment,
        images: images,
      );
      
      emit(ReviewUpdateSuccess(review: updatedReview));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }
} 