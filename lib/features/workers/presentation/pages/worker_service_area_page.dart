import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/open_street_map_widget.dart';
import '../../../../core/widgets/osm_address_search_widget.dart';
import '../../../../core/services/osm_search_service.dart';
import '../../../../core/utils/latlng_helper.dart';
import '../../../../core/services/worker_location_service.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/worker_cubit.dart';

class WorkerServiceAreaPage extends StatefulWidget {
  const WorkerServiceAreaPage({Key? key}) : super(key: key);

  @override
  State<WorkerServiceAreaPage> createState() => _WorkerServiceAreaPageState();
}

class _WorkerServiceAreaPageState extends State<WorkerServiceAreaPage> {
  late MapController _mapController;
  LatLng _centerLocation = const LatLng(30.0444, 31.2357); // القاهرة كموقع افتراضي
  double _serviceRadius = 5.0; // نصف قطر الخدمة بالكيلومترات
  final List<Marker> _markers = [];
  bool _isLoading = false;
  bool _isSearchVisible = false;
  String _selectedAddress = 'القاهرة، مصر';
  
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _initWorkerLocation();
  }
  
  Future<void> _initWorkerLocation() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // محاولة استرداد إعدادات الموقع الحالية للصنايعي
      final authState = context.read<AuthCubit>().state;
      if (authState.user != null) {
        final workerId = authState.user!.id;
        final service = WorkerLocationService();
        
        // استرجاع نطاق الخدمة المحفوظ
        final savedArea = await service.getSavedServiceArea();
        
        if (savedArea != null) {
          setState(() {
            _centerLocation = LatLng(savedArea.latitude, savedArea.longitude);
            _serviceRadius = savedArea.radius;
            
            // استرجاع العنوان من الإحداثيات
            _getAddressFromCoordinates(_centerLocation.latitude, _centerLocation.longitude)
                .then((address) {
              if (address.isNotEmpty) {
                setState(() {
                  _selectedAddress = address;
                });
              }
            });
          });
        } else {
          // في حالة عدم وجود بيانات محفوظة
          setState(() {
            _centerLocation = const LatLng(30.0444, 31.2357);
            _serviceRadius = 5.0;
            _selectedAddress = 'القاهرة، مصر';
          });
        }
      } else {
        // في حالة عدم تسجيل دخول
        setState(() {
          _centerLocation = const LatLng(30.0444, 31.2357);
          _serviceRadius = 5.0;
          _selectedAddress = 'القاهرة، مصر';
        });
      }
      
      _updateServiceAreaOnMap();
    } catch (e) {
      _showError('حدث خطأ في تحميل بيانات الموقع');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  // استرجاع العنوان من الإحداثيات
  Future<String> _getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        List<String> addressParts = [];
        
        // جمع أجزاء العنوان المتوفرة
        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }
        
        return addressParts.isNotEmpty 
            ? addressParts.join(", ") 
            : "${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}";
      }
      
      return "${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}";
    } catch (e) {
      print('خطأ في الحصول على العنوان: $e');
      return "${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}";
    }
  }
  
  void _handleSearchResultSelected(LocationSearchResult result) {
    setState(() {
      _centerLocation = LatLng(result.latitude, result.longitude);
      _selectedAddress = result.displayName;
      _isSearchVisible = false;
    });
    
    _updateServiceAreaOnMap();
    _mapController.move(_centerLocation, 12);
  }
  
  void _updateServiceAreaOnMap() {
    setState(() {
      _markers.clear();
      
      // إضافة علامة للموقع المركزي
      _markers.add(
        createOsmMarker(
          id: 'centerLocation',
          position: _centerLocation,
          title: 'مركز نطاق الخدمة',
        ),
      );
    });
  }
  
  void _saveServiceArea() {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState.user == null || authState.user!.id.isEmpty) {
        _showError('غير مسجل دخول. يرجى تسجيل الدخول أولاً');
        return;
      }
      
      final workerId = authState.user!.id;
      
      // استخدام خدمة تتبع موقع الصنايعي لحفظ نطاق الخدمة
      final service = WorkerLocationService();
      service.saveServiceArea(
        workerId: workerId,
        latitude: _centerLocation.latitude,
        longitude: _centerLocation.longitude,
        radius: _serviceRadius,
      ).then((success) {
        if (success) {
          // عرض رسالة نجاح
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حفظ نطاق الخدمة بنجاح'),
              backgroundColor: AppTheme.successColor,
            ),
          );
          
          // العودة إلى الصفحة السابقة
          Navigator.of(context).pop();
        } else {
          _showError('حدث خطأ أثناء حفظ بيانات نطاق الخدمة');
        }
      });
    } catch (e) {
      _showError('حدث خطأ أثناء حفظ بيانات نطاق الخدمة');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  // دالة الحصول على الموقع الحالي
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // التحقق من صلاحيات الموقع
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showError('تم رفض الوصول إلى الموقع');
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _showError('تم رفض الوصول إلى الموقع بشكل دائم. يرجى تغيير ذلك في إعدادات الجهاز');
        return;
      }
      
      // الحصول على الموقع الحالي
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      // تحديث الإحداثيات
      setState(() {
        _centerLocation = LatLng(position.latitude, position.longitude);
      });
      
      // الحصول على العنوان من الإحداثيات
      try {
        final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          List<String> addressParts = [];
          
          // جمع أجزاء العنوان المتوفرة
          if (place.street != null && place.street!.isNotEmpty) {
            addressParts.add(place.street!);
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            addressParts.add(place.locality!);
          }
          if (place.country != null && place.country!.isNotEmpty) {
            addressParts.add(place.country!);
          }
          
          // تكوين العنوان أو استخدام الإحداثيات إذا لم يتوفر عنوان
          setState(() {
            _selectedAddress = addressParts.isNotEmpty 
                ? addressParts.join(", ") 
                : "${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}";
          });
        }
      } catch (e) {
        print("خطأ في الحصول على العنوان: $e");
        // استخدام الإحداثيات كعنوان في حالة حدوث خطأ
        setState(() {
          _selectedAddress = "${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}";
        });
      }
      
      // تحديث الخريطة بالموقع الجديد
      _updateServiceAreaOnMap();
      _mapController.move(_centerLocation, 15);
      
      // إظهار رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديد موقعك الحالي بنجاح'),
          backgroundColor: AppTheme.successColor,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      _showError('حدث خطأ أثناء تحديد الموقع: $e');
      print("استثناء في _getCurrentLocation: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تحديد نطاق الخدمة'),
        centerTitle: true,
        actions: [
          // زر البحث
          IconButton(
            icon: Icon(
              _isSearchVisible ? Icons.close : Icons.search,
              color: Colors.black87,
            ),
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // الخريطة
          Column(
            children: [
              Expanded(
                child: OpenStreetMapWidget(
                  center: _centerLocation,
                  markers: _markers,
                  height: MediaQuery.of(context).size.height,
                  zoom: 12,
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  onTap: (position) {
                    setState(() {
                      _centerLocation = position;
                    });
                    _updateServiceAreaOnMap();
                    
                    // إغلاق البحث إذا كان مفتوحًا
                    if (_isSearchVisible) {
                      setState(() {
                        _isSearchVisible = false;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          
          // إضافة دائرة نطاق الخدمة على الخريطة
          Positioned.fill(
            child: CustomPaint(
              painter: ServiceAreaPainter(
                center: _centerLocation,
                radiusKm: _serviceRadius,
                mapController: _mapController,
              ),
            ),
          ),

          // مؤشر التحميل
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.1),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),

          // منطقة البحث (إذا كانت مرئية)
          if (_isSearchVisible)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: AppTheme.cardColor,
                padding: const EdgeInsets.all(16),
                child: OsmAddressSearchWidget(
                  onLocationSelected: _handleSearchResultSelected,
                  useMockService: false, // استخدام الخدمة الحقيقية
                ),
              ),
            ),

          // ضبط نطاق الخدمة
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // عنوان الموقع
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppTheme.primaryColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _selectedAddress,
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // ضبط نطاق الخدمة
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.radar,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'نطاق الخدمة: ${_serviceRadius.toStringAsFixed(1)} كم',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _serviceRadius,
                        min: 1.0,
                        max: 20.0,
                        divisions: 19,
                        label: "${_serviceRadius.toStringAsFixed(1)} كم",
                        onChanged: (value) {
                          setState(() {
                            _serviceRadius = value;
                          });
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // أزرار الإجراءات
                  Row(
                    children: [
                      // زر استخدام الموقع الحالي
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _getCurrentLocation,
                          icon: const Icon(Icons.my_location),
                          label: const Text('الموقع الحالي'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // زر حفظ نطاق الخدمة
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _saveServiceArea,
                          icon: const Icon(Icons.check),
                          label: const Text('حفظ النطاق'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: AppTheme.cardColor,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// رسّام لدائرة نطاق الخدمة
class ServiceAreaPainter extends CustomPainter {
  final LatLng center;
  final double radiusKm;
  final MapController mapController;
  
  ServiceAreaPainter({
    required this.center,
    required this.radiusKm,
    required this.mapController,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    // تحويل الإحداثيات إلى بكسل
    final centerPixel = mapController.latLngToScreenPoint(center)!;
    
    // يجب حساب نصف القطر بالبكسل
    // نحسب نقطة على بعد 1 كم وننظر إلى المسافة بالبكسل
    final oneKmLatLng = calculateLatLngAtDistance(center, 1.0, 90);
    final oneKmPixel = mapController.latLngToScreenPoint(oneKmLatLng)!;
    
    // المسافة بالبكسل لكل كيلومتر
    final pixelsPerKm = (oneKmPixel.x - centerPixel.x).abs();
    
    // حساب نصف قطر الدائرة بالبكسل
    final radiusPixels = pixelsPerKm * radiusKm;
    
    // رسم الدائرة
    final paint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(centerPixel.x, centerPixel.y),
      radiusPixels,
      paint,
    );
    
    // رسم حدود الدائرة
    final borderPaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawCircle(
      Offset(centerPixel.x, centerPixel.y),
      radiusPixels,
      borderPaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant ServiceAreaPainter oldDelegate) {
    return center != oldDelegate.center || 
           radiusKm != oldDelegate.radiusKm || 
           mapController != oldDelegate.mapController;
  }
} 