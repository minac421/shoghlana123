import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotifications();
  Future<bool> markAsRead(String notificationId);
  Future<bool> markAllAsRead();
  Future<bool> deleteNotification(String notificationId);
  Future<int> getUnreadCount();
}

class NotificationRepositoryImpl implements NotificationRepository {
  final http.Client client;
  
  NotificationRepositoryImpl({required this.client});
  
  // قائمة إشعارات تجريبية للاختبار
  final List<NotificationModel> _mockNotifications = [
    NotificationModel(
      id: '1',
      title: 'طلب جديد',
      body: 'تم قبول طلبك بنجاح وسيصل العامل في الوقت المحدد',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      type: NotificationType.order,
      isRead: false,
      data: {'orderId': '123'},
    ),
    NotificationModel( 
      id: '2',
      title: 'رسالة جديدة',
      body: 'لديك رسالة جديدة من أحمد حول طلبك',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      type: NotificationType.message,
      isRead: true,
      data: {'conversationId': '456'},
    ),
    NotificationModel(
      id: '3',
      title: 'خصم 20%',
      body: 'احصل على خصم 20% على خدمات السباكة لمدة أسبوع',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.promotion,
      isRead: false,
      imageUrl: 'https://via.placeholder.com/150',
    ),
    NotificationModel(
      id: '4',
      title: 'تحديث النظام',
      body: 'تم تحديث التطبيق إلى النسخة الجديدة',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      type: NotificationType.system,
      isRead: true,
    ),
    NotificationModel(
      id: '5',
      title: 'تقييم الخدمة',
      body: 'لا تنسى تقييم الخدمة التي تلقيتها مؤخرًا',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      type: NotificationType.order,
      isRead: false,
      data: {'orderId': '789'},
    ),
  ];
  
  @override
  Future<List<NotificationModel>> getNotifications() async {
    // في تطبيق حقيقي، هنا سيتم الاتصال بالخادم API
    // لكن لأغراض التطوير، سنستخدم بيانات تجريبية
    await Future.delayed(const Duration(milliseconds: 800)); // تأخير تجريبي
    
    // ترتيب الإشعارات بتاريخ الإنشاء (الأحدث أولاً)
    final notifications = [..._mockNotifications];
    notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return notifications;
  }
  
  @override
  Future<bool> markAsRead(String notificationId) async {
    // في تطبيق حقيقي، هنا سيتم إرسال طلب للخادم لتحديث حالة القراءة
    await Future.delayed(const Duration(milliseconds: 300)); // تأخير تجريبي
    
    final index = _mockNotifications.indexWhere((notification) => notification.id == notificationId);
    if (index != -1) {
      _mockNotifications[index] = _mockNotifications[index].copyWith(isRead: true);
      return true;
    }
    
    return false;
  }
  
  @override
  Future<bool> markAllAsRead() async {
    // في تطبيق حقيقي، هنا سيتم إرسال طلب للخادم لتحديث حالة القراءة لجميع الإشعارات
    await Future.delayed(const Duration(milliseconds: 500)); // تأخير تجريبي
    
    for (var i = 0; i < _mockNotifications.length; i++) {
      _mockNotifications[i] = _mockNotifications[i].copyWith(isRead: true);
    }
    
    return true;
  }
  
  @override
  Future<bool> deleteNotification(String notificationId) async {
    // في تطبيق حقيقي، هنا سيتم إرسال طلب للخادم لحذف الإشعار
    await Future.delayed(const Duration(milliseconds: 300)); // تأخير تجريبي
    
    final index = _mockNotifications.indexWhere((notification) => notification.id == notificationId);
    if (index != -1) {
      _mockNotifications.removeAt(index);
      return true;
    }
    
    return false;
  }
  
  @override
  Future<int> getUnreadCount() async {
    // في تطبيق حقيقي، هنا سيتم الحصول على عدد الإشعارات غير المقروءة من الخادم
    await Future.delayed(const Duration(milliseconds: 200)); // تأخير تجريبي
    
    return _mockNotifications.where((notification) => !notification.isRead).length;
  }
} 