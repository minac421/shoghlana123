// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/models/user_model.dart';
import '../../domain/login_request.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/auth_local_datasource.dart';

class UserRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  UserRepository({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  // تطبيق مؤقت لمحاكاة المستخدم الحالي
  static UserModel? _currentUser;

  Future<UserModel?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _currentUser;
  }

  // محاولة تسجيل الدخول
  Future<Either<Failure, UserModel>> login(LoginRequest request) async {
    try {
      final response = await remoteDataSource.login(request);
      
      // استخراج البيانات من الاستجابة
      final String token = response['token'];
      final UserModel user = UserModel.fromJson(response['user']);
      
      // حفظ البيانات محليًا
      await localDataSource.saveAuthToken(token);
      await localDataSource.saveUserData(user);
      
      _currentUser = user;
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'فشل في تسجيل الدخول: ${e.toString()}'));
    }
  }

  // تسجيل مستخدم جديد
  Future<Either<Failure, UserModel>> register(Map<String, dynamic> registerData) async {
    try {
      final response = await remoteDataSource.register(registerData);
      
      // استخراج البيانات من الاستجابة
      final String token = response['token'];
      final UserModel user = UserModel.fromJson(response['user']);
      
      // حفظ البيانات محليًا
      await localDataSource.saveAuthToken(token);
      await localDataSource.saveUserData(user);
      
      _currentUser = user;
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'فشل في إنشاء الحساب: ${e.toString()}'));
    }
  }

  // تسجيل الخروج
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      
      // حذف البيانات المحلية
      await localDataSource.clearAuthToken();
      await localDataSource.clearUserData();
      
      _currentUser = null;
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'فشل في تسجيل الخروج: ${e.toString()}'));
    }
  }

  // جلب بيانات المستخدم الحالي
  Future<Either<Failure, UserModel>> getUserProfile() async {
    try {
      // محاولة الحصول على البيانات المحلية أولاً
      final localUser = await localDataSource.getUserData();
      
      if (localUser != null) {
        return Right(localUser);
      }
      
      // إذا كانت البيانات المحلية غير متوفرة، جلب البيانات من السيرفر
      final remoteUser = await remoteDataSource.getUserProfile();
      await localDataSource.saveUserData(remoteUser);
      
      return Right(remoteUser);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'فشل في جلب بيانات المستخدم: ${e.toString()}'));
    }
  }

  // التحقق ما إذا كان المستخدم مسجل دخول
  Future<bool> isAuthenticated() async {
    return await localDataSource.isUserLoggedIn();
  }

  // تحديث بيانات المستخدم
  Future<Either<Failure, void>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      await remoteDataSource.updateUserProfile(profileData);
      
      // تحديث البيانات المحلية
      final updatedUser = await remoteDataSource.getUserProfile();
      await localDataSource.saveUserData(updatedUser);
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'فشل في تحديث البيانات: ${e.toString()}'));
    }
  }

  // تغيير كلمة المرور
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // هنا سيتم إضافة طلب API حقيقي لتغيير كلمة المرور
      // حاليًا فقط نعمل فحص بسيط كمثال
      if (currentPassword != "123456") {
        return Left(AuthFailure(message: 'كلمة المرور الحالية غير صحيحة'));
      }
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'فشل في تغيير كلمة المرور: ${e.toString()}'));
    }
  }
} 