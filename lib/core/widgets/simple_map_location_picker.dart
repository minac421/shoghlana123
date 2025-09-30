import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../utils/latlng_helper.dart';
import 'open_street_map_widget.dart';
import '../theme/app_theme.dart';

/// مكون مبسط لاختيار الموقع باستخدام OpenStreetMap
class SimpleMapLocationPicker extends StatefulWidget {
  /// دالة ترجع الموقع المختار
  final Function(double latitude, double longitude, String address) onLocationSelected;
  /// خط العرض الأولي (اختياري)
  final double? initialLatitude;
  /// خط الطول الأولي (اختياري)
  final double? initialLongitude;

  const SimpleMapLocationPicker({
    Key? key,
    required this.onLocationSelected,
    this.initialLatitude,
    this.initialLongitude,
  }) : super(key: key);

  @override
  State<SimpleMapLocationPicker> createState() => _SimpleMapLocationPickerState();
}

class _SimpleMapLocationPickerState extends State<SimpleMapLocationPicker> {
  // الإحداثيات الافتراضية للقاهرة
  late double _latitude;
  late double _longitude;
  String _address = "القاهرة، مصر";
  bool _isLoading = false;
  
  // متحكم الخريطة
  late MapController _mapController;
  
  // قائمة العلامات
  final List<Marker> _markers = [];
  
  @override
  void initState() {
    super.initState();
    
    // استخدام الإحداثيات الأولية إذا تم توفيرها، وإلا استخدم القيم الافتراضية
    _latitude = widget.initialLatitude ?? 30.0444;
    _longitude = widget.initialLongitude ?? 31.2357;
    
    _mapController = MapController();
    
    // إضافة علامة افتراضية
    _markers.add(
      createOsmMarker(
        id: 'initial',
        position: LatLng(_latitude, _longitude),
        title: 'الموقع الحالي',
      ),
    );
    
    // محاولة تحديد الموقع الحالي إذا لم يتم توفير إحداثيات أولية
    if (widget.initialLatitude == null || widget.initialLongitude == null) {
      _getCurrentLocation();
    } else {
      // محاولة الحصول على العنوان للإحداثيات الأولية
      _getAddressFromCoordinates(_latitude, _longitude);
    }
  }
  
  // الحصول على الموقع الحالي
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // التحقق من الأذونات
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      // إذا لم يتم السماح، نستخدم الموقع الافتراضي
      if (permission == LocationPermission.denied || 
          permission == LocationPermission.deniedForever) {
        _showMessage('لم يتم السماح بتحديد الموقع. سيتم استخدام موقع افتراضي.', isError: true);
        return;
      }
      
      // محاولة الحصول على الموقع
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      // تحديث الموقع
      _updateLocation(position.latitude, position.longitude);
    } catch (e) {
      print('خطأ في تحديد الموقع: $e');
      _showMessage('تعذر تحديد الموقع. سيتم استخدام موقع افتراضي.', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  // تحديث الموقع على الخريطة
  void _updateLocation(double lat, double lng) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _markers.clear();
      _markers.add(
        createOsmMarker(
          id: 'selected',
          position: LatLng(lat, lng),
          title: 'الموقع المحدد',
        ),
      );
    });
    
    // تحريك الخريطة إلى الموقع الجديد
    _mapController.move(LatLng(lat, lng), 15);
    
    // محاولة الحصول على العنوان
    _getAddressFromCoordinates(lat, lng);
  }
  
  // الحصول على العنوان من الإحداثيات
  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        List<String> addressParts = [];
        
        // تجميع أجزاء العنوان المتوفرة
        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }
        
        // تكوين العنوان النهائي
        String formattedAddress = addressParts.isNotEmpty 
            ? addressParts.join(', ') 
            : '$lat, $lng';
            
        setState(() {
          _address = formattedAddress;
        });
      } else {
        // إذا لم نجد عنوان، نستخدم الإحداثيات
        setState(() {
          _address = '$lat, $lng';
        });
      }
    } catch (e) {
      print('خطأ في الحصول على العنوان: $e');
      setState(() {
        _address = '$lat, $lng';
      });
    }
  }
  
  // عرض رسالة للمستخدم
  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : AppTheme.successColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  // تأكيد اختيار الموقع
  void _confirmLocation() {
    widget.onLocationSelected(_latitude, _longitude, _address);
    Navigator.of(context).pop();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختيار الموقع'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // الخريطة
          OpenStreetMapWidget(
            center: LatLng(_latitude, _longitude),
            markers: _markers,
            height: MediaQuery.of(context).size.height,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: (position) {
              _updateLocation(position.latitude, position.longitude);
            },
          ),
          
          // مؤشر التحميل
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.1),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          
          // شريط المعلومات والأزرار
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -1),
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
                          _address.isNotEmpty ? _address : 'موقع غير معروف',
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                        ),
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
                      
                      // زر تأكيد الموقع
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _confirmLocation,
                          icon: const Icon(Icons.check),
                          label: const Text('تأكيد الموقع'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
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
          
          // زر إعادة تمركز الخريطة
          Positioned(
            right: 16,
            bottom: 150,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () {
                _mapController.move(LatLng(_latitude, _longitude), 15);
              },
              child: const Icon(Icons.center_focus_strong, color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
} 