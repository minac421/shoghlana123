import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/order_model.dart';

abstract class OrderRepository {
  // الحصول على جميع الطلبات مع إمكانية تصفية حسب الحالة
  Future<List<OrderModel>> getOrders({String? status});
  
  // الحصول على طلب بواسطة معرفه
  Future<OrderModel> getOrderById(String id);
  
  // إنشاء طلب جديد
  Future<OrderModel> createOrder(OrderModel order);
  
  // تحديث طلب حالي
  Future<OrderModel> updateOrder(OrderModel order);
  
  // حذف طلب
  Future<void> deleteOrder(String id);
  
  // الحصول على طلبات خاصة بصنايعي معين
  Future<List<OrderModel>> getOrdersByWorkerId(String workerId, {String? status});
  
  // الحصول على طلبات خاصة بعميل معين
  Future<List<OrderModel>> getOrdersByClientId(String clientId, {String? status});
  
  // البحث عن طلبات قريبة من موقع معين
  Future<List<OrderModel>> searchNearbyOrders(double latitude, double longitude, double radiusKm);
  
  // رفع صورة متعلقة بالطلب
  Future<String> uploadOrderImage(String orderId, File image);
}

// تنفيذ يستخدم بيانات وهمية محلية 
class MockOrderRepository implements OrderRepository {
  final List<OrderModel> _orders = [];
  
  MockOrderRepository() {
    _generateMockOrders();
  }
  
  void _generateMockOrders() {
    // وهمي للسباكة
    _orders.add(
      OrderModel(
        id: '1001',
        serviceName: 'تصليح تسرب مياه',
        description: 'تسرب مياه في الحمام الرئيسي تحت الأحواض',
        location: 'القاهرة، المهندسين، شارع سوريا',
        price: 150.0,
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: OrderStatus.pending,
        clientId: 'client_1',
        clientName: 'أحمد محمد',
        images: [
          'https://via.placeholder.com/150/0000FF/FFFFFF?text=تسرب+مياه',
          'https://via.placeholder.com/150/FF0000/FFFFFF?text=حوض+مكسور',
        ],
        latitude: 30.062914,
        longitude: 31.219498,
        estimatedDuration: 120,
      ),
    );
    
    // وهمي للكهرباء
    _orders.add(
      OrderModel(
        id: '1002',
        serviceName: 'صيانة كهرباء',
        description: 'انقطاع متكرر في الكهرباء في غرفة المعيشة وحاجة لتغيير اللمبات',
        location: 'القاهرة، مدينة نصر، شارع مصطفى النحاس',
        price: 200.0,
        date: DateTime.now().subtract(const Duration(days: 4)),
        status: OrderStatus.active,
        clientId: 'client_2',
        clientName: 'سارة أحمد',
        workerId: 'worker_1',
        workerName: 'محمد علي',
        latitude: 30.057594, 
        longitude: 31.338327,
        estimatedDuration: 90,
      ),
    );
    
    // وهمي للصيانة
    _orders.add(
      OrderModel(
        id: '1003',
        serviceName: 'صيانة تكييف',
        description: 'التكييف يصدر صوت عالي وتسرب مياه من الوحدة الداخلية',
        location: 'القاهرة، المعادي، شارع 9',
        price: 350.0,
        date: DateTime.now().subtract(const Duration(days: 8)),
        status: OrderStatus.completed,
        completionDate: DateTime.now().subtract(const Duration(days: 6)),
        clientId: 'client_3',
        clientName: 'محمود السيد',
        workerId: 'worker_2',
        workerName: 'أحمد حسن',
        rating: 4.5,
        comment: 'خدمة ممتازة وسريعة، سعر مناسب',
        latitude: 29.977285, 
        longitude: 31.254012,
      ),
    );
    
    // وهمي مرفوض
    _orders.add(
      OrderModel(
        id: '1004',
        serviceName: 'دهان منزل',
        description: 'دهان غرفتين وصالة بلون أبيض وغرفة أطفال بلون أزرق',
        location: 'القاهرة، 6 أكتوبر، الحي الثامن',
        price: 2500.0,
        date: DateTime.now().subtract(const Duration(days: 10)),
        status: OrderStatus.rejected,
        rejectionReason: 'غير متوفر في هذا التاريخ',
        clientId: 'client_4',
        clientName: 'فاطمة محمد',
        workerId: 'worker_3',
        workerName: 'خالد الدهان',
        latitude: 29.973201, 
        longitude: 30.916966,
      ),
    );
    
    // وهمي ملغي
    _orders.add(
      OrderModel(
        id: '1005',
        serviceName: 'نجارة',
        description: 'تصليح باب خشب مكسور وتركيب قفل جديد',
        location: 'القاهرة، العبور، الحي الأول',
        price: 180.0,
        date: DateTime.now().subtract(const Duration(days: 5)),
        status: OrderStatus.cancelled,
        cancellationReason: 'حلت المشكلة بطريقة أخرى',
        clientId: 'client_5',
        clientName: 'عمرو خالد',
        latitude: 30.212385, 
        longitude: 31.453570,
      ),
    );
  }

  @override
  Future<List<OrderModel>> getOrders({String? status}) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 800));
    
    if (status != null) {
      // تحويل النص إلى OrderStatus
      final statusEnum = _getStatusFromString(status);
      if (statusEnum != null) {
        return _orders.where((order) => order.status == statusEnum).toList();
      }
    }
    
    return _orders;
  }
  
  OrderStatus? _getStatusFromString(String status) {
    try {
      return OrderStatus.values.firstWhere(
        (s) => s.toString().split('.').last.toLowerCase() == status.toLowerCase()
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 500));
    
    final order = _orders.firstWhere(
      (order) => order.id == id,
      orElse: () => throw Exception('الطلب غير موجود'),
    );
    
    return order;
  }

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(seconds: 1));
    
    _orders.add(order);
    return order;
  }

  @override
  Future<OrderModel> updateOrder(OrderModel order) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 800));
    
    final index = _orders.indexWhere((o) => o.id == order.id);
    
    if (index != -1) {
      _orders[index] = order;
      return order;
    } else {
      throw Exception('الطلب غير موجود');
    }
  }

  @override
  Future<void> deleteOrder(String id) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 700));
    
    final index = _orders.indexWhere((o) => o.id == id);
    
    if (index != -1) {
      _orders.removeAt(index);
    } else {
      throw Exception('الطلب غير موجود');
    }
  }

  @override
  Future<List<OrderModel>> getOrdersByWorkerId(String workerId, {String? status}) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 700));
    
    // تصفية حسب معرف العامل
    var filteredOrders = _orders.where((order) => order.workerId == workerId).toList();
    
    // تصفية إضافية حسب الحالة إذا تم تحديدها
      if (status != null) {
      final statusEnum = _getStatusFromString(status);
      if (statusEnum != null) {
        filteredOrders = filteredOrders.where((order) => order.status == statusEnum).toList();
      }
    }
    
    return filteredOrders;
  }

  @override
  Future<List<OrderModel>> getOrdersByClientId(String clientId, {String? status}) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 700));
    
    // تصفية حسب معرف العميل
    var filteredOrders = _orders.where((order) => order.clientId == clientId).toList();
    
    // تصفية إضافية حسب الحالة إذا تم تحديدها
      if (status != null) {
      final statusEnum = _getStatusFromString(status);
      if (statusEnum != null) {
        filteredOrders = filteredOrders.where((order) => order.status == statusEnum).toList();
      }
    }
    
    return filteredOrders;
  }

  @override
  Future<List<OrderModel>> searchNearbyOrders(double latitude, double longitude, double radiusKm) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 900));
    
    // تصفية الطلبات حسب المسافة
    final nearbyOrders = _orders.where((order) {
      // التأكد من وجود إحداثيات للطلب
      if (order.latitude == null || order.longitude == null) {
        return false;
      }
      
      // حساب المسافة بين الموقع المطلوب وموقع الطلب
      final distance = _calculateDistance(
        latitude, longitude, 
        order.latitude!, order.longitude!
      );
      
      // إرجاع الطلبات ضمن نطاق المسافة المحددة
      return distance <= radiusKm;
    }).toList();
    
    return nearbyOrders;
  }

  // حساب المسافة بين نقطتين باستخدام صيغة هافرسين
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const radius = 6371.0; // نصف قطر الأرض بالكيلومتر
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = 
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * 
        sin(dLon / 2) * sin(dLon / 2);
        
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return radius * c; // المسافة بالكيلومترات
  }
  
  // تحويل الدرجات إلى راديان
  double _toRadians(double degree) {
    return degree * pi / 180;
  }

  @override
  Future<String> uploadOrderImage(String orderId, File image) async {
    // محاكاة تأخير تحميل الصورة
    await Future.delayed(const Duration(seconds: 2));
    
    // تحقق من وجود الطلب
    final order = _orders.firstWhere(
      (order) => order.id == orderId,
      orElse: () => throw Exception('الطلب غير موجود'),
    );
    
    // محاكاة معالجة الصورة وإرجاع URL وهمي
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';
    final mockUrl = 'https://example.com/uploads/$orderId/$fileName';
      
    return mockUrl;
  }
} 