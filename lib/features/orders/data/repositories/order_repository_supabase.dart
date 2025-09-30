import 'dart:io';
import 'dart:math' as math;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/order_model.dart';
import '../repositories/order_repository.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/errors/exceptions.dart';

class OrderRepositorySupabase implements OrderRepository {
  final SupabaseClient supabaseClient;

  OrderRepositorySupabase({required this.supabaseClient});

  // تحويل معرف مستخدم الصنايعي (supabase auth user id)
  // إلى معرف صف العامل في جدول workers (workers.id)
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

  String _toDbStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.negotiating:
        // لا يوجد في DB الافتراضي، نحتفظ بها كـ pending حتى يتم توسيع الschema
        return 'pending';
      case OrderStatus.priceAgreed:
        // نعتبرها accepted في DB
        return 'accepted';
      case OrderStatus.active:
        return 'in_progress';
      case OrderStatus.completed:
        return 'completed';
      case OrderStatus.paid:
        // لا يوجد في DB الافتراضي، نعتبرها completed
        return 'completed';
      case OrderStatus.cancelled:
        return 'cancelled';
      case OrderStatus.rejected:
        // لا يوجد في DB الافتراضي، نعتبرها cancelled مع وجود سبب الرفض
        return 'cancelled';
    }
  }

  String _mapUiStatusToDb(String status) {
    switch (status) {
      case 'active':
        return 'in_progress';
      case 'priceAgreed':
        return 'accepted';
      case 'paid':
        return 'completed';
      case 'rejected':
        return 'cancelled';
      case 'negotiating':
        return 'pending';
      default:
        return status; // pending, completed, cancelled ...
    }
  }

  @override
  Future<List<OrderModel>> getOrders({String? status}) async {
    try {
      var query = supabaseClient
          .from(SupabaseConfig.ordersTable)
          .select('*, workers:worker_id(user_id, name)');

      if (status != null) {
        query = query.eq('status', _mapUiStatusToDb(status));
      }

      final List<dynamic> data =
          await query.order('created_at', ascending: false);

      // تطبيع worker_id ليحمل user_id لاستخدامه في الواجهة
      final normalized = data.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        final workers = map['workers'] as Map<String, dynamic>?;
        if (workers != null && workers['user_id'] != null) {
          map['worker_id'] = workers['user_id'];
          map['worker_name'] = map['worker_name'] ?? workers['name'];
        }
        return map;
      }).toList();

      return normalized.map((item) => OrderModel.fromSupabase(item)).toList();
    } catch (e) {
      throw ServerException(message: 'فشل في جلب الطلبات: $e');
    }
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    try {
      final data = await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .select('*, workers:worker_id(user_id, name)')
          .eq('id', id)
          .single();

      final map = Map<String, dynamic>.from(data as Map);
      final workers = map['workers'] as Map<String, dynamic>?;
      if (workers != null && workers['user_id'] != null) {
        map['worker_id'] = workers['user_id'];
        map['worker_name'] = map['worker_name'] ?? workers['name'];
      }

      return OrderModel.fromSupabase(map);
    } catch (e) {
      throw ServerException(message: 'فشل في جلب تفاصيل الطلب: $e');
    }
  }

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    try {
      // إن كان تم تمرير workerId كمعرف مستخدم، حوله إلى workers.id للتخزين
      String? workerIdForDb;
      if (order.workerId != null) {
        workerIdForDb = await _getWorkerRowIdByUserId(order.workerId!);
        workerIdForDb ??= order.workerId; // في أسوأ الحالات نخزن كما أتى
      }
      final orderData = {
        'title': order.serviceName, // مطلوب في Supabase
        'service_name': order.serviceName,
        'description': order.description,
        'location': order.location,
        'location_address': order.location, // مطلوب في Supabase
        'category': order.serviceName, // مطلوب في Supabase
        'price': order.price,
        'client_id': order.clientId,
        'client_name': order.clientName,
        'location_lat': order.latitude, // تصحيح اسم العمود
        'location_lng': order.longitude, // تصحيح اسم العمود
        'estimated_duration': order.estimatedDuration,
        'status': _toDbStatus(order.status),
        'images': order.images,
        if (workerIdForDb != null) 'worker_id': workerIdForDb,
        'created_at': DateTime.now().toIso8601String(),
      };

      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .insert(orderData)
          .select();

      if (data.isEmpty) {
        throw ServerException(message: 'فشل في إنشاء الطلب');
      }

      return OrderModel.fromSupabase(data.first);
    } catch (e) {
      throw ServerException(message: 'فشل في إنشاء الطلب: $e');
    }
  }

  @override
  Future<OrderModel> updateOrder(OrderModel order) async {
    try {
      // إن كان تم تمرير workerId كمعرف مستخدم، حوله إلى workers.id قبل التخزين
      String? workerIdForDb;
      if (order.workerId != null) {
        workerIdForDb = await _getWorkerRowIdByUserId(order.workerId!);
        workerIdForDb ??= order.workerId;
      }
      final orderData = {
        'service_name': order.serviceName,
        'description': order.description,
        'location': order.location,
        'price': order.price,
        'status': _toDbStatus(order.status),
        'worker_id': workerIdForDb,
        'worker_name': order.workerName,
        'rating': order.rating,
        'comment': order.comment,
        'completed_at': order.completionDate?.toIso8601String(),
        'final_price': order.finalPrice,
        'updated_at': DateTime.now().toIso8601String(),
      };

      // تواريخ مشتقة من الحالة
      final mapped = _toDbStatus(order.status);
      if (mapped == 'accepted') {
        orderData['accepted_date'] =
            (order.acceptedDate ?? DateTime.now()).toIso8601String();
      }
      if (mapped == 'in_progress') {
        orderData['started_at'] =
            (order.startedDate ?? DateTime.now()).toIso8601String();
      }

      final List<dynamic> data = await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .update(orderData)
          .eq('id', order.id)
          .select();

      if (data.isEmpty) {
        throw ServerException(message: 'فشل في تحديث الطلب');
      }

      return OrderModel.fromSupabase(data.first);
    } catch (e) {
      throw ServerException(message: 'فشل في تحديث الطلب: $e');
    }
  }

  @override
  Future<void> deleteOrder(String id) async {
    try {
      await supabaseClient
          .from(SupabaseConfig.ordersTable)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw ServerException(message: 'فشل في حذف الطلب: $e');
    }
  }

  @override
  Future<List<OrderModel>> getOrdersByWorkerId(String workerId,
      {String? status}) async {
    try {
      // workerId هنا هو user_id، لذا ننضم على workers ونرشح بـ user_id
      var query = supabaseClient
          .from(SupabaseConfig.ordersTable)
          .select('*, workers:worker_id(user_id, name)')
          .eq('workers.user_id', workerId);

      if (status != null) {
        query = query.eq('status', _mapUiStatusToDb(status));
      }

      final List<dynamic> data =
          await query.order('created_at', ascending: false);

      final normalized = data.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        final workers = map['workers'] as Map<String, dynamic>?;
        if (workers != null && workers['user_id'] != null) {
          map['worker_id'] = workers['user_id'];
          map['worker_name'] = map['worker_name'] ?? workers['name'];
        }
        return map;
      }).toList();

      return normalized.map((item) => OrderModel.fromSupabase(item)).toList();
    } catch (e) {
      throw ServerException(message: 'فشل في جلب طلبات الصنايعي: $e');
    }
  }

  @override
  Future<List<OrderModel>> getOrdersByClientId(String clientId,
      {String? status}) async {
    try {
      var query = supabaseClient
          .from(SupabaseConfig.ordersTable)
          .select('*, workers:worker_id(user_id, name)')
          .eq('client_id', clientId);

      if (status != null) {
        query = query.eq('status', _mapUiStatusToDb(status));
      }

      final List<dynamic> data =
          await query.order('created_at', ascending: false);

      final normalized = data.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        final workers = map['workers'] as Map<String, dynamic>?;
        if (workers != null && workers['user_id'] != null) {
          map['worker_id'] = workers['user_id'];
          map['worker_name'] = map['worker_name'] ?? workers['name'];
        }
        return map;
      }).toList();

      return normalized.map((item) => OrderModel.fromSupabase(item)).toList();
    } catch (e) {
      throw ServerException(message: 'فشل في جلب طلبات العميل: $e');
    }
  }

  @override
  Future<List<OrderModel>> searchNearbyOrders(
      double latitude, double longitude, double radiusKm) async {
    try {
      // استخدام PostgREST function للبحث الجغرافي
      final List<dynamic> data =
          await supabaseClient.rpc('get_nearby_orders', params: {
        'user_lat': latitude,
        'user_lng': longitude,
        'radius_km': radiusKm,
      });

      return data.map((item) => OrderModel.fromSupabase(item)).toList();
    } catch (e) {
      // fallback: جلب جميع الطلبات وتصفيتها محلياً
      final allOrders = await getOrders(status: 'pending');
      return allOrders.where((order) {
        final distance = _calculateDistance(
            latitude, longitude, order.latitude ?? 0, order.longitude ?? 0);
        return distance <= radiusKm;
      }).toList();
    }
  }

  @override
  Future<String> uploadOrderImage(String orderId, File image) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';
      final filePath = 'orders/$orderId/$fileName';

      await supabaseClient.storage
          .from(SupabaseConfig.orderImagesBucket)
          .upload(filePath, image);

      final String publicUrl = supabaseClient.storage
          .from(SupabaseConfig.orderImagesBucket)
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw ServerException(message: 'فشل في رفع الصورة: $e');
    }
  }

  // حساب المسافة بين نقطتين جغرافيتين
  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const radius = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return radius * c;
  }

  double _toRadians(double degree) {
    return degree * math.pi / 180;
  }
}
