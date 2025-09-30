import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/models/review_model.dart';
import '../repositories/review_repository.dart';

class ReviewRepositorySupabase implements ReviewRepository {
  final SupabaseClient supabaseClient;

  ReviewRepositorySupabase({required this.supabaseClient});

  @override
  Future<List<ReviewModel>> getWorkerReviews(String workerId,
      {int limit = 10, int offset = 0}) async {
    try {
      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.reviewsTable)
          .select('*')
          .eq('worker_id', workerId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return data.map((item) => ReviewModel.fromSupabase(item)).toList();
    } catch (e) {
      throw ServerException(message: 'فشل في جلب تقييمات الصنايعي: $e');
    }
  }

  @override
  Future<List<ReviewModel>> getOrderReviews(String orderId) async {
    try {
      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.reviewsTable)
          .select('*')
          .eq('order_id', orderId)
          .order('created_at', ascending: false);

      return data.map((item) => ReviewModel.fromSupabase(item)).toList();
    } catch (e) {
      throw ServerException(message: 'فشل في جلب تقييمات الطلب: $e');
    }
  }

  @override
  Future<ReviewModel> addReview({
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
      final reviewData = {
        'order_id': orderId,
        'worker_id': workerId,
        'client_id': clientId,
        'client_name': clientName,
        'client_image_url': clientImageUrl,
        'rating': rating,
        'comment': comment,
        'images': images,
        'service_type': serviceType,
        'created_at': DateTime.now().toIso8601String(),
      };

      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.reviewsTable)
          .insert(reviewData)
          .select();

      if (data.isEmpty) {
        throw ServerException(message: 'فشل في إضافة التقييم');
      }

      return ReviewModel.fromSupabase(data.first);
    } catch (e) {
      throw ServerException(message: 'فشل في إضافة التقييم: $e');
    }
  }

  @override
  Future<bool> deleteReview(String reviewId) async {
    try {
      await supabaseClient
          .from(SupabaseConfig.reviewsTable)
          .delete()
          .eq('id', reviewId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في حذف التقييم: $e');
    }
  }

  @override
  Future<ReviewModel> updateReview({
    required String reviewId,
    double? rating,
    String? comment,
    List<String>? images,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (rating != null) {
        updateData['rating'] = rating;
      }

      if (comment != null) {
        updateData['comment'] = comment;
      }

      if (images != null) {
        updateData['images'] = images;
      }

      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.reviewsTable)
          .update(updateData)
          .eq('id', reviewId)
          .select();

      if (data.isEmpty) {
        throw ServerException(message: 'فشل في تحديث التقييم');
      }

      return ReviewModel.fromSupabase(data.first);
    } catch (e) {
      throw ServerException(message: 'فشل في تحديث التقييم: $e');
    }
  }
}
