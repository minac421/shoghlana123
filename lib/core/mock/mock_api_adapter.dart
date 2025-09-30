import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../errors/exceptions.dart';
import '../constants/api_paths.dart';
import '../api/api_client.dart';
import 'mock_api_client.dart';

/// هذا الكلاس يتيح استخدام MockApiClient مع واجهة مشابهة لـ ApiClient
class MockApiAdapter extends ApiClient {
  final MockApiClient _mockApiClient = MockApiClient();
  
  MockApiAdapter({
    required SharedPreferences sharedPreferences,
  }) : super(
          client: http.Client(),
          sharedPreferences: sharedPreferences,
        );
  
  @override
  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool requireAuth = true,
  }) async {
    try {
      if (endpoint == ApiPaths.userProfile) {
        return await _mockApiClient.getUserProfile();
      } else if (endpoint == ApiPaths.services) {
        return {'services': await _mockApiClient.getServices()};
      } else if (endpoint == ApiPaths.userOrders) {
        return {'orders': await _mockApiClient.getUserOrders()};
      } else if (endpoint == ApiPaths.workerOrders) {
        return {'orders': await _mockApiClient.getWorkerOrders()};
      } else if (endpoint.startsWith(ApiPaths.orders)) {
        // مثال: /orders/123 للحصول على تفاصيل طلب
        final orderId = endpoint.split('/').last;
        return {'order': await _mockApiClient.getOrderDetails(orderId)};
      }
      
      throw ServerException(
        code: 404,
        message: 'المسار غير متوفر: $endpoint',
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<dynamic> post(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    bool requireAuth = true,
  }) async {
    try {
      if (endpoint == ApiPaths.login) {
        return await _mockApiClient.login(body);
      } else if (endpoint == ApiPaths.register) {
        return await _mockApiClient.register(body);
      } else if (endpoint == ApiPaths.logout) {
        await _mockApiClient.logout();
        return {'success': true};
      } else if (endpoint == ApiPaths.orders) {
        return {'order': await _mockApiClient.createOrder(body)};
      }
      
      throw ServerException(
        code: 404,
        message: 'المسار غير متوفر: $endpoint',
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<dynamic> put(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    bool requireAuth = true,
  }) async {
    try {
      if (endpoint == ApiPaths.userProfile) {
        await _mockApiClient.updateUserProfile(body);
        return {'success': true};
      }
      
      throw ServerException(
        code: 404,
        message: 'المسار غير متوفر: $endpoint',
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<dynamic> delete(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    bool requireAuth = true,
  }) async {
    try {
      throw ServerException(
        code: 404,
        message: 'المسار غير متوفر: $endpoint',
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<dynamic> patch(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    bool requireAuth = true,
  }) async {
    try {
      throw ServerException(
        code: 404,
        message: 'المسار غير متوفر: $endpoint',
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<List<dynamic>> getPaginated(
    String endpoint, {
    int page = 1,
    int limit = 20,
    Map<String, String>? filters,
    bool requireAuth = true,
  }) async {
    try {
      if (endpoint == ApiPaths.services) {
        return await _mockApiClient.getServices();
      } else if (endpoint == ApiPaths.userOrders || endpoint == ApiPaths.orders) {
        final orders = await _mockApiClient.getUserOrders();
        return orders;
      } else if (endpoint == ApiPaths.workerOrders) {
        final orders = await _mockApiClient.getWorkerOrders();
        return orders;
      }
      
      return [];
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<Map<String, dynamic>> getById(
    String resourcePath,
    String id, {
    bool requireAuth = true,
  }) async {
    try {
      if (resourcePath == ApiPaths.orders) {
        final order = await _mockApiClient.getOrderDetails(id);
        return order;
      }
      
      throw NotFoundException('لم يتم العثور على المورد');
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<Map<String, dynamic>> create(
    String resourcePath,
    Map<String, dynamic> data, {
    bool requireAuth = true,
  }) async {
    try {
      if (resourcePath == ApiPaths.orders) {
        final order = await _mockApiClient.createOrder(data);
        return order;
      }
      
      throw ServerException(
        code: 404,
        message: 'المسار غير متوفر: $resourcePath',
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
  
  @override
  Future<Map<String, dynamic>> update(
    String resourcePath,
    String id,
    Map<String, dynamic> data, {
    bool requireAuth = true,
    bool usePatch = false,
  }) async {
    try {
      if (resourcePath == ApiPaths.userProfile) {
        await _mockApiClient.updateUserProfile(data);
        return {'success': true, ...data};
      }
      
      throw ServerException(
        code: 404,
        message: 'المسار غير متوفر: $resourcePath/$id',
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      }
      throw ServerException(message: e.toString());
    }
  }
} 