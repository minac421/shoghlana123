import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import '../../domain/login_request.dart';
import 'auth_state.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthCubit extends Cubit<AuthState> {
  final UserRepository _userRepository;
  final AuthRepository authRepository;

  AuthCubit({
    required UserRepository userRepository,
    required this.authRepository,
  })  : _userRepository = userRepository,
        super(const AuthState());

  Future<void> checkAuthStatus() async {
    print('🔍 AuthCubit Debug - checkAuthStatus started');
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      // التحقق من وجود المستخدم المسجل
      final user = await authRepository.getCurrentUser();
      print('🔍 AuthCubit Debug - getCurrentUser result:');
      print('  - User found: ${user != null}');

      if (user != null) {
        print('  - ID: ${user.id}');
        print('  - Name: ${user.name}');
        print('  - Email: ${user.email}');
        print('  - Type: ${user.type}');
        print('  - needsUserTypeSelection: ${user.needsUserTypeSelection}');

        // إذا كان المستخدم موجوداً، يتم تحديث الحالة
        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
        ));

        // محاولة جلب بيانات المستخدم المحدثة من السيرفر للتزامن
        try {
          await getUserProfile();
        } catch (_) {
          // استمر باستخدام بيانات المستخدم المخزنة محلياً
        }
      } else {
        print('  - No user found, setting unauthenticated');
        // المستخدم غير مسجل دخول
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل في التحقق من حالة المصادقة: ${e.toString()}',
      ));
    }
  }

  Future<void> login(
      {String? phone, String? email, required String password}) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await authRepository.login(
          phone: phone, email: email, password: password);
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل تسجيل الدخول: ${e.toString()}',
      ));
    }
  }

  Future<void> loginWithGoogle() async {
    print('🔍 AuthCubit Debug - loginWithGoogle started');
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await authRepository.loginWithGoogle();
      print('🔍 AuthCubit Debug - loginWithGoogle result:');
      print('  - ID: ${user.id}');
      print('  - Name: ${user.name}');
      print('  - Email: ${user.email}');
      print('  - Type: ${user.type}');
      print('  - needsUserTypeSelection: ${user.needsUserTypeSelection}');

      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
      ));
    } catch (e) {
      print('🔍 AuthCubit Debug - loginWithGoogle error: $e');
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل تسجيل الدخول بـ Google: ${e.toString()}',
      ));
    }
  }

  Future<void> loginWithFacebook() async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await authRepository.loginWithFacebook();
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل تسجيل الدخول بـ Facebook: ${e.toString()}',
      ));
    }
  }

  Future<void> register(AuthUser user, String password) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final registeredUser = await authRepository.register(
        name: user.name,
        phone: user.phone,
        password: password,
        email: user.email,
        type: user.type,
      );
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: registeredUser,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل إنشاء الحساب: ${e.toString()}',
      ));
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      await authRepository.logout();
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل تسجيل الخروج: ${e.toString()}',
      ));
    }
  }

  Future<void> signOut() async {
    await logout();
  }

  Future<void> updateUserType(String userType) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      if (state.user == null) {
        throw Exception('لا يوجد مستخدم مسجل دخول');
      }

      // تحديث نوع المستخدم في Supabase
      await authRepository.updateUserType(state.user!.id, userType);

      // تحديث المستخدم المحلي
      final updatedUser = AuthUser(
        id: state.user!.id,
        name: state.user!.name,
        email: state.user!.email,
        phone: state.user!.phone,
        type: userType,
        token: state.user!.token,
        profileImage: state.user!.profileImage,
        address: state.user!.address,
        specializations: state.user!.specializations,
        additionalInfo: state.user!.additionalInfo,
      );

      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: updatedUser,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل في تحديث نوع الحساب: ${e.toString()}',
      ));
    }
  }

  Future<void> getUserProfile() async {
    // لا نغير الحالة إلى loading إذا كان المستخدم مصادق بالفعل
    if (state.status != AuthStatus.authenticated) {
      emit(state.copyWith(status: AuthStatus.loading));
    }

    final result = await _userRepository.getUserProfile();

    result.fold(
      (failure) {
        // إذا كان المستخدم مصادق بالفعل، لا نغير الحالة إلى error
        if (state.status == AuthStatus.authenticated && state.user != null) {
          // فقط نحديث رسالة الخطأ دون تغيير الحالة
          emit(state.copyWith(
            errorMessage: failure.message,
          ));
        } else {
          emit(state.copyWith(
            status: AuthStatus.error,
            errorMessage: failure.message,
          ));
        }
      },
      (user) {
        // تحويل UserModel إلى AuthUser مع البيانات الإضافية
        final authUser = AuthUser(
          id: user.id,
          name: user.name,
          email: user.email ?? '',
          phone: user.phone,
          type: user.type.toString().split('.').last.toLowerCase(),
          token: state.user?.token ?? '',
          profileImage: user.imageUrl,
          // إضافة البيانات الإضافية إذا كانت موجودة
          additionalInfo: {
            'workType': 'كهرباء',
            'rating': 4.8,
            'jobsCompleted': 127,
            'reviews': 32,
          },
        );

        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: authUser,
          errorMessage: null, // مسح رسالة الخطأ عند النجاح
        ));
      },
    );
  }

  Future<void> updateProfile({
    required Map<String, dynamic> profileData,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));

    final result = await _userRepository.updateProfile(profileData);

    result.fold(
      (failure) => emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: failure.message,
      )),
      (_) async {
        // بعد التحديث بنجاح، نجلب بيانات المستخدم المحدثة
        final userResult = await _userRepository.getUserProfile();

        userResult.fold(
          (failure) => emit(state.copyWith(
            status: AuthStatus.error,
            errorMessage: failure.message,
          )),
          (user) {
            // تحويل UserModel إلى AuthUser
            final authUser = AuthUser(
              id: user.id,
              name: user.name,
              email: user.email ?? '',
              phone: user.phone,
              type: user.type.toString().split('.').last.toLowerCase(),
              token: '',
            );

            emit(state.copyWith(
              status: AuthStatus.authenticated,
              user: authUser,
            ));
          },
        );
      },
    );
  }

  Future<void> checkAuth() async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await authRepository.getCurrentUser();
      if (user != null) {
        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
        ));
      } else {
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    } catch (e) {
      emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: 'فشل التحقق من المصادقة: ${e.toString()}'));
    }
  }

  Future<void> loginAsAdmin({
    required String username,
    required String password,
    bool rememberMe = false,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      // هنا ستحتاج إلى تنفيذ منطق تسجيل دخول المشرف الرئيسي، للتبسيط نستخدم بيانات وهمية
      if (username == 'admin' && password == 'admin123') {
        final adminUser = AuthUser(
          id: 'admin-1',
          name: 'المشرف الرئيسي',
          email: 'admin@example.com',
          phone: '00000000000',
          type: 'admin',
          token: 'admin-token-${DateTime.now().millisecondsSinceEpoch}',
        );

        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: adminUser,
        ));
      } else {
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: 'اسم المستخدم أو كلمة المرور غير صحيحة',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'فشل تسجيل دخول المشرف: ${e.toString()}',
      ));
    }
  }
}
