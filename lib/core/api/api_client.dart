import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../errors/exceptions.dart';
import '../constants/api_paths.dart';

class ApiClient {
  final http.Client client;
  final SharedPreferences sharedPreferences;
  
  ApiClient({
    required this.client,
    required this.sharedPreferences,
  });
  
  // الحصول على التوكن من الـ SharedPreferences
  String? getAuthToken() {
    return sharedPreferences.getString('auth_token');
  }
  
  // إضافة الهيدرز للريكويست
  Map<String, String> _getHeaders({bool requireAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (requireAuth) {
      final token = getAuthToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    
    return headers;
  }
  
  // GET Request
  Future<dynamic> get(String endpoint, {
    bool requireAuth = true,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse(ApiPaths.baseUrl + endpoint);
      
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }
      
      final response = await client.get(
        uri,
        headers: _getHeaders(requireAuth: requireAuth),
      ).timeout(const Duration(seconds: 30));
      
      return _handleResponse(response);
    } on SocketException {
      throw ConnectivityException(message: 'لا يوجد اتصال بالإنترنت');
    } on http.ClientException {
      throw ServerException(message: 'خطأ في الاتصال بالخادم');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  // GET بيانات من صفحة واحدة
  Future<List<dynamic>> getPaginated(String endpoint, {
    int page = 1,
    int limit = 20,
    Map<String, String>? filters,
    bool requireAuth = true,
  }) async {
    try {
      // تحضير معلمات الاستعلام
      Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      // إضافة الفلاتر إذا وجدت
      if (filters != null) {
        queryParams.addAll(filters);
      }
      
      final response = await get(
        endpoint,
        requireAuth: requireAuth,
        queryParams: queryParams,
      );
      
      if (response is Map && response.containsKey('data') && response['data'] is List) {
        return response['data'] as List<dynamic>;
      } else if (response is List) {
        return response;
      }
      
      return [];
    } catch (e) {
      rethrow;
    }
  }
  
  // POST Request
  Future<dynamic> post(String endpoint, {
    dynamic body,
    bool requireAuth = true,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse(ApiPaths.baseUrl + endpoint);
      
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }
      
      final response = await client.post(
        uri,
        body: body != null ? json.encode(body) : null,
        headers: _getHeaders(requireAuth: requireAuth),
      ).timeout(const Duration(seconds: 30));
      
      return _handleResponse(response);
    } on SocketException {
      throw ConnectivityException(message: 'لا يوجد اتصال بالإنترنت');
    } on http.ClientException {
      throw ServerException(message: 'خطأ في الاتصال بالخادم');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  // PUT Request
  Future<dynamic> put(String endpoint, {
    dynamic body,
    bool requireAuth = true,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse(ApiPaths.baseUrl + endpoint);
      
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }
      
      final response = await client.put(
        uri,
        body: body != null ? json.encode(body) : null,
        headers: _getHeaders(requireAuth: requireAuth),
      ).timeout(const Duration(seconds: 30));
      
      return _handleResponse(response);
    } on SocketException {
      throw ConnectivityException(message: 'لا يوجد اتصال بالإنترنت');
    } on http.ClientException {
      throw ServerException(message: 'خطأ في الاتصال بالخادم');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  // PATCH Request
  Future<dynamic> patch(String endpoint, {
    dynamic body,
    bool requireAuth = true,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse(ApiPaths.baseUrl + endpoint);
      
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }
      
      final response = await client.patch(
        uri,
        body: body != null ? json.encode(body) : null,
        headers: _getHeaders(requireAuth: requireAuth),
      ).timeout(const Duration(seconds: 30));
      
      return _handleResponse(response);
    } on SocketException {
      throw ConnectivityException(message: 'لا يوجد اتصال بالإنترنت');
    } on http.ClientException {
      throw ServerException(message: 'خطأ في الاتصال بالخادم');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  // DELETE Request
  Future<dynamic> delete(String endpoint, {
    dynamic body,
    bool requireAuth = true,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse(ApiPaths.baseUrl + endpoint);
      
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }
      
      final request = http.Request('DELETE', uri);
      
      request.headers.addAll(_getHeaders(requireAuth: requireAuth));
      
      if (body != null) {
        request.body = json.encode(body);
      }
      
      final streamedResponse = await client.send(request).timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);
      
      return _handleResponse(response);
    } on SocketException {
      throw ConnectivityException(message: 'لا يوجد اتصال بالإنترنت');
    } on http.ClientException {
      throw ServerException(message: 'خطأ في الاتصال بالخادم');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  // تحميل الملفات
  Future<dynamic> uploadFile(String endpoint, {
    required File file,
    String fieldName = 'file',
    Map<String, String>? fields,
    bool requireAuth = true,
  }) async {
    try {
      final uri = Uri.parse(ApiPaths.baseUrl + endpoint);
      
      var request = http.MultipartRequest('POST', uri);
      
      // إضافة الرؤوس
      final headers = _getHeaders(requireAuth: requireAuth);
      headers.remove('Content-Type'); // السماح لحقل multipart بتعيين نوع المحتوى
      request.headers.addAll(headers);
      
      // إضافة الملف
      request.files.add(await http.MultipartFile.fromPath(
        fieldName,
        file.path,
      ));
      
      // إضافة الحقول الأخرى
      if (fields != null) {
        request.fields.addAll(fields);
      }
      
      final streamedResponse = await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);
      
      return _handleResponse(response);
    } on SocketException {
      throw ConnectivityException(message: 'لا يوجد اتصال بالإنترنت');
    } on http.ClientException {
      throw ServerException(message: 'خطأ في الاتصال بالخادم');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  // تحميل عدة ملفات
  Future<dynamic> uploadFiles(String endpoint, {
    required List<File> files,
    String fieldName = 'files',
    Map<String, String>? fields,
    bool requireAuth = true,
  }) async {
    try {
      final uri = Uri.parse(ApiPaths.baseUrl + endpoint);
      
      var request = http.MultipartRequest('POST', uri);
      
      // إضافة الرؤوس
      final headers = _getHeaders(requireAuth: requireAuth);
      headers.remove('Content-Type'); // السماح لحقل multipart بتعيين نوع المحتوى
      request.headers.addAll(headers);
      
      // إضافة الملفات
      for (var i = 0; i < files.length; i++) {
        request.files.add(await http.MultipartFile.fromPath(
          '$fieldName[$i]',
          files[i].path,
        ));
      }
      
      // إضافة الحقول الأخرى
      if (fields != null) {
        request.fields.addAll(fields);
      }
      
      final streamedResponse = await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);
      
      return _handleResponse(response);
    } on SocketException {
      throw ConnectivityException(message: 'لا يوجد اتصال بالإنترنت');
    } on http.ClientException {
      throw ServerException(message: 'خطأ في الاتصال بالخادم');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
  
  // طرق مساعدة لتسهيل التعامل مع موارد API
  
  // جلب عنصر واحد بواسطة المعرف
  Future<Map<String, dynamic>> getById(String resourcePath, String id, {
    bool requireAuth = true,
  }) async {
    final response = await get('$resourcePath/$id', requireAuth: requireAuth);
    
    if (response is Map) {
      if (response.containsKey('data')) {
        return Map<String, dynamic>.from(response['data']);
      }
      return Map<String, dynamic>.from(response);
    }
    
    throw ServerException(message: 'استجابة غير صالحة من الخادم');
  }
  
  // إنشاء عنصر جديد
  Future<Map<String, dynamic>> create(String resourcePath, Map<String, dynamic> data, {
    bool requireAuth = true,
  }) async {
    final response = await post(resourcePath, body: data, requireAuth: requireAuth);
    
    if (response is Map) {
      if (response.containsKey('data')) {
        return Map<String, dynamic>.from(response['data']);
      }
      return Map<String, dynamic>.from(response);
    }
    
    throw ServerException(message: 'استجابة غير صالحة من الخادم');
  }
  
  // تحديث عنصر
  Future<Map<String, dynamic>> update(String resourcePath, String id, Map<String, dynamic> data, {
    bool requireAuth = true,
    bool usePatch = false,
  }) async {
    final response = usePatch
        ? await patch('$resourcePath/$id', body: data, requireAuth: requireAuth)
        : await put('$resourcePath/$id', body: data, requireAuth: requireAuth);
    
    if (response is Map) {
      if (response.containsKey('data')) {
        return Map<String, dynamic>.from(response['data']);
      }
      return Map<String, dynamic>.from(response);
    }
    
    throw ServerException(message: 'استجابة غير صالحة من الخادم');
  }
  
  // حذف عنصر
  Future<bool> deleteResource(String resourcePath, String id, {
    bool requireAuth = true,
  }) async {
    final response = await delete('$resourcePath/$id', requireAuth: requireAuth);
    
    return response is Map && (response['success'] == true || response.containsKey('success'));
  }
  
  // التعامل مع الرد
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      // التحقق من أن المحتوى صالح JSON
      if (response.body.isEmpty) {
        return {'success': true};
      }
      
      try {
        return json.decode(response.body);
      } catch (e) {
        throw ServerException(
          code: response.statusCode,
          message: 'استجابة غير صالحة من الخادم',
        );
      }
    } else if (response.statusCode == 400) {
      try {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['message'] ?? 'طلب غير صالح';
        final errors = errorBody['errors'];
        
        throw BadRequestException(
          message: errorMessage,
          errors: errors is Map ? Map<String, dynamic>.from(errors) : null,
        );
      } catch (e) {
        if (e is BadRequestException) rethrow;
        throw BadRequestException(message: 'طلب غير صالح');
      }
    } else if (response.statusCode == 401) {
      throw UnauthorizedException(
        message: 'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى.',
      );
    } else if (response.statusCode == 403) {
      throw ForbiddenException(
        message: 'غير مصرح بالوصول إلى هذا المورد.',
      );
    } else if (response.statusCode == 404) {
      try {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['message'] ?? 'لم يتم العثور على المورد المطلوب';
        throw NotFoundException(errorMessage);
      } catch (e) {
        if (e is NotFoundException) rethrow;
        throw NotFoundException('لم يتم العثور على المورد المطلوب.');
      }
    } else if (response.statusCode >= 400 && response.statusCode < 500) {
      try {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['message'] ?? 'حدث خطأ في الطلب';
        throw ClientException(
          code: response.statusCode,
          message: errorMessage,
        );
      } catch (e) {
        if (e is ClientException) rethrow;
        throw ClientException(
          code: response.statusCode,
          message: 'حدث خطأ في الطلب',
        );
      }
    } else {
      try {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['message'] ?? 'حدث خطأ في الخادم';
        throw ServerException(
          code: response.statusCode,
          message: errorMessage,
        );
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException(
          code: response.statusCode,
          message: 'حدث خطأ في الخادم',
        );
      }
    }
  }
} 