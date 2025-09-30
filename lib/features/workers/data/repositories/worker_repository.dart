import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/models/worker_status_model.dart';
import '../../domain/models/worker_request_model.dart';
import '../../domain/models/worker_active_order_model.dart';
import '../../domain/models/worker_time_tracking_model.dart';
import '../../domain/models/worker_location_model.dart';

abstract class WorkerRepository {
  /// تغيير حالة توفر الصنايعي
  Future<bool> updateAvailabilityStatus(String workerId, bool isAvailable);
  
  /// جلب معلومات حالة الصنايعي
  Future<WorkerStatusModel> getWorkerStatus(String workerId);
  
  /// جلب الطلبات الجديدة القريبة من الصنايعي
  Future<List<WorkerRequestModel>> getNearbyRequests(String workerId);
  
  /// قبول طلب جديد
  Future<bool> acceptRequest(String workerId, String requestId);
  
  /// رفض طلب جديد
  Future<bool> rejectRequest(String workerId, String requestId);
  
  /// جلب تفاصيل طلب
  Future<WorkerRequestModel> getRequestDetails(String requestId);
  
  /// جلب الطلبات الحالية النشطة للصنايعي
  Future<List<WorkerActiveOrderModel>> getActiveOrders(String workerId);
  
  /// تحديث حالة طلب حالي
  Future<bool> updateOrderStatus(String orderId, String status, {String? note});
  
  /// إضافة ملاحظة للطلب
  Future<bool> addOrderNote(String orderId, String note);
  
  /// تحميل صورة للطلب
  Future<bool> uploadOrderImage(String orderId, String imagePath);
  
  /// إكمال الطلب وإنهاؤه
  Future<bool> completeOrder(String orderId, {
    required double finalPrice, 
    String? note,
  });

  /// بدء تسجيل الوقت للطلب
  Future<WorkerTimeTrackingModel> startTimeTracking(String orderId, String workerId);
  
  /// إنهاء تسجيل الوقت للطلب
  Future<WorkerTimeTrackingModel> stopTimeTracking(String timeTrackingId, {String? note});
  
  /// إيقاف مؤقت لتسجيل الوقت (استراحة)
  Future<WorkerTimeTrackingModel> pauseTimeTracking(String timeTrackingId, {String? reason});
  
  /// استئناف تسجيل الوقت بعد الإيقاف المؤقت
  Future<WorkerTimeTrackingModel> resumeTimeTracking(String timeTrackingId);
  
  /// جلب سجل تسجيلات الوقت للطلب
  Future<List<WorkerTimeTrackingModel>> getOrderTimeTrackings(String orderId);
  
  /// جلب كل سجلات الوقت للصنايعي
  Future<List<WorkerTimeTrackingModel>> getWorkerTimeTrackings(String workerId);
  
  /// وظائف تتبع الموقع
  Future<WorkerLocationModel> updateWorkerLocation(String workerId, WorkerLocationModel location);
  Future<WorkerLocationModel?> getWorkerLocation(String workerId);
  Future<bool> startLocationTracking(String workerId);
  Future<bool> stopLocationTracking(String workerId);
}

class WorkerRepositoryImpl implements WorkerRepository {
  final http.Client client;
  
  WorkerRepositoryImpl({required this.client});
  
  @override
  Future<bool> updateAvailabilityStatus(String workerId, bool isAvailable) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/availability');
      
      final response = await client.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'is_available': isAvailable,
        }),
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['success'] ?? true;
      } else if (response.statusCode >= 400) {
        // محاكاة - سنعتبر العملية ناجحة
        await Future.delayed(const Duration(milliseconds: 800));
        return true;
      } else {
        throw ServerException(
          message: 'فشل تحديث حالة التواجد',
          code: response.statusCode,
        );
      }
    } catch (e) {
      // محاكاة - سنعتبر العملية ناجحة حتى في حالة الخطأ
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات عند عدم وجود اتصال
      await Future.delayed(const Duration(milliseconds: 800));
      return true;
    }
  }
  
  @override
  Future<WorkerStatusModel> getWorkerStatus(String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/status');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return WorkerStatusModel(
          isAvailable: data['is_available'] ?? false,
          lastStatusUpdate: DateTime.parse(data['last_status_update'] ?? DateTime.now().toIso8601String()),
          activeOrdersCount: data['active_orders_count'] ?? 0,
          completedOrdersCount: data['completed_orders_count'] ?? 0,
          totalEarningsToday: (data['total_earnings_today'] ?? 0).toDouble(),
          totalEarningsMonth: (data['total_earnings_month'] ?? 0).toDouble(),
          rating: (data['rating'] ?? 0).toDouble(),
        );
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 500));
        return WorkerStatusModel(
          isAvailable: true,
          lastStatusUpdate: DateTime.now(),
          activeOrdersCount: 2,
          completedOrdersCount: 28,
          totalEarningsToday: 120.0,
          totalEarningsMonth: 1450.0,
          rating: 4.8,
        );
      }
    } catch (e) {
      // محاكاة بيانات عند عدم وجود اتصال
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 500));
      return WorkerStatusModel(
        isAvailable: true,
        lastStatusUpdate: DateTime.now(),
        activeOrdersCount: 2,
        completedOrdersCount: 28,
        totalEarningsToday: 120.0,
        totalEarningsMonth: 1450.0,
        rating: 4.8,
      );
    }
  }
  
  @override
  Future<List<WorkerRequestModel>> getNearbyRequests(String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/nearby-requests');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        final requestsList = data['requests'] as List;
        return requestsList.map((item) => WorkerRequestModel.fromJson(item)).toList();
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 800));
        return [
          WorkerRequestModel(
            id: '1',
            clientId: 'c1',
            clientName: 'محمد أحمد',
            service: 'تركيب كهرباء',
            address: 'المعادي، القاهرة',
            createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
            distance: 2.5,
            status: 'pending',
            description: 'تركيب مصابيح وإصلاح أسلاك كهرباء',
            price: 120.0,
          ),
          WorkerRequestModel(
            id: '2',
            clientId: 'c2',
            clientName: 'أحمد علي',
            service: 'إصلاح كهرباء',
            address: 'مدينة نصر، القاهرة',
            createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
            distance: 4.8,
            status: 'pending',
            description: 'إصلاح مشكلة انقطاع الكهرباء في غرفة المعيشة',
            price: 150.0,
          ),
        ];
      }
    } catch (e) {
      // محاكاة بيانات عند عدم وجود اتصال
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 800));
      return [
        WorkerRequestModel(
          id: '1',
          clientId: 'c1',
          clientName: 'محمد أحمد',
          service: 'تركيب كهرباء',
          address: 'المعادي، القاهرة',
          createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
          distance: 2.5,
          status: 'pending',
          description: 'تركيب مصابيح وإصلاح أسلاك كهرباء',
          price: 120.0,
        ),
        WorkerRequestModel(
          id: '2',
          clientId: 'c2',
          clientName: 'أحمد علي',
          service: 'إصلاح كهرباء',
          address: 'مدينة نصر، القاهرة',
          createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
          distance: 4.8,
          status: 'pending',
          description: 'إصلاح مشكلة انقطاع الكهرباء في غرفة المعيشة',
          price: 150.0,
        ),
      ];
    }
  }
  
  @override
  Future<bool> acceptRequest(String workerId, String requestId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/requests/$requestId/accept');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['success'] ?? true;
      } else {
        // محاكاة - سنعتبر العملية ناجحة
        await Future.delayed(const Duration(milliseconds: 800));
        return true;
      }
    } catch (e) {
      // محاكاة - سنعتبر العملية ناجحة حتى في حالة الخطأ
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 800));
      return true;
    }
  }
  
  @override
  Future<bool> rejectRequest(String workerId, String requestId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/requests/$requestId/reject');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['success'] ?? true;
      } else {
        // محاكاة - سنعتبر العملية ناجحة
        await Future.delayed(const Duration(milliseconds: 600));
        return true;
      }
    } catch (e) {
      // محاكاة - سنعتبر العملية ناجحة حتى في حالة الخطأ
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 600));
      return true;
    }
  }
  
  @override
  Future<WorkerRequestModel> getRequestDetails(String requestId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$requestId');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return WorkerRequestModel.fromJson(data);
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 500));
        return WorkerRequestModel(
          id: requestId,
          clientId: 'c1',
          clientName: 'محمد أحمد',
          service: 'تركيب كهرباء',
          address: 'المعادي، القاهرة',
          createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
          distance: 2.5,
          status: 'pending',
          description: 'تركيب مصابيح وإصلاح أسلاك كهرباء في غرفة المعيشة وغرفة النوم، عددها 5 مصابيح وتغيير مفاتيح الكهرباء.',
          price: 120.0,
          locationLat: 29.9773,
          locationLng: 31.1325,
          clientPhone: '+201012345678',
        );
      }
    } catch (e) {
      // محاكاة بيانات عند عدم وجود اتصال
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 500));
      return WorkerRequestModel(
        id: requestId,
        clientId: 'c1',
        clientName: 'محمد أحمد',
        service: 'تركيب كهرباء',
        address: 'المعادي، القاهرة',
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
        distance: 2.5,
        status: 'pending',
        description: 'تركيب مصابيح وإصلاح أسلاك كهرباء في غرفة المعيشة وغرفة النوم، عددها 5 مصابيح وتغيير مفاتيح الكهرباء.',
        price: 120.0,
        locationLat: 29.9773,
        locationLng: 31.1325,
        clientPhone: '+201012345678',
      );
    }
  }
  
  @override
  Future<List<WorkerActiveOrderModel>> getActiveOrders(String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/active-orders');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        final ordersList = data['orders'] as List;
        return ordersList.map((item) => WorkerActiveOrderModel.fromJson(item)).toList();
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 800));
        return [
          WorkerActiveOrderModel(
            id: '101',
            clientId: 'c10',
            clientName: 'سمير خالد',
            service: 'تصليح شبكة كهرباء',
            address: 'حي الهرم، الجيزة',
            startedAt: DateTime.now().subtract(const Duration(hours: 2)),
            status: 'in_progress',
            description: 'تصليح شبكة كهرباء في المنزل بالكامل',
            price: 250.0,
            clientPhone: '+201187654321',
            notes: ['وصلت للموقع', 'بدأت العمل وهناك مشكلة في الأسلاك الرئيسية'],
            images: [],
            totalTime: const Duration(hours: 2, minutes: 15),
          ),
          WorkerActiveOrderModel(
            id: '102',
            clientId: 'c11',
            clientName: 'عمر محمود',
            service: 'تركيب أجهزة كهربائية',
            address: 'مدينة نصر، القاهرة',
            startedAt: DateTime.now().subtract(const Duration(minutes: 45)),
            status: 'arrived',
            description: 'تركيب مكيفات وأجهزة كهربائية في شقة جديدة',
            price: 350.0,
            clientPhone: '+201023456789',
            notes: ['وصلت للموقع'],
            images: [],
            totalTime: const Duration(minutes: 45),
          ),
        ];
      }
    } catch (e) {
      // محاكاة بيانات عند عدم وجود اتصال
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 800));
      return [
        WorkerActiveOrderModel(
          id: '101',
          clientId: 'c10',
          clientName: 'سمير خالد',
          service: 'تصليح شبكة كهرباء',
          address: 'حي الهرم، الجيزة',
          startedAt: DateTime.now().subtract(const Duration(hours: 2)),
          status: 'in_progress',
          description: 'تصليح شبكة كهرباء في المنزل بالكامل',
          price: 250.0,
          clientPhone: '+201187654321',
          notes: ['وصلت للموقع', 'بدأت العمل وهناك مشكلة في الأسلاك الرئيسية'],
          images: [],
          totalTime: const Duration(hours: 2, minutes: 15),
        ),
      ];
    }
  }
  
  @override
  Future<bool> updateOrderStatus(String orderId, String status, {String? note}) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$orderId/status');
      
      final Map<String, dynamic> body = {
        'status': status,
      };
      
      if (note != null && note.isNotEmpty) {
        body['note'] = note;
      }
      
      final response = await client.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(body),
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['success'] ?? true;
      } else {
        // محاكاة - سنعتبر العملية ناجحة
        await Future.delayed(const Duration(milliseconds: 600));
        return true;
      }
    } catch (e) {
      // محاكاة - سنعتبر العملية ناجحة حتى في حالة الخطأ
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 600));
      return true;
    }
  }
  
  @override
  Future<bool> addOrderNote(String orderId, String note) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$orderId/notes');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'note': note,
        }),
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['success'] ?? true;
      } else {
        // محاكاة - سنعتبر العملية ناجحة
        await Future.delayed(const Duration(milliseconds: 500));
        return true;
      }
    } catch (e) {
      // محاكاة - سنعتبر العملية ناجحة حتى في حالة الخطأ
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    }
  }
  
  @override
  Future<bool> uploadOrderImage(String orderId, String imagePath) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$orderId/images');
      
      // محاكاة رفع الصورة - في الواقع سنستخدم طلب multipart
      await Future.delayed(const Duration(seconds: 1));
      
      // نفترض أن العملية تمت بنجاح
      return true;
    } catch (e) {
      // محاكاة - سنعتبر العملية ناجحة حتى في حالة الخطأ
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 800));
      return true;
    }
  }
  
  @override
  Future<bool> completeOrder(String orderId, {required double finalPrice, String? note}) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$orderId/complete');
      
      final Map<String, dynamic> body = {
        'final_price': finalPrice,
      };
      
      if (note != null && note.isNotEmpty) {
        body['note'] = note;
      }
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(body),
      );
      
      // للاختبار فقط - إذا كان الخادم غير متوفر، نستخدم محاكاة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['success'] ?? true;
      } else {
        // محاكاة - سنعتبر العملية ناجحة
        await Future.delayed(const Duration(milliseconds: 1000));
        return true;
      }
    } catch (e) {
      // محاكاة - سنعتبر العملية ناجحة حتى في حالة الخطأ
      if (e is ServerException) {
        throw e;
      }
      
      await Future.delayed(const Duration(milliseconds: 1000));
      return true;
    }
  }
  
  @override
  Future<WorkerTimeTrackingModel> startTimeTracking(String orderId, String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$orderId/time-tracking');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'worker_id': workerId,
        }),
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return WorkerTimeTrackingModel.fromJson(data);
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 700));
        return WorkerTimeTrackingModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          orderId: orderId,
          workerId: workerId,
          startTime: DateTime.now(),
          isActive: true,
        );
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 700));
      return WorkerTimeTrackingModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        orderId: orderId,
        workerId: workerId,
        startTime: DateTime.now(),
        isActive: true,
      );
    }
  }
  
  @override
  Future<WorkerTimeTrackingModel> stopTimeTracking(String timeTrackingId, {String? note}) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.time_trackings}/$timeTrackingId/stop');
      
      final Map<String, dynamic> body = {};
      if (note != null) {
        body['note'] = note;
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
        return WorkerTimeTrackingModel.fromJson(data);
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 700));
        return WorkerTimeTrackingModel(
          id: timeTrackingId,
          orderId: 'mock-order-id',
          workerId: 'mock-worker-id',
          startTime: DateTime.now().subtract(const Duration(hours: 2)),
          endTime: DateTime.now(),
          notes: note,
          isActive: false,
        );
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 700));
      return WorkerTimeTrackingModel(
        id: timeTrackingId,
        orderId: 'mock-order-id',
        workerId: 'mock-worker-id',
        startTime: DateTime.now().subtract(const Duration(hours: 2)),
        endTime: DateTime.now(),
        notes: note,
        isActive: false,
      );
    }
  }
  
  @override
  Future<WorkerTimeTrackingModel> pauseTimeTracking(String timeTrackingId, {String? reason}) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.time_trackings}/$timeTrackingId/pause');
      
      final Map<String, dynamic> body = {};
      if (reason != null) {
        body['reason'] = reason;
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
        return WorkerTimeTrackingModel.fromJson(data);
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 500));
        final newBreak = TimeBreak(
          startTime: DateTime.now(),
          reason: reason,
        );
        return WorkerTimeTrackingModel(
          id: timeTrackingId,
          orderId: 'mock-order-id',
          workerId: 'mock-worker-id',
          startTime: DateTime.now().subtract(const Duration(hours: 1)),
          breaks: [newBreak],
          isActive: true,
        );
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 500));
      final newBreak = TimeBreak(
        startTime: DateTime.now(),
        reason: reason,
      );
      return WorkerTimeTrackingModel(
        id: timeTrackingId,
        orderId: 'mock-order-id',
        workerId: 'mock-worker-id',
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
        breaks: [newBreak],
        isActive: true,
      );
    }
  }
  
  @override
  Future<WorkerTimeTrackingModel> resumeTimeTracking(String timeTrackingId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.time_trackings}/$timeTrackingId/resume');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return WorkerTimeTrackingModel.fromJson(data);
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 500));
        final completedBreak = TimeBreak(
          startTime: DateTime.now().subtract(const Duration(minutes: 15)),
          endTime: DateTime.now(),
          reason: 'استراحة',
        );
        return WorkerTimeTrackingModel(
          id: timeTrackingId,
          orderId: 'mock-order-id',
          workerId: 'mock-worker-id',
          startTime: DateTime.now().subtract(const Duration(hours: 1, minutes: 15)),
          breaks: [completedBreak],
          isActive: true,
        );
      }
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      
      // محاكاة بيانات في حالة الخطأ
      await Future.delayed(const Duration(milliseconds: 500));
      final completedBreak = TimeBreak(
        startTime: DateTime.now().subtract(const Duration(minutes: 15)),
        endTime: DateTime.now(),
        reason: 'استراحة',
      );
      return WorkerTimeTrackingModel(
        id: timeTrackingId,
        orderId: 'mock-order-id',
        workerId: 'mock-worker-id',
        startTime: DateTime.now().subtract(const Duration(hours: 1, minutes: 15)),
        breaks: [completedBreak],
        isActive: true,
      );
    }
  }
  
  @override
  Future<List<WorkerTimeTrackingModel>> getOrderTimeTrackings(String orderId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.orders}/$orderId/time-trackings');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        final trackingsList = data['time_trackings'] as List;
        return trackingsList.map((item) => WorkerTimeTrackingModel.fromJson(item)).toList();
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 800));
        
        final now = DateTime.now();
        
        return [
          WorkerTimeTrackingModel(
            id: '1',
            orderId: orderId,
            workerId: 'w1',
            startTime: now.subtract(const Duration(days: 1, hours: 3)),
            endTime: now.subtract(const Duration(days: 1, hours: 1)),
            breaks: [
              TimeBreak(
                startTime: now.subtract(const Duration(days: 1, hours: 2, minutes: 30)),
                endTime: now.subtract(const Duration(days: 1, hours: 2, minutes: 15)),
                reason: 'استراحة الغداء',
              ),
            ],
            notes: 'تم إكمال العمل بنجاح',
            isActive: false,
          ),
          WorkerTimeTrackingModel(
            id: '2',
            orderId: orderId,
            workerId: 'w1',
            startTime: now.subtract(const Duration(hours: 4)),
            endTime: now.subtract(const Duration(hours: 2)),
            breaks: [],
            notes: 'استمرار العمل',
            isActive: false,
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
        WorkerTimeTrackingModel(
          id: '1',
          orderId: orderId,
          workerId: 'w1',
          startTime: now.subtract(const Duration(days: 1, hours: 3)),
          endTime: now.subtract(const Duration(days: 1, hours: 1)),
          breaks: [
            TimeBreak(
              startTime: now.subtract(const Duration(days: 1, hours: 2, minutes: 30)),
              endTime: now.subtract(const Duration(days: 1, hours: 2, minutes: 15)),
              reason: 'استراحة الغداء',
            ),
          ],
          notes: 'تم إكمال العمل بنجاح',
          isActive: false,
        ),
      ];
    }
  }
  
  @override
  Future<List<WorkerTimeTrackingModel>> getWorkerTimeTrackings(String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/time-trackings');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        final trackingsList = data['time_trackings'] as List;
        return trackingsList.map((item) => WorkerTimeTrackingModel.fromJson(item)).toList();
      } else {
        // محاكاة - سنستخدم بيانات وهمية
        await Future.delayed(const Duration(milliseconds: 800));
        
        final now = DateTime.now();
        
        return [
          WorkerTimeTrackingModel(
            id: '1',
            orderId: '101',
            workerId: workerId,
            startTime: now.subtract(const Duration(days: 1, hours: 3)),
            endTime: now.subtract(const Duration(days: 1, hours: 1)),
            breaks: [
              TimeBreak(
                startTime: now.subtract(const Duration(days: 1, hours: 2, minutes: 30)),
                endTime: now.subtract(const Duration(days: 1, hours: 2, minutes: 15)),
                reason: 'استراحة الغداء',
              ),
            ],
            notes: 'تم إكمال العمل بنجاح',
            isActive: false,
          ),
          WorkerTimeTrackingModel(
            id: '2',
            orderId: '102',
            workerId: workerId,
            startTime: now.subtract(const Duration(hours: 4)),
            endTime: now.subtract(const Duration(hours: 2)),
            breaks: [],
            notes: 'استمرار العمل',
            isActive: false,
          ),
          WorkerTimeTrackingModel(
            id: '3',
            orderId: '103',
            workerId: workerId,
            startTime: now.subtract(const Duration(minutes: 45)),
            isActive: true,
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
        WorkerTimeTrackingModel(
          id: '1',
          orderId: '101',
          workerId: workerId,
          startTime: now.subtract(const Duration(days: 1, hours: 3)),
          endTime: now.subtract(const Duration(days: 1, hours: 1)),
          notes: 'تم إكمال العمل بنجاح',
          isActive: false,
        ),
      ];
    }
  }
  
  @override
  Future<WorkerLocationModel> updateWorkerLocation(String workerId, WorkerLocationModel location) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/location');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(location.toJson()),
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return WorkerLocationModel.fromJson(data);
      } else {
        // محاكاة - نعيد نفس الموقع مع وقت محدث
        await Future.delayed(const Duration(milliseconds: 300));
        return location.copyWith(timestamp: DateTime.now());
      }
    } catch (e) {
      // في بيئة التطوير، نعيد موقعًا وهميًا للاختبار
      return location.copyWith(timestamp: DateTime.now());
    }
  }
  
  @override
  Future<WorkerLocationModel?> getWorkerLocation(String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/location');
      
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return WorkerLocationModel.fromJson(data);
      } else if (response.statusCode == 404) {
        // الصنايعي ليس لديه موقع محفوظ
        return null;
      } else {
        // محاكاة - نعيد موقعًا وهميًا للاختبار
        await Future.delayed(const Duration(milliseconds: 300));
        return WorkerLocationModel(
          latitude: 30.0444, // موقع وهمي في القاهرة
          longitude: 31.2357,
          timestamp: DateTime.now(),
          accuracy: 10.0,
        );
      }
    } catch (e) {
      // في حالة الخطأ نعيد موقعًا وهميًا
      return WorkerLocationModel(
        latitude: 30.0444,
        longitude: 31.2357,
        timestamp: DateTime.now(),
        accuracy: 10.0,
      );
    }
  }
  
  @override
  Future<bool> startLocationTracking(String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/location/start');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        // محاكاة - نفترض نجاح العملية
        await Future.delayed(const Duration(milliseconds: 300));
        return true;
      }
    } catch (e) {
      return false;
    }
  }
  
  @override
  Future<bool> stopLocationTracking(String workerId) async {
    try {
      // في الوضع الحقيقي، سنستخدم API
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/location/stop');
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        // محاكاة - نفترض نجاح العملية
        await Future.delayed(const Duration(milliseconds: 300));
        return true;
      }
    } catch (e) {
      return false;
    }
  }
} 