import 'dart:async';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_paths.dart';
import '../../features/workers/domain/models/worker_location_model.dart';
import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import '../error/failures.dart';
import '../utils/latlng_helper.dart';

/// نموذج بيانات نطاق خدمة الصنايعي
class WorkerServiceArea {
  final double latitude;
  final double longitude;
  final double radius;

  WorkerServiceArea({
    required this.latitude,
    required this.longitude,
    required this.radius,
  });
}

/// خدمة تتبع موقع الصنايعي 
/// يمكن استخدامها للتتبع في الخلفية بشكل مستقل عن واجهة المستخدم
class WorkerLocationService {
  // المتغيرات الستاتيكية تضمن وجود نسخة واحدة فقط من الخدمة
  static WorkerLocationService? _instance;
  static Timer? _backgroundTimer;
  static StreamSubscription<Position>? _positionStream;
  static bool _isTracking = false;
  static String? _currentWorkerId;
  static WorkerServiceArea? _serviceArea;
  
  final http.Client _client = http.Client();
  
  // الحصول على نسخة من الخدمة (Singleton)
  factory WorkerLocationService() {
    return _instance ??= WorkerLocationService._();
  }
  
  // المنشئ الخاص
  WorkerLocationService._();
  
  // تعيين نطاق خدمة الصنايعي
  void setServiceArea(double latitude, double longitude, double radius) {
    _serviceArea = WorkerServiceArea(
      latitude: latitude,
      longitude: longitude,
      radius: radius,
    );
  }
  
  // إعداد الخدمة
  Future<bool> setup({required String workerId}) async {
    _currentWorkerId = workerId;
    
    // التحقق من صلاحيات الموقع
    final permission = await _checkLocationPermission();
    return permission;
  }
  
  // التحقق من صلاحيات الموقع
  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // التحقق مما إذا كانت خدمات الموقع ممكنة
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    // التحقق من صلاحيات الوصول إلى الموقع
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }
  
  // بدء تتبع الموقع
  Future<bool> startTracking({required String workerId}) async {
    // التأكد من إيقاف أي تتبع سابق
    await stopTracking();
    
    _currentWorkerId = workerId;
    
    // التحقق من صلاحيات الموقع
    final permissionGranted = await _checkLocationPermission();
    if (!permissionGranted) {
      return false;
    }
    
    try {
      // إخبار الخادم ببدء التتبع
      final success = await _notifyServerStartTracking(workerId);
      
      if (!success) {
        return false;
      }
      
      // حفظ حالة التتبع
      _saveTrackingState(true, workerId);
      
      // تحديث الموقع الأولي
      await _updateLocation(workerId);
      
      // إعداد التحديث الدوري للموقع
      _backgroundTimer = Timer.periodic(
        const Duration(minutes: 2), // كل دقيقتين
        (_) => _updateLocation(workerId),
      );
      
      // إعداد تدفق تغييرات الموقع
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 50, // 50 متر
        ),
      ).listen((position) {
        _sendLocationToServer(workerId, position);
      });
      
      _isTracking = true;
      return true;
    } catch (e) {
      await stopTracking();
      return false;
    }
  }
  
  // إيقاف تتبع الموقع
  Future<bool> stopTracking() async {
    _backgroundTimer?.cancel();
    _backgroundTimer = null;
    
    await _positionStream?.cancel();
    _positionStream = null;
    
    if (_isTracking && _currentWorkerId != null) {
      await _notifyServerStopTracking(_currentWorkerId!);
      _saveTrackingState(false, null);
    }
    
    _isTracking = false;
    return true;
  }
  
  // تحديث الموقع الحالي
  Future<void> _updateLocation(String workerId) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      await _sendLocationToServer(workerId, position);
    } catch (e) {
      // تسجيل الخطأ
      print('خطأ في تحديث الموقع: $e');
    }
  }
  
  // إرسال الموقع إلى الخادم
  Future<bool> _sendLocationToServer(String workerId, Position position) async {
    try {
      final location = WorkerLocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: DateTime.now(),
        accuracy: position.accuracy,
        heading: position.heading,
        speed: position.speed,
      );
      
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/location');
      
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(location.toJson()),
      );
      
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      // تسجيل الخطأ
      print('خطأ في إرسال الموقع إلى الخادم: $e');
      return false;
    }
  }
  
  // إخبار الخادم ببدء التتبع
  Future<bool> _notifyServerStartTracking(String workerId) async {
    try {
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/location/start');
      
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }
  
  // إخبار الخادم بإيقاف التتبع
  Future<bool> _notifyServerStopTracking(String workerId) async {
    try {
      final url = Uri.parse('${ApiPaths.baseUrl}${ApiPaths.workers}/$workerId/location/stop');
      
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }
  
  // حفظ حالة التتبع في التخزين المحلي
  Future<void> _saveTrackingState(bool isTracking, String? workerId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('worker_location_tracking', isTracking);
    if (workerId != null) {
      await prefs.setString('worker_location_worker_id', workerId);
    } else {
      await prefs.remove('worker_location_worker_id');
    }
  }
  
  // استرجاع حالة التتبع من التخزين المحلي
  Future<bool> isTracking() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('worker_location_tracking') ?? false;
  }
  
  // استرجاع معرف الصنايعي من التخزين المحلي
  Future<String?> getTrackingWorkerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('worker_location_worker_id');
  }
  
  // إعادة تشغيل التتبع إذا كان نشطًا عند إعادة تشغيل التطبيق
  Future<bool> resumeTrackingIfActive() async {
    final isActive = await isTracking();
    if (isActive) {
      final workerId = await getTrackingWorkerId();
      if (workerId != null) {
        return await startTracking(workerId: workerId);
      }
    }
    return false;
  }
  
  /// تعيين وتخزين نطاق خدمة الصنايعي
  Future<bool> saveServiceArea({
    required String workerId,
    required double latitude,
    required double longitude,
    required double radius,
  }) async {
    try {
      setServiceArea(latitude, longitude, radius);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('worker_service_area_lat', latitude);
      await prefs.setDouble('worker_service_area_lng', longitude);
      await prefs.setDouble('worker_service_area_radius', radius);
      
      // يمكن إضافة منطق لإرسال بيانات نطاق الخدمة إلى الخادم هنا
      
      return true;
    } catch (e) {
      print('خطأ في حفظ نطاق الخدمة: $e');
      return false;
    }
  }
  
  /// استرجاع نطاق خدمة الصنايعي المخزن
  Future<WorkerServiceArea?> getSavedServiceArea() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('worker_service_area_lat');
      final lng = prefs.getDouble('worker_service_area_lng');
      final radius = prefs.getDouble('worker_service_area_radius');
      
      if (lat != null && lng != null && radius != null) {
        final area = WorkerServiceArea(
          latitude: lat,
          longitude: lng,
          radius: radius,
        );
        
        setServiceArea(lat, lng, radius);
        return area;
      }
      
      return null;
    } catch (e) {
      print('خطأ في استرجاع نطاق الخدمة: $e');
      return null;
    }
  }

  /// التحقق ما إذا كان الموقع المعطى يقع ضمن نطاق خدمة الصنايعي
  bool isLocationWithinServiceArea(double latitude, double longitude) {
    if (_serviceArea == null) return false;
    
    final LatLng workerLocation = LatLng(_serviceArea!.latitude, _serviceArea!.longitude);
    final LatLng targetLocation = LatLng(latitude, longitude);
    
    return isPointInCircle(
      targetLocation,
      workerLocation,
      _serviceArea!.radius,
    );
  }
} 