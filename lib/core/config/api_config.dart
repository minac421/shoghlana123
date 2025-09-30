// تكوين API للتطبيق
import 'package:flutter/foundation.dart';

class ApiConfig {
  // عنوان الخادم
  static const String baseUrl = 'https://api.shoglana.com';

  // مسارات API
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/user/profile';
  static const String orders = '/orders';
  static const String workers = '/workers';
  static const String services = '/services';
  static const String notifications = '/notifications';

  // مسارات خاصة بالصنايعي
  static const String workerStatus = '/workers/status';
  static const String workerAvailability = '/workers/availability';
  static const String workerOrders = '/workers/orders';
  static const String workerReviews = '/workers/reviews';

  // ترويسات HTTP
  static Map<String, String> headers({String? token}) {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // الحصول على عنوان URL كامل
  static String getUrl(String endpoint) {
    return baseUrl + endpoint;
  }
}

// إعدادات Supabase
class SupabaseConfig {
  // تُقرأ من متغيرات البيئة (لا تُخزن مفاتيح في العميل)
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: kDebugMode ? 'https://fsygfphjofamppztojag.supabase.co' : '',
  );
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: kDebugMode
        ? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZzeWdmcGhqb2ZhbXBwenRvamFnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE4NDQ1MDIsImV4cCI6MjA2NzQyMDUwMn0.LybEkzSzmejSs4T0GDdkmE1l0MqgrLwQyFIcItr6pcI'
        : '',
  );

  // أسماء الجداول في قاعدة البيانات
  static const String usersTable = 'users';
  static const String ordersTable = 'orders';
  static const String workersTable = 'workers';
  static const String servicesTable = 'services';
  static const String reviewsTable = 'reviews';
  static const String notificationsTable = 'notifications';

  // أسماء Storage buckets
  static const String profileImagesBucket = 'profile-images';
  static const String documentsBucket = 'documents';
  static const String orderImagesBucket = 'order-images';
  static const String chatImagesBucket = 'chat-images';
}

// إعدادات Google Sign In
class GoogleConfig {
  // اقرأ من البيئة لعدم تثبيت القيمة في العميل
  static const String webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: kDebugMode
        ? '536773168448-85no68dr89uqnkotmmcj74bhoo7ldpsn.apps.googleusercontent.com'
        : '',
  );
}
