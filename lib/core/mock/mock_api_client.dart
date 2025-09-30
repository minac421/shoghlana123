import 'dart:convert';
import 'dart:async';
import '../../features/auth/domain/models/user_model.dart';
import '../errors/exceptions.dart';

class MockApiClient {
  // محاكاة تأخير الشبكة
  final Duration _delay = const Duration(milliseconds: 500);
  
  // مستخدم مسجل حاليًا - نجعله static ليبقى محفوظ
  static String? _currentUserPhone;
  
  // للمحاكاة: نضع مستخدم افتراضي مسجل دخول
  MockApiClient() {
    // إذا لم يكن هناك مستخدم مسجل، نسجل دخول المستخدم الافتراضي
    if (_currentUserPhone == null) {
      _currentUserPhone = '01123456789'; // الصنايعي علي محمود
    }
  }
  
  // قاعدة بيانات وهمية للمستخدمين
  final Map<String, dynamic> _mockUsers = {
    '01012345678': {
      'id': 'user-001',
      'name': 'محمد أحمد',
      'phone': '01012345678',
      'email': 'mohamed@example.com',
      'type': 'client',
      'imageUrl': null,
      'createdAt': '2023-05-15T10:30:00.000Z',
      'updatedAt': '2023-05-15T10:30:00.000Z',
      'password': '123456',
    },
    '01123456789': {
      'id': 'worker-001',
      'name': 'علي محمود',
      'phone': '01123456789',
      'email': 'ali@example.com',
      'type': 'worker',
      'imageUrl': null,
      'workType': 'كهرباء',
      'rating': 4.8,
      'jobsCompleted': 127,
      'reviews': 32,
      'bio': 'كهربائي محترف مع خبرة أكثر من 10 سنوات في مجال الكهرباء المنزلية والصناعية',
      'address': 'القاهرة - مصر',
      'specializations': ['كهرباء منزلية', 'صيانة أجهزة', 'تركيبات كهربائية'],
      'createdAt': '2023-04-10T11:20:00.000Z',
      'updatedAt': '2023-04-10T11:20:00.000Z',
      'password': '123456',
    },
  };
  
  // قاعدة بيانات وهمية للطلبات
  final List<Map<String, dynamic>> _mockOrders = [
    {
      'id': 'order-001',
      'title': 'إصلاح تسريب مياه',
      'description': 'يوجد تسريب مياه في حمام الضيوف، والأمر عاجل',
      'status': 'pending',
      'serviceType': 'سباكة',
      'price': 150.0,
      'clientId': 'user-001',
      'workerId': null,
      'location': {
        'address': 'شارع الهرم - الجيزة - مصر',
        'lat': 29.9773,
        'lng': 31.1325
      },
      'createdAt': '2023-05-20T14:30:00.000Z',
      'updatedAt': '2023-05-20T14:30:00.000Z',
    },
    {
      'id': 'order-002',
      'title': 'تغيير لمبات الصالة',
      'description': 'تغيير 4 لمبات سبوت في سقف الصالة',
      'status': 'in_progress',
      'serviceType': 'كهرباء',
      'price': 80.0,
      'clientId': 'user-001',
      'workerId': 'worker-002',
      'location': {
        'address': 'شارع الهرم - الجيزة - مصر',
        'lat': 29.9773,
        'lng': 31.1325
      },
      'createdAt': '2023-05-18T10:15:00.000Z',
      'updatedAt': '2023-05-18T11:20:00.000Z',
    },
  ];
  
  // قاعدة بيانات وهمية للخدمات
  final List<Map<String, dynamic>> _mockServices = [
    {
      'id': 'service-001',
      'name': 'سباكة',
      'icon': 'plumbing',
      'description': 'خدمات السباكة وإصلاح تسريبات المياه وتركيب الأدوات الصحية',
      'priceRange': '100-500',
    },
    {
      'id': 'service-002',
      'name': 'كهرباء',
      'icon': 'electrical_services',
      'description': 'تركيب وإصلاح الدوائر الكهربائية والأجهزة المنزلية',
      'priceRange': '150-700',
    },
    {
      'id': 'service-003',
      'name': 'نجارة',
      'icon': 'carpenter',
      'description': 'تصنيع وإصلاح الأثاث الخشبي والأبواب والشبابيك',
      'priceRange': '200-1500',
    }
  ];
  
  // تسجيل الدخول
  Future<Map<String, dynamic>> login(Map<String, dynamic> body) async {
    await Future.delayed(_delay);
    
    final phone = body['phone'];
    final password = body['password'];
    
    if (!_mockUsers.containsKey(phone)) {
      throw ServerException(
        code: 401,
        message: 'رقم الهاتف غير مسجل',
      );
    }
    
    if (_mockUsers[phone]!['password'] != password) {
      throw ServerException(
        code: 401,
        message: 'كلمة المرور غير صحيحة',
      );
    }
    
    _currentUserPhone = phone;
    
    return {
      'token': 'mock-jwt-token-${DateTime.now().millisecondsSinceEpoch}',
      'user': _mockUsers[phone],
    };
  }
  
  // تسجيل حساب جديد
  Future<Map<String, dynamic>> register(Map<String, dynamic> body) async {
    await Future.delayed(_delay);
    
    final phone = body['phone'];
    
    if (_mockUsers.containsKey(phone)) {
      throw ServerException(
        code: 400,
        message: 'رقم الهاتف مستخدم بالفعل',
      );
    }
    
    final userId = 'user-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().toIso8601String();
    
    final newUser = {
      'id': userId,
      'name': body['name'],
      'phone': phone,
      'email': body['email'] ?? '',
      'type': body['type'] ?? 'client',
      'imageUrl': null,
      'createdAt': now,
      'updatedAt': now,
      'password': body['password'],
    };
    
    _mockUsers[phone] = newUser;
    _currentUserPhone = phone;
    
    final userWithoutPassword = Map<String, dynamic>.from(newUser);
    userWithoutPassword.remove('password');
    
    return {
      'token': 'mock-jwt-token-${DateTime.now().millisecondsSinceEpoch}',
      'user': userWithoutPassword,
    };
  }
  
  // تسجيل الخروج
  Future<void> logout() async {
    await Future.delayed(_delay);
    _currentUserPhone = null;
    return;
  }
  
  // الحصول على بيانات المستخدم الحالي
  Future<Map<String, dynamic>> getUserProfile() async {
    await Future.delayed(_delay);
    
    print('MockApiClient: Getting user profile...');
    print('Current user phone: $_currentUserPhone');
    
    if (_currentUserPhone == null) {
      print('MockApiClient: No current user phone - throwing unauthorized');
      throw ServerException(
        code: 401,
        message: 'غير مصرح، يرجى تسجيل الدخول',
      );
    }
    
    if (!_mockUsers.containsKey(_currentUserPhone)) {
      print('MockApiClient: User not found in mock database');
      throw ServerException(
        code: 404,
        message: 'المستخدم غير موجود',
      );
    }
    
    final userWithoutPassword = Map<String, dynamic>.from(_mockUsers[_currentUserPhone!]!);
    userWithoutPassword.remove('password');
    
    print('MockApiClient: Returning user data: ${userWithoutPassword['name']}');
    
    return {
      'user': userWithoutPassword,
    };
  }
  
  // تحديث بيانات المستخدم
  Future<void> updateUserProfile(Map<String, dynamic> profileData) async {
    await Future.delayed(_delay);
    
    if (_currentUserPhone == null) {
      throw ServerException(
        code: 401,
        message: 'غير مصرح، يرجى تسجيل الدخول',
      );
    }
    
    _mockUsers[_currentUserPhone!]!.addAll({
      ...profileData,
      'updatedAt': DateTime.now().toIso8601String(),
    });
    
    return;
  }
  
  // الحصول على قائمة الخدمات
  Future<List<Map<String, dynamic>>> getServices() async {
    await Future.delayed(_delay);
    return _mockServices;
  }
  
  // الحصول على طلبات المستخدم
  Future<List<Map<String, dynamic>>> getUserOrders() async {
    await Future.delayed(_delay);
    
    if (_currentUserPhone == null) {
      throw ServerException(
        code: 401,
        message: 'غير مصرح، يرجى تسجيل الدخول',
      );
    }
    
    final currentUser = _mockUsers[_currentUserPhone!]!;
    
    return _mockOrders
        .where((order) => order['clientId'] == currentUser['id'])
        .toList();
  }
  
  // الحصول على طلبات العامل
  Future<List<Map<String, dynamic>>> getWorkerOrders() async {
    await Future.delayed(_delay);
    
    if (_currentUserPhone == null) {
      throw ServerException(
        code: 401,
        message: 'غير مصرح، يرجى تسجيل الدخول',
      );
    }
    
    final currentUser = _mockUsers[_currentUserPhone!]!;
    
    if (currentUser['type'] != 'worker') {
      throw ServerException(
        code: 403,
        message: 'غير مصرح، هذه الخدمة متاحة للعمال فقط',
      );
    }
    
    return _mockOrders
        .where((order) => order['workerId'] == currentUser['id'])
        .toList();
  }
  
  // إنشاء طلب جديد
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    await Future.delayed(_delay);
    
    if (_currentUserPhone == null) {
      throw ServerException(
        code: 401,
        message: 'غير مصرح، يرجى تسجيل الدخول',
      );
    }
    
    final currentUser = _mockUsers[_currentUserPhone!]!;
    final orderId = 'order-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().toIso8601String();
    
    final newOrder = {
      'id': orderId,
      'title': orderData['title'],
      'description': orderData['description'],
      'status': 'pending',
      'serviceType': orderData['serviceType'],
      'price': orderData['price'] ?? 0.0,
      'clientId': currentUser['id'],
      'workerId': null,
      'location': orderData['location'] ?? {
        'address': 'عنوان افتراضي',
        'lat': 0.0,
        'lng': 0.0,
      },
      'createdAt': now,
      'updatedAt': now,
    };
    
    _mockOrders.add(newOrder);
    
    return newOrder;
  }
  
  // الحصول على تفاصيل طلب
  Future<Map<String, dynamic>> getOrderDetails(String orderId) async {
    await Future.delayed(_delay);
    
    if (_currentUserPhone == null) {
      throw ServerException(
        code: 401,
        message: 'غير مصرح، يرجى تسجيل الدخول',
      );
    }
    
    final order = _mockOrders.firstWhere(
      (order) => order['id'] == orderId,
      orElse: () => throw ServerException(
        code: 404,
        message: 'الطلب غير موجود',
      ),
    );
    
    return order;
  }
} 