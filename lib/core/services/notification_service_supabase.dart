import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/api_config.dart';
import 'notification_service.dart';

/// تطبيق حقيقي لخدمة الإشعارات باستخدام Supabase Realtime للإشعارات الفورية
class NotificationServiceSupabase implements NotificationService {
  final SupabaseClient supabaseClient;

  NotificationServiceSupabase({required this.supabaseClient});

  @override
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      // إنشاء الإشعار في قاعدة البيانات
      final notificationData = {
        'user_id': userId,
        'title': title,
        'body': body,
        'data': data != null ? jsonEncode(data) : null,
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      };

      await supabaseClient
          .from(SupabaseConfig.notificationsTable)
          .insert(notificationData);

      // إرسال إشعار فوري - سيتم معالجته بواسطة database triggers
      // يمكن إضافة FCM push notification هنا لاحقاً

      print('✅ تم إرسال إشعار إلى المستخدم: $userId');
    } catch (e) {
      print('❌ فشل في إرسال الإشعار: $e');
      throw Exception('فشل في إرسال الإشعار: $e');
    }
  }

  @override
  Future<void> sendNotificationToMany({
    required List<String> userIds,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      // إنشاء إشعارات متعددة في قاعدة البيانات
      final notifications = userIds
          .map((userId) => {
                'user_id': userId,
                'title': title,
                'body': body,
                'data': data != null ? jsonEncode(data) : null,
                'is_read': false,
                'created_at': DateTime.now().toIso8601String(),
              })
          .toList();

      await supabaseClient
          .from(SupabaseConfig.notificationsTable)
          .insert(notifications);

      // سيتم معالجة الإشعارات الفورية بواسطة database triggers
      // يمكن إضافة FCM push notifications للمستخدمين لاحقاً

      print('✅ تم إرسال إشعار إلى ${userIds.length} مستخدم');
    } catch (e) {
      print('❌ فشل في إرسال الإشعارات المتعددة: $e');
      throw Exception('فشل في إرسال الإشعارات: $e');
    }
  }

  @override
  Future<void> registerDeviceToken({
    required String userId,
    required String deviceToken,
  }) async {
    try {
      // حفظ أو تحديث device token في قاعدة البيانات
      await supabaseClient.from(SupabaseConfig.usersTable).update({
        'device_token': deviceToken,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);

      print('✅ تم تسجيل device token للمستخدم: $userId');
    } catch (e) {
      print('❌ فشل في تسجيل device token: $e');
      throw Exception('فشل في تسجيل device token: $e');
    }
  }

  /// إضافة methods إضافية لإدارة الإشعارات

  /// الاشتراك في الإشعارات الفورية للمستخدم
  Stream<List<Map<String, dynamic>>> subscribeToNotifications(String userId) {
    return supabaseClient
        .from(SupabaseConfig.notificationsTable)
        .stream(primaryKey: ['id']).eq('user_id', userId);
  }

  /// تحديد الإشعار كمقروء
  Future<void> markAsRead(String notificationId) async {
    try {
      await supabaseClient
          .from(SupabaseConfig.notificationsTable)
          .update({'is_read': true}).eq('id', notificationId);
    } catch (e) {
      print('❌ فشل في تحديد الإشعار كمقروء: $e');
    }
  }

  /// حذف إشعار
  Future<void> deleteNotification(String notificationId) async {
    try {
      await supabaseClient
          .from(SupabaseConfig.notificationsTable)
          .delete()
          .eq('id', notificationId);
    } catch (e) {
      print('❌ فشل في حذف الإشعار: $e');
    }
  }

  /// جلب الإشعارات للمستخدم
  Future<List<Map<String, dynamic>>> getUserNotifications(String userId,
      {int limit = 50}) async {
    try {
      final data = await supabaseClient
          .from(SupabaseConfig.notificationsTable)
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      print('❌ فشل في جلب الإشعارات: $e');
      return [];
    }
  }

  /// جلب عدد الإشعارات غير المقروءة
  Future<int> getUnreadCount(String userId) async {
    try {
      final data = await supabaseClient
          .from(SupabaseConfig.notificationsTable)
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);

      return data.length;
    } catch (e) {
      print('❌ فشل في جلب عدد الإشعارات غير المقروءة: $e');
      return 0;
    }
  }
}
