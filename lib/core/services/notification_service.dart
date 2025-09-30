import 'dart:convert';

/// واجهة خدمة الإشعارات
abstract class NotificationService {
  /// إرسال إشعار إلى مستخدم محدد
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  });

  /// إرسال إشعار إلى مجموعة من المستخدمين
  Future<void> sendNotificationToMany({
    required List<String> userIds,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  });

  /// تسجيل توكن الجهاز للمستخدم
  Future<void> registerDeviceToken({
    required String userId,
    required String deviceToken,
  });
}

/// تنفيذ وهمي لخدمة الإشعارات (للاختبار)
class MockNotificationService implements NotificationService {
  @override
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    print('(وهمي) إرسال إشعار إلى المستخدم: $userId');
    print('العنوان: $title');
    print('المحتوى: $body');
    if (data != null) {
      print('البيانات: ${jsonEncode(data)}');
    }
  }

  @override
  Future<void> sendNotificationToMany({
    required List<String> userIds,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    print('(وهمي) إرسال إشعار إلى ${userIds.length} مستخدم');
    print('العنوان: $title');
    print('المحتوى: $body');
    if (data != null) {
      print('البيانات: ${jsonEncode(data)}');
    }
  }

  @override
  Future<void> registerDeviceToken({
    required String userId,
    required String deviceToken,
  }) async {
    print('(وهمي) تسجيل توكن الجهاز للمستخدم: $userId');
    print('توكن الجهاز: $deviceToken');
  }
} 