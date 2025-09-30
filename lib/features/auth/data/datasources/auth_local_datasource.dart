import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<bool> saveAuthToken(String token);
  Future<String?> getAuthToken();
  Future<bool> clearAuthToken();
  
  Future<bool> saveUserData(UserModel user);
  Future<UserModel?> getUserData();
  Future<bool> clearUserData();
  
  Future<bool> isUserLoggedIn();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;
  
  AuthLocalDataSourceImpl({required this.sharedPreferences});
  
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  
  @override
  Future<bool> saveAuthToken(String token) async {
    try {
      return await sharedPreferences.setString(authTokenKey, token);
    } catch (e) {
      throw CacheException(message: 'فشل حفظ بيانات تسجيل الدخول');
    }
  }
  
  @override
  Future<String?> getAuthToken() async {
    try {
      return sharedPreferences.getString(authTokenKey);
    } catch (e) {
      throw CacheException(message: 'فشل استرجاع بيانات تسجيل الدخول');
    }
  }
  
  @override
  Future<bool> clearAuthToken() async {
    try {
      return await sharedPreferences.remove(authTokenKey);
    } catch (e) {
      throw CacheException(message: 'فشل حذف بيانات تسجيل الدخول');
    }
  }
  
  @override
  Future<bool> saveUserData(UserModel user) async {
    try {
      return await sharedPreferences.setString(
        userDataKey,
        json.encode(user.toJson()),
      );
    } catch (e) {
      throw CacheException(message: 'فشل حفظ بيانات المستخدم');
    }
  }
  
  @override
  Future<UserModel?> getUserData() async {
    try {
      final jsonString = sharedPreferences.getString(userDataKey);
      if (jsonString != null) {
        return UserModel.fromJson(json.decode(jsonString));
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'فشل استرجاع بيانات المستخدم');
    }
  }
  
  @override
  Future<bool> clearUserData() async {
    try {
      return await sharedPreferences.remove(userDataKey);
    } catch (e) {
      throw CacheException(message: 'فشل حذف بيانات المستخدم');
    }
  }
  
  @override
  Future<bool> isUserLoggedIn() async {
    try {
      final token = await getAuthToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
} 