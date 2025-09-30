import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/models/review_model.dart';
import 'package:uuid/uuid.dart';

abstract class ReviewRepository {
  /// جلب تقييمات العامل
  Future<List<ReviewModel>> getWorkerReviews(String workerId, {int limit = 10, int offset = 0});

  /// جلب تقييمات طلب محدد
  Future<List<ReviewModel>> getOrderReviews(String orderId);

  /// إضافة تقييم جديد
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
  });

  /// حذف تقييم
  Future<bool> deleteReview(String reviewId);

  /// تحديث تقييم
  Future<ReviewModel> updateReview({
    required String reviewId,
    double? rating,
    String? comment,
    List<String>? images,
  });
}

class ReviewRepositoryImpl implements ReviewRepository {
  final http.Client client;

  ReviewRepositoryImpl({required this.client});

  @override
  Future<List<ReviewModel>> getWorkerReviews(String workerId, {int limit = 10, int offset = 0}) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/reviews?limit=$limit&offset=$offset');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        final reviewsList = data['reviews'] as List;
        return reviewsList.map((item) => ReviewModel.fromJson(item)).toList();
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 800));
        
        final now = DateTime.now();
        
        return [
          ReviewModel(
            id: '1',
            orderId: '101',
            clientId: 'c1',
            workerId: workerId,
            clientName: 'محمد أحمد',
            rating: 5.0,
            comment: 'خدمة ممتازة وسريعة. الصنايعي محترف جداً في عمله ونظيف.',
            createdAt: now.subtract(const Duration(days: 3)),
            serviceType: 'تصليح كهرباء',
          ),
          ReviewModel(
            id: '2',
            orderId: '102',
            clientId: 'c2',
            workerId: workerId,
            clientName: 'عمر محمود',
            rating: 4.5,
            comment: 'صنايعي ماهر ومتعاون، كان متأخراً قليلاً ولكن العمل كان ممتاز.',
            createdAt: now.subtract(const Duration(days: 7)),
            serviceType: 'تركيب أجهزة',
          ),
          ReviewModel(
            id: '3',
            orderId: '103',
            clientId: 'c3',
            workerId: workerId,
            clientName: 'سارة خالد',
            rating: 5.0,
            comment: 'مستوى احترافي عالي. أنصح بالتعامل معه.',
            createdAt: now.subtract(const Duration(days: 15)),
            serviceType: 'إصلاح كهرباء',
          ),
        ];
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 800));
      
      final now = DateTime.now();
      
      return [
        ReviewModel(
          id: '1',
          orderId: '101',
          clientId: 'c1',
          workerId: workerId,
          clientName: 'محمد أحمد',
          rating: 5.0,
          comment: 'خدمة ممتازة وسريعة. الصنايعي محترف جداً في عمله ونظيف.',
          createdAt: now.subtract(const Duration(days: 3)),
          serviceType: 'تصليح كهرباء',
        ),
      ];
    }
  }

  @override
  Future<List<ReviewModel>> getOrderReviews(String orderId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$orderId/reviews');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        final reviewsList = data['reviews'] as List;
        return reviewsList.map((item) => ReviewModel.fromJson(item)).toList();
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 600));
        
        final now = DateTime.now();
        
        return [
          ReviewModel(
            id: '1',
            orderId: orderId,
            clientId: 'c1',
            workerId: 'w1',
            clientName: 'محمد أحمد',
            rating: 5.0,
            comment: 'ممتاز جداً، سريع في العمل ونظيف. الخدمة كانت أفضل من المتوقع.',
            createdAt: now.subtract(const Duration(days: 1)),
            serviceType: 'تصليح كهرباء',
          ),
        ];
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 600));
      
      final now = DateTime.now();
      
      return [
        ReviewModel(
          id: '1',
          orderId: orderId,
          clientId: 'c1',
          workerId: 'w1',
          clientName: 'محمد أحمد',
          rating: 5.0,
          comment: 'ممتاز جداً، سريع في العمل ونظيف. الخدمة كانت أفضل من المتوقع.',
          createdAt: now.subtract(const Duration(days: 1)),
          serviceType: 'تصليح كهرباء',
        ),
      ];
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
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.reviews}');
      
      final Map<String, dynamic> body = {
        'order_id': orderId,
        'worker_id': workerId,
        'client_id': clientId,
        'client_name': clientName,
        'rating': rating,
        'comment': comment,
        'service_type': serviceType,
      };
      
      if (clientImageUrl != null) {
        body['client_image_url'] = clientImageUrl;
      }
      
      if (images.isNotEmpty) {
        body['images'] = images;
      }
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(body),
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ReviewModel.fromJson(data);
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 800));
        
        // إنشاء معرف فريد للتقييم
        const uuid = Uuid();
        final reviewId = uuid.v4();
        
        return ReviewModel(
          id: reviewId,
          orderId: orderId,
          clientId: clientId,
          workerId: workerId,
          clientName: clientName,
          clientImageUrl: clientImageUrl,
          rating: rating,
          comment: comment,
          createdAt: DateTime.now(),
          images: images,
          serviceType: serviceType,
        );
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 800));
      
      // إنشاء معرف فريد للتقييم
      const uuid = Uuid();
      final reviewId = uuid.v4();
      
      return ReviewModel(
        id: reviewId,
        orderId: orderId,
        clientId: clientId,
        workerId: workerId,
        clientName: clientName,
        clientImageUrl: clientImageUrl,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
        images: images,
        serviceType: serviceType,
      );
    }
  }

  @override
  Future<bool> deleteReview(String reviewId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.reviews}/$reviewId');
      
      final response = await client.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['success'] ?? true;
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 500));
        return true;
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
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
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.reviews}/$reviewId');
      
      final Map<String, dynamic> body = {};
      
      if (rating != null) {
        body['rating'] = rating;
      }
      
      if (comment != null) {
        body['comment'] = comment;
      }
      
      if (images != null) {
        body['images'] = images;
      }
      
      final response = await client.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(body),
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ReviewModel.fromJson(data);
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 600));
        
        return ReviewModel(
          id: reviewId,
          orderId: 'mock-order-id',
          clientId: 'mock-client-id',
          workerId: 'mock-worker-id',
          clientName: 'محمد أحمد',
          rating: rating ?? 5.0,
          comment: comment ?? 'تم تعديل التقييم',
          createdAt: DateTime.now(),
          images: images ?? [],
        );
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 600));
      
      return ReviewModel(
        id: reviewId,
        orderId: 'mock-order-id',
        clientId: 'mock-client-id',
        workerId: 'mock-worker-id',
        clientName: 'محمد أحمد',
        rating: rating ?? 5.0,
        comment: comment ?? 'تم تعديل التقييم',
        createdAt: DateTime.now(),
        images: images ?? [],
      );
    }
  }
} 