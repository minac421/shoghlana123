import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/models/worker_status_model.dart';
import '../../domain/models/worker_request_model.dart';
import '../../domain/models/worker_active_order_model.dart';
import '../../domain/models/worker_time_tracking_model.dart';
import '../../domain/models/worker_location_model.dart';
import '../repositories/worker_repository.dart';

class WorkerRepositorySupabase implements WorkerRepository {
  final SupabaseClient supabaseClient;

  WorkerRepositorySupabase({required this.supabaseClient});

  // نحول user_id إلى workers.id لاستخدامه في جداول تربط على workers
  Future<String?> _getWorkerRowIdByUserId(String userId) async {
    try {
      final data = await supabaseClient
          .from(SupabaseConfig.workersTable)
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();
      return data != null ? data['id'] as String : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> updateAvailabilityStatus(
      String workerUserId, bool isAvailable) async {
    try {
      await supabaseClient.from(SupabaseConfig.workersTable).update({
        'is_available': isAvailable,
        'last_status_update': DateTime.now().toIso8601String(),
      }).eq('user_id', workerUserId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في تحديث حالة التواجد: $e');
    }
  }

  @override
  Future<WorkerStatusModel> getWorkerStatus(String workerUserId) async {
    try {
      final data = await supabaseClient
          .from(SupabaseConfig.workersTable)
          .select('*')
          .eq('user_id', workerUserId)
          .single();

      return WorkerStatusModel(
        isAvailable: data['is_available'] ?? false,
        lastStatusUpdate: DateTime.parse(
            data['last_status_update'] ?? DateTime.now().toIso8601String()),
        activeOrdersCount: data['active_orders_count'] ?? 0,
        completedOrdersCount: data['completed_orders_count'] ?? 0,
        totalEarningsToday: (data['total_earnings_today'] ?? 0).toDouble(),
        totalEarningsMonth: (data['total_earnings_month'] ?? 0).toDouble(),
        rating: (data['rating'] ?? 0).toDouble(),
      );
    } catch (e) {
      throw ServerException(message: 'فشل في جلب حالة الصنايعي: $e');
    }
  }

  @override
  Future<List<WorkerRequestModel>> getNearbyRequests(
      String workerUserId) async {
    try {
      // جلب الطلبات القريبة من موقع الصنايعي
      // يجب أن تكون الطلبات بحالة pending وبدون عامل مُعيَّن
      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .select('*')
          .eq('status', 'pending')
          .filter('worker_id', 'is', null)
          .order('created_at', ascending: false)
          .limit(10);

      print('🔍 عدد الطلبات المجلبة: ${data.length}'); // للتشخيص

      return data.map((item) => WorkerRequestModel.fromSupabase(item)).toList();
    } catch (e) {
      print('❌ خطأ في جلب الطلبات: $e'); // للتشخيص
      throw ServerException(message: 'فشل في جلب الطلبات القريبة: $e');
    }
  }

  @override
  Future<bool> acceptRequest(String workerUserId, String requestId) async {
    try {
      final workerRowId = await _getWorkerRowIdByUserId(workerUserId);
      if (workerRowId == null) {
        throw ServerException(message: 'لم يتم العثور على ملف الصنايعي');
      }
      await supabaseClient.from(SupabaseConfig.ordersTable).update({
        // نعتمد accepted كمعادل لحالة priceAgreed في التطبيق
        'status': 'accepted',
        'worker_id': workerRowId,
        // لا يوجد accepted_date في الschema الافتراضي
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', requestId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في قبول الطلب: $e');
    }
  }

  @override
  Future<bool> rejectRequest(String workerId, String requestId) async {
    try {
      await supabaseClient.from(SupabaseConfig.ordersTable).update({
        'status': 'cancelled',
        // 'rejection_reason' غير موجودة في الschema الافتراضي
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', requestId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في رفض الطلب: $e');
    }
  }

  @override
  Future<WorkerRequestModel> getRequestDetails(String requestId) async {
    try {
      print('🔍 [WorkerRepository] جاري البحث عن الطلب: $requestId');

      final response = await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .select('*')
          .eq('id', requestId);

      print('📊 [WorkerRepository] نتائج البحث: ${response.length} نتيجة');

      if (response.isEmpty) {
        print('❌ [WorkerRepository] لم يتم العثور على الطلب: $requestId');
        throw ServerException(message: 'لم يتم العثور على الطلب المطلوب');
      }

      if (response.length > 1) {
        print(
            '⚠️ [WorkerRepository] تم العثور على أكثر من طلب بنفس المعرف: ${response.length}');
      }

      final data = response.first;
      print('✅ [WorkerRepository] تم جلب بيانات الطلب بنجاح');

      return WorkerRequestModel.fromSupabase(data);
    } catch (e) {
      print('❌ [WorkerRepository] خطأ في جلب تفاصيل الطلب: $e');
      throw ServerException(message: 'فشل في جلب تفاصيل الطلب: $e');
    }
  }

  @override
  Future<List<WorkerActiveOrderModel>> getActiveOrders(
      String workerUserId) async {
    try {
      final workerRowId = await _getWorkerRowIdByUserId(workerUserId);
      if (workerRowId == null) {
        return [];
      }
      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .select('*')
          .eq('worker_id', workerRowId)
          .inFilter('status', ['accepted', 'in_progress']).order('updated_at',
              ascending: false);

      return data
          .map((item) => WorkerActiveOrderModel.fromSupabase(item))
          .toList();
    } catch (e) {
      throw ServerException(message: 'فشل في جلب الطلبات النشطة: $e');
    }
  }

  @override
  Future<bool> updateOrderStatus(String orderId, String status,
      {String? note}) async {
    try {
      // اجلب معرف مستخدم الصنايعي الحالي لتحويله إلى workers.id
      final currentUserId = supabaseClient.auth.currentUser?.id;
      String? workerRowId;
      if (currentUserId != null) {
        workerRowId = await _getWorkerRowIdByUserId(currentUserId);
      }
      // مواءمة الحالات مع قيود قاعدة البيانات
      String mappedStatus = status;
      if (status == 'arrived' || status == 'on_the_way') {
        mappedStatus = 'in_progress';
      } else if (status == 'rejected') {
        mappedStatus = 'cancelled';
      } else if (status == 'priceAgreed') {
        mappedStatus = 'accepted';
      } else if (status == 'negotiating') {
        mappedStatus = 'pending';
      } else if (status == 'paid') {
        mappedStatus = 'completed';
      }

      final updateData = {
        'status': mappedStatus,
        'updated_at': DateTime.now().toIso8601String(),
      };

      // في حال لم يكن الطلب مُعيَّنًا لعامل، عيّنه للعامل الحالي أثناء التحديث
      if (workerRowId != null) {
        updateData['worker_id'] = workerRowId;
      }

      // في حالة بدء التنفيذ، ولو لم تكن هناك قيمة سابقة للبداية
      if (mappedStatus == 'in_progress') {
        updateData['started_at'] = DateTime.now().toIso8601String();
      }

      await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .update(updateData)
          .eq('id', orderId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في تحديث حالة الطلب: $e');
    }
  }

  @override
  Future<bool> addOrderNote(String orderId, String note) async {
    try {
      // لا يوجد عمود notes في الschema الحالي؛ نُحدّث فقط updated_at كتأكيد
      await supabaseClient.from(SupabaseConfig.ordersTable).update({
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', orderId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في إضافة الملاحظة: $e');
    }
  }

  @override
  Future<bool> uploadOrderImage(String orderId, String imagePath) async {
    try {
      final file = File(imagePath);
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${file.uri.pathSegments.last}';
      final filePath = 'orders/$orderId/$fileName';

      await supabaseClient.storage
          .from(SupabaseConfig.orderImagesBucket)
          .upload(filePath, file);

      final publicUrl = supabaseClient.storage
          .from(SupabaseConfig.orderImagesBucket)
          .getPublicUrl(filePath);

      // تحديث الطلب بإضافة الصورة
      await supabaseClient.from(SupabaseConfig.ordersTable).update({
        'images': [publicUrl],
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', orderId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في رفع الصورة: $e');
    }
  }

  @override
  Future<bool> completeOrder(String orderId,
      {required double finalPrice, String? note}) async {
    try {
      await supabaseClient.from(SupabaseConfig.ordersTable).update({
        'status': 'completed',
        'final_price': finalPrice,
        // يستخدم الschema حقل completed_at
        'completed_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', orderId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في إكمال الطلب: $e');
    }
  }

  @override
  Future<WorkerTimeTrackingModel> startTimeTracking(
      String orderId, String workerUserId) async {
    try {
      final workerRowId = await _getWorkerRowIdByUserId(workerUserId);
      if (workerRowId == null) {
        throw ServerException(message: 'لم يتم العثور على ملف الصنايعي');
      }
      final trackingData = {
        'order_id': orderId,
        'worker_id': workerRowId,
        'start_time': DateTime.now().toIso8601String(),
        'is_active': true,
      };

      final List<dynamic> data = await supabaseClient
          .from('time_trackings')
          .insert(trackingData)
          .select();

      if (data.isEmpty) {
        throw ServerException(message: 'فشل في بدء تتبع الوقت');
      }

      return WorkerTimeTrackingModel.fromSupabase(data.first);
    } catch (e) {
      throw ServerException(message: 'فشل في بدء تتبع الوقت: $e');
    }
  }

  @override
  Future<WorkerTimeTrackingModel> stopTimeTracking(String timeTrackingId,
      {String? note}) async {
    try {
      final List<dynamic> data = await supabaseClient
          .from('time_trackings')
          .update({
            'end_time': DateTime.now().toIso8601String(),
            'notes': note,
            'is_active': false,
          })
          .eq('id', timeTrackingId)
          .select();

      if (data.isEmpty) {
        throw ServerException(message: 'فشل في إيقاف تتبع الوقت');
      }

      return WorkerTimeTrackingModel.fromSupabase(data.first);
    } catch (e) {
      throw ServerException(message: 'فشل في إيقاف تتبع الوقت: $e');
    }
  }

  @override
  Future<WorkerTimeTrackingModel> pauseTimeTracking(String timeTrackingId,
      {String? reason}) async {
    try {
      // إضافة استراحة جديدة
      final breakData = {
        'time_tracking_id': timeTrackingId,
        'start_time': DateTime.now().toIso8601String(),
        'reason': reason,
      };

      await supabaseClient.from('time_breaks').insert(breakData);

      // جلب تفاصيل التتبع المحدث
      final data = await supabaseClient
          .from('time_trackings')
          .select('*')
          .eq('id', timeTrackingId)
          .single();

      return WorkerTimeTrackingModel.fromSupabase(data);
    } catch (e) {
      throw ServerException(message: 'فشل في إيقاف تتبع الوقت مؤقتاً: $e');
    }
  }

  @override
  Future<WorkerTimeTrackingModel> resumeTimeTracking(
      String timeTrackingId) async {
    try {
      // إنهاء الاستراحة الحالية
      await supabaseClient
          .from('time_breaks')
          .update({'end_time': DateTime.now().toIso8601String()})
          .eq('time_tracking_id', timeTrackingId)
          .isFilter('end_time', null);

      // جلب تفاصيل التتبع المحدث
      final data = await supabaseClient
          .from('time_trackings')
          .select('*')
          .eq('id', timeTrackingId)
          .single();

      return WorkerTimeTrackingModel.fromSupabase(data);
    } catch (e) {
      throw ServerException(message: 'فشل في استئناف تتبع الوقت: $e');
    }
  }

  @override
  Future<List<WorkerTimeTrackingModel>> getOrderTimeTrackings(
      String orderId) async {
    try {
      final List<dynamic> data = await supabaseClient
          .from('time_trackings')
          .select('*')
          .eq('order_id', orderId)
          .order('start_time', ascending: false);

      return data
          .map((item) => WorkerTimeTrackingModel.fromSupabase(item))
          .toList();
    } catch (e) {
      throw ServerException(message: 'فشل في جلب سجلات تتبع الوقت للطلب: $e');
    }
  }

  @override
  Future<List<WorkerTimeTrackingModel>> getWorkerTimeTrackings(
      String workerUserId) async {
    try {
      final workerRowId = await _getWorkerRowIdByUserId(workerUserId);
      if (workerRowId == null) {
        return [];
      }
      final List<dynamic> data = await supabaseClient
          .from('time_trackings')
          .select('*')
          .eq('worker_id', workerRowId)
          .order('start_time', ascending: false);

      return data
          .map((item) => WorkerTimeTrackingModel.fromSupabase(item))
          .toList();
    } catch (e) {
      throw ServerException(
          message: 'فشل في جلب سجلات تتبع الوقت للصنايعي: $e');
    }
  }

  @override
  Future<WorkerLocationModel> updateWorkerLocation(
      String workerUserId, WorkerLocationModel location) async {
    try {
      final workerRowId = await _getWorkerRowIdByUserId(workerUserId);
      if (workerRowId == null) {
        throw ServerException(message: 'لم يتم العثور على ملف الصنايعي');
      }
      final locationData = {
        'worker_id': workerRowId,
        'latitude': location.latitude,
        'longitude': location.longitude,
        'accuracy': location.accuracy,
        'heading': location.heading,
        'speed': location.speed,
        'timestamp': location.timestamp.toIso8601String(),
      };

      await supabaseClient.from('worker_locations').upsert(locationData);

      return location;
    } catch (e) {
      throw ServerException(message: 'فشل في تحديث موقع الصنايعي: $e');
    }
  }

  @override
  Future<WorkerLocationModel?> getWorkerLocation(String workerUserId) async {
    try {
      final workerRowId = await _getWorkerRowIdByUserId(workerUserId);
      if (workerRowId == null) {
        return null;
      }
      final data = await supabaseClient
          .from('worker_locations')
          .select('*')
          .eq('worker_id', workerRowId)
          .order('timestamp', ascending: false)
          .limit(1);

      if (data.isEmpty) {
        return null;
      }

      return WorkerLocationModel.fromSupabase(data.first);
    } catch (e) {
      return null; // إرجاع null في حالة عدم وجود موقع محفوظ
    }
  }

  @override
  Future<bool> startLocationTracking(String workerUserId) async {
    try {
      await supabaseClient.from(SupabaseConfig.workersTable).update({
        'location_tracking_active': true,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('user_id', workerUserId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في بدء تتبع الموقع: $e');
    }
  }

  @override
  Future<bool> stopLocationTracking(String workerUserId) async {
    try {
      await supabaseClient.from(SupabaseConfig.workersTable).update({
        'location_tracking_active': false,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('user_id', workerUserId);

      return true;
    } catch (e) {
      throw ServerException(message: 'فشل في إيقاف تتبع الموقع: $e');
    }
  }
}
