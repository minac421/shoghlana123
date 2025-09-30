import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/api/api_client.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient client;
  final GoogleSignIn _googleSignIn;
  final supabase.SupabaseClient _supabaseClient;

  AuthRepositoryImpl({
    required this.client,
    GoogleSignIn? googleSignIn,
    supabase.SupabaseClient? supabaseClient,
  })  : _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _supabaseClient = supabaseClient ?? supabase.Supabase.instance.client;

  @override
  Future<AuthUser> loginWithFacebook() async {
    // TODO: تنفيذ تسجيل الدخول عبر فيسبوك
    // تم تأجيل تطبيق Facebook OAuth حسب طلب المستخدم
    throw UnimplementedError('تسجيل الدخول عبر فيسبوك مؤجل حالياً');
  }

  @override
  Future<AuthUser> loginWithGoogle() async {
    try {
      // تسجيل الدخول بـ Google
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('تم إلغاء تسجيل الدخول');
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        throw Exception('فشل في الحصول على tokens من Google');
      }

      // تسجيل الدخول في Supabase بـ Google
      final response = await _supabaseClient.auth.signInWithIdToken(
        provider: supabase.OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final supabaseUser = response.user;
      if (supabaseUser == null) {
        throw Exception('فشل في تسجيل الدخول بـ Supabase');
      }

      // تحويل بيانات المستخدم إلى AuthUser
      final user = AuthUser(
        id: supabaseUser.id,
        name: supabaseUser.userMetadata?['full_name'] ??
            supabaseUser.email ??
            'مستخدم',
        email: supabaseUser.email ?? '',
        phone: supabaseUser.phone ?? '',
        type: 'pending_selection', // يحتاج اختيار نوع الحساب
        token: response.session?.accessToken ?? '',
        profileImage: supabaseUser.userMetadata?['avatar_url'],
      );

      // حفظ بيانات المستخدم في التخزين المحلي
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', user.token);
      await prefs.setString('user', jsonEncode(user.toJson()));

      return user;
    } catch (e) {
      throw Exception('فشل تسجيل الدخول بـ Google: ${e.toString()}');
    }
  }

  @override
  Future<AuthUser> login(
      {String? phone, String? email, required String password}) async {
    try {
      // هنا سنقوم بإجراء طلب للـ API
      final Map<String, dynamic> body = {
        'password': password,
      };

      if (phone != null) {
        body['phone'] = phone;
      } else if (email != null) {
        body['email'] = email;
      } else {
        throw Exception('يجب توفير رقم الهاتف أو البريد الإلكتروني');
      }

      final response = await client.post(
        '/auth/login',
        body: body,
      );

      // استخراج بيانات المستخدم من الاستجابة
      final userData = response['user'] as Map<String, dynamic>;
      final token = response['token'] as String;

      // إنشاء كائن AuthUser من البيانات المستلمة
      final user = AuthUser(
        id: userData['id'] as String,
        name: userData['name'] as String,
        email: userData['email'] as String? ?? '',
        phone: userData['phone'] as String,
        type: userData['type'] as String,
        token: token,
        profileImage: userData['imageUrl'] as String?,
      );

      // حفظ بيانات المستخدم في التخزين المحلي
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('user', jsonEncode(user.toJson()));

      return user;
    } catch (e) {
      throw Exception('فشل تسجيل الدخول: $e');
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String phone,
    required String password,
    required String email,
    required String type,
  }) async {
    try {
      // هنا سنقوم بإجراء طلب للـ API
      final response = await client.post(
        '/auth/register',
        body: {
          'name': name,
          'phone': phone,
          'password': password,
          'email': email,
          'type': type,
        },
      );

      // استخراج بيانات المستخدم من الاستجابة
      final userData = response['user'] as Map<String, dynamic>;
      final token = response['token'] as String;

      // إنشاء كائن AuthUser من البيانات المستلمة
      final user = AuthUser(
        id: userData['id'] as String,
        name: userData['name'] as String,
        email: userData['email'] as String? ?? email,
        phone: userData['phone'] as String,
        type: userData['type'] as String,
        token: token,
        profileImage: userData['imageUrl'] as String?,
      );

      // حفظ بيانات المستخدم في التخزين المحلي
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('user', jsonEncode(user.toJson()));

      return user;
    } catch (e) {
      throw Exception('فشل إنشاء الحساب: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // تسجيل الخروج من Supabase
      await _supabaseClient.auth.signOut();

      // تسجيل الخروج من Google
      await _googleSignIn.signOut();

      // حذف التوكن المخزن محليًا
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('user');
    } catch (e) {
      throw Exception('فشل تسجيل الخروج: $e');
    }
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    try {
      // التحقق من المستخدم في Supabase
      final supabaseUser = _supabaseClient.auth.currentUser;
      if (supabaseUser != null) {
        // تحويل Supabase user إلى AuthUser
        final user = AuthUser(
          id: supabaseUser.id,
          name: supabaseUser.userMetadata?['full_name'] ??
              supabaseUser.email ??
              'مستخدم',
          email: supabaseUser.email ?? '',
          phone: supabaseUser.phone ?? '',
          type: 'pending_selection', // يحتاج اختيار نوع الحساب
          token: _supabaseClient.auth.currentSession?.accessToken ?? '',
          profileImage: supabaseUser.userMetadata?['avatar_url'],
        );

        // تحديث البيانات في التخزين المحلي
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', user.token);
        await prefs.setString('user', jsonEncode(user.toJson()));

        return user;
      }

      // التحقق من التخزين المحلي كـ fallback
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final userData = prefs.getString('user');

      if (token == null || userData == null) {
        return null;
      }

      // إذا كان المستخدم مسجلاً، استرجاع بياناته من التخزين المحلي
      final userMap = jsonDecode(userData) as Map<String, dynamic>;
      return AuthUser.fromJson(userMap);
    } catch (e) {
      // في حالة حدوث خطأ، قم بإعادة null (غير مسجل)
      return null;
    }
  }

  @override
  Future<void> updateUserType(String userId, String userType) async {
    try {
      // محاكاة تحديث نوع المستخدم
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('user');

      if (userData != null) {
        final userMap = jsonDecode(userData) as Map<String, dynamic>;
        userMap['type'] = userType;
        await prefs.setString('user', jsonEncode(userMap));
      }
    } catch (e) {
      throw Exception('فشل في تحديث نوع المستخدم: $e');
    }
  }
}
