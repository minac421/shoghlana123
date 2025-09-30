import '../entities/auth_user.dart';

abstract class AuthRepository {
  Future<AuthUser> login({String? phone, String? email, required String password});

  Future<AuthUser> register({
    required String name,
    required String phone,
    required String password,
    required String email,
    required String type,
  });

  // Social Login methods
  Future<AuthUser> loginWithGoogle();
  Future<AuthUser> loginWithFacebook();

  Future<void> logout();

  Future<AuthUser?> getCurrentUser();

  Future<void> updateUserType(String userId, String userType);
}
