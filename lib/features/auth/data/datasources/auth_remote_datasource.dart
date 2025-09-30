import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/login_request.dart';
import '../../domain/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(LoginRequest loginRequest);
  Future<Map<String, dynamic>> register(Map<String, dynamic> registerData);
  Future<void> logout();
  Future<UserModel> getUserProfile();
  Future<void> updateUserProfile(Map<String, dynamic> profileData);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;
  
  AuthRemoteDataSourceImpl({required this.apiClient});
  
  @override
  Future<Map<String, dynamic>> login(LoginRequest loginRequest) async {
    try {
      final body = {
        'phone': loginRequest.phone,
        'password': loginRequest.password,
      };
      
      final response = await apiClient.post(
        ApiPaths.login,
        body: body,
        requireAuth: false,
      );
      
      return response;
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: 'فشل تسجيل الدخول: ${e.toString()}');
    }
  }
  
  @override
  Future<Map<String, dynamic>> register(Map<String, dynamic> registerData) async {
    try {
      final response = await apiClient.post(
        ApiPaths.register,
        body: registerData,
        requireAuth: false,
      );
      
      return response;
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: 'فشل إنشاء الحساب: ${e.toString()}');
    }
  }
  
  @override
  Future<void> logout() async {
    try {
      await apiClient.post(ApiPaths.logout);
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: 'فشل تسجيل الخروج: ${e.toString()}');
    }
  }
  
  @override
  Future<UserModel> getUserProfile() async {
    try {
      final response = await apiClient.get(ApiPaths.userProfile);
      
      return UserModel.fromJson(response['user']);
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: 'فشل الحصول على بيانات المستخدم: ${e.toString()}');
    }
  }
  
  @override
  Future<void> updateUserProfile(Map<String, dynamic> profileData) async {
    try {
      await apiClient.put(
        ApiPaths.userProfile,
        body: profileData,
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: 'فشل تحديث بيانات المستخدم: ${e.toString()}');
    }
  }
} 