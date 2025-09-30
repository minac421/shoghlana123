import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:convert';

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/config/api_config.dart';

class AuthRepositorySupabase implements AuthRepository {
  final SupabaseClient supabaseClient;
  final SharedPreferences sharedPreferences;
  final GoogleSignIn _googleSignIn;

  AuthRepositorySupabase({
    required this.supabaseClient,
    required this.sharedPreferences,
    GoogleSignIn? googleSignIn,
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Future<AuthUser> login(
      {String? phone, String? email, required String password}) async {
    try {
      if (phone == null && email == null) {
        throw Exception('يجب توفير رقم الهاتف أو البريد الإلكتروني');
      }

      String? loginEmail = email;
      Map<String, dynamic>? userData;

      // إذا تم تقديم رقم هاتف، فابحث عن المستخدم في قاعدة البيانات أولاً
      if (phone != null) {
        final userQuery = await supabaseClient
            .from(SupabaseConfig.usersTable)
            .select()
            .eq('phone', phone)
            .maybeSingle();

        if (userQuery != null) {
          loginEmail = userQuery['email'];
          userData = userQuery;
        } else {
          // إذا لم يتم العثور على المستخدم، فربما يكون قد سجل الدخول باستخدام البريد الإلكتروني
          // لا تفعل شيئًا هنا، دع تسجيل الدخول بالبريد الإلكتروني يفشل بشكل طبيعي
        }
      }

      if (loginEmail == null) {
        throw Exception('بيانات اعتماد غير صالحة');
      }

      final response = await supabaseClient.auth.signInWithPassword(
        email: loginEmail,
        password: password,
      );

      if (response.user == null) {
        throw Exception('فشل تسجيل الدخول');
      }

      // التحقق من تأكيد البريد الإلكتروني
      if (response.user!.emailConfirmedAt == null) {
        throw Exception('يرجى تأكيد البريد الإلكتروني أولاً');
      }

      // إذا لم يتم جلب بيانات المستخدم بالفعل، فقم بجلبها الآن
      if (userData == null) {
        userData = await supabaseClient
            .from(SupabaseConfig.usersTable)
            .select()
            .eq('id', response.user!.id)
            .single();
      }

      return AuthUser(
        id: response.user!.id,
        name: userData['name'] ?? '',
        email: response.user!.email ?? '',
        phone: userData['phone'] ?? phone ?? '',
        type: userData['type'] ?? 'client',
        token: response.session?.accessToken ?? '',
        profileImage: userData['profile_image'],
      );
    } on AuthException catch (e) {
      if (e.message.contains('Invalid login credentials')) {
        throw Exception('رقم الهاتف أو كلمة المرور غير صحيحة');
      } else if (e.message.contains('Email not confirmed')) {
        throw Exception(
            'يرجى تأكيد البريد الإلكتروني أولاً. تحقق من صندوق الوارد أو تطبيق إعدادات Supabase لتعطيل تأكيد البريد الإلكتروني.');
      }
      throw Exception('فشل تسجيل الدخول: ${e.message}');
    } catch (e) {
      if (e.toString().contains('يرجى تأكيد البريد الإلكتروني')) {
        throw Exception(
            'يرجى تأكيد البريد الإلكتروني أولاً. تحقق من صندوق الوارد أو تطبيق إعدادات Supabase لتعطيل تأكيد البريد الإلكتروني.');
      }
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
      // إنشاء حساب جديد
      final response = await supabaseClient.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('فشل إنشاء الحساب');
      }

      // إدخال بيانات المستخدم في جدول users
      final userData = {
        'id': response.user!.id,
        'name': name,
        'phone': phone,
        'email': email,
        'type': type,
        'created_at': DateTime.now().toIso8601String(),
      };

      try {
        await supabaseClient.from(SupabaseConfig.usersTable).insert(userData);
      } catch (e) {
        // إذا فشل الإدراج، حاول بدون تحديد id
        final userDataWithoutId = Map<String, dynamic>.from(userData);
        userDataWithoutId.remove('id');
        await supabaseClient
            .from(SupabaseConfig.usersTable)
            .insert(userDataWithoutId);
      }

      return AuthUser(
        id: response.user!.id,
        name: name,
        email: email,
        phone: phone,
        type: type,
        token: response.session?.accessToken ?? '',
        profileImage: null,
      );
    } on AuthException catch (e) {
      if (e.message.contains('Email not confirmed')) {
        throw Exception(
            'تم إنشاء الحساب بنجاح. يرجى تأكيد البريد الإلكتروني أولاً أو تطبيق إعدادات Supabase لتعطيل تأكيد البريد الإلكتروني.');
      }
      throw Exception('فشل إنشاء الحساب: ${e.message}');
    } catch (e) {
      throw Exception('فشل إنشاء الحساب: $e');
    }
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
      final response = await supabaseClient.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('فشل في تسجيل الدخول بـ Supabase');
      }

      // التحقق من وجود المستخدم في قاعدة البيانات
      final existingUser = await supabaseClient
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (existingUser == null) {
        // إذا لم يكن المستخدم موجود، إنشاء سجل جديد
        final userData = {
          'id': user.id,
          'name': user.userMetadata?['full_name'] ??
              user.email?.split('@')[0] ??
              'مستخدم',
          'email': user.email ?? '',
          'phone': '', // سيحتاج المستخدم لإدخاله لاحقاً
          'type': 'pending_selection', // يحتاج اختيار نوع الحساب
          'profile_image': user.userMetadata?['picture'],
          'created_at': DateTime.now().toIso8601String(),
        };

        try {
          await supabaseClient.from(SupabaseConfig.usersTable).insert(userData);
        } catch (e) {
          // إذا فشل الإدراج، حاول بدون تحديد id
          final userDataWithoutId = Map<String, dynamic>.from(userData);
          userDataWithoutId.remove('id');
          await supabaseClient
              .from(SupabaseConfig.usersTable)
              .insert(userDataWithoutId);
        }

        return AuthUser(
          id: user.id,
          name: userData['name'] as String,
          email: userData['email'] as String,
          phone: userData['phone'] as String,
          type: userData['type'] as String,
          token: response.session?.accessToken ?? '',
          profileImage: userData['profile_image'] as String?,
        );
      } else {
        // المستخدم موجود، استخدام بياناته
        return AuthUser(
          id: user.id,
          name: existingUser['name'] ?? '',
          email: existingUser['email'] ?? '',
          phone: existingUser['phone'] ?? '',
          type: existingUser['type'] ?? 'client',
          token: response.session?.accessToken ?? '',
          profileImage: existingUser['profile_image'],
        );
      }
    } catch (e) {
      throw Exception('فشل تسجيل الدخول بجوجل: $e');
    }
  }

  @override
  Future<AuthUser> loginWithFacebook() async {
    try {
      // تسجيل الدخول بفيسبوك
      await supabaseClient.auth.signInWithOAuth(
        OAuthProvider.facebook,
        redirectTo: 'com.shoglana.app://auth/callback',
      );

      // انتظار انتهاء عملية المصادقة
      await Future.delayed(const Duration(seconds: 3));

      final user = supabaseClient.auth.currentUser;
      if (user == null) {
        throw Exception('فشل تسجيل الدخول بفيسبوك');
      }

      // التحقق من وجود المستخدم في قاعدة البيانات
      final existingUser = await supabaseClient
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (existingUser == null) {
        // إذا لم يكن المستخدم موجود، إنشاء سجل جديد
        final userData = {
          'id': user.id,
          'name': user.userMetadata?['full_name'] ??
              user.email?.split('@')[0] ??
              'مستخدم',
          'email': user.email ?? '',
          'phone': '', // سيحتاج المستخدم لإدخاله لاحقاً
          'type': 'pending_selection', // يحتاج اختيار نوع الحساب
          'profile_image': user.userMetadata?['picture'],
          'created_at': DateTime.now().toIso8601String(),
        };

        try {
          await supabaseClient.from(SupabaseConfig.usersTable).insert(userData);
        } catch (e) {
          // إذا فشل الإدراج، حاول بدون تحديد id
          final userDataWithoutId = Map<String, dynamic>.from(userData);
          userDataWithoutId.remove('id');
          await supabaseClient
              .from(SupabaseConfig.usersTable)
              .insert(userDataWithoutId);
        }

        return AuthUser(
          id: user.id,
          name: userData['name'] as String,
          email: userData['email'] as String,
          phone: userData['phone'] as String,
          type: userData['type'] as String,
          token: supabaseClient.auth.currentSession?.accessToken ?? '',
          profileImage: userData['profile_image'] as String?,
        );
      } else {
        // المستخدم موجود، استخدام بياناته
        return AuthUser(
          id: user.id,
          name: existingUser['name'] ?? '',
          email: existingUser['email'] ?? '',
          phone: existingUser['phone'] ?? '',
          type: existingUser['type'] ?? 'client',
          token: supabaseClient.auth.currentSession?.accessToken ?? '',
          profileImage: existingUser['profile_image'],
        );
      }
    } catch (e) {
      throw Exception('فشل تسجيل الدخول بفيسبوك: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // تسجيل الخروج من Supabase
      await supabaseClient.auth.signOut();

      // تسجيل الخروج من Google
      await _googleSignIn.signOut();

      // حذف البيانات المحفوظة محلياً
      await sharedPreferences.remove('token');
      await sharedPreferences.remove('user');
    } catch (e) {
      throw Exception('فشل تسجيل الخروج: $e');
    }
  }

  @override
  Future<void> updateUserType(String userId, String userType) async {
    try {
      // تحديث نوع المستخدم في جدول users
      await supabaseClient
          .from(SupabaseConfig.usersTable)
          .update({'type': userType}).eq('id', userId);
    } catch (e) {
      throw Exception('فشل في تحديث نوع المستخدم: $e');
    }
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    try {
      // التحقق من وجود جلسة نشطة في Supabase
      final session = supabaseClient.auth.currentSession;
      final supabaseUser = supabaseClient.auth.currentUser;

      if (session == null || supabaseUser == null) {
        // إذا لم يكن هناك جلسة، حاول استرجاع البيانات المحفوظة محلياً كخطة بديلة
        return _getLocalUser();
      }

      // جلب بيانات المستخدم المخصصة من جدول 'users'
      final userData = await supabaseClient
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', supabaseUser.id)
          .maybeSingle();

      if (userData == null) {
        // هذا يعني أن المستخدم موجود في Supabase auth ولكن ليس في جدول users
        // يمكن أن يحدث هذا إذا فشلت عملية الإدخال الأولية.
        // يمكننا محاولة إنشاء سجل له هنا أو تسجيل خروجه.
        // الحل الأبسط الآن هو تسجيل الخروج.
        await logout();
        return null;
      }

      final user = AuthUser(
        id: supabaseUser.id,
        name: userData['name'] ??
            supabaseUser.userMetadata?['full_name'] ??
            'مستخدم جديد',
        email: userData['email'] ?? supabaseUser.email ?? '',
        phone: userData['phone'] ?? '',
        type: userData['type'] ?? 'client', // افتراضي
        token: session.accessToken,
        profileImage:
            userData['profile_image'] ?? supabaseUser.userMetadata?['picture'],
      );

      // تحديث البيانات في التخزين المحلي لضمان التزامن
      await _saveUserLocally(user);
      return user;
    } catch (e) {
      // في حالة حدوث أي خطأ، حاول استرجاع آخر مستخدم معروف من التخزين المحلي
      return _getLocalUser();
    }
  }

  Future<void> _saveUserLocally(AuthUser user) async {
    await sharedPreferences.setString('token', user.token);
    await sharedPreferences.setString('user', jsonEncode(user.toJson()));
  }

  Future<AuthUser?> _getLocalUser() async {
    try {
      final userDataString = sharedPreferences.getString('user');
      if (userDataString != null) {
        final userMap = jsonDecode(userDataString) as Map<String, dynamic>;
        return AuthUser.fromJson(userMap);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
