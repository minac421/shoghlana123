import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../theme/app_theme.dart';
import 'open_street_map_widget.dart';
import '../utils/latlng_helper.dart';
import 'osm_address_search_widget.dart';
import '../services/osm_search_service.dart';

/// مكون لاختيار الموقع باستخدام OpenStreetMap
class MapLocationPickerOSM extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final Function(double latitude, double longitude, String address) onLocationSelected;

  const MapLocationPickerOSM({
    Key? key,
    this.initialLatitude = 30.0444,
    this.initialLongitude = 31.2357,
    required this.onLocationSelected,
  }) : super(key: key);

  @override
  State<MapLocationPickerOSM> createState() => _MapLocationPickerOSMState();
}

class _MapLocationPickerOSMState extends State<MapLocationPickerOSM> {
  late double _latitude;
  late double _longitude;
  late String _address;
  late MapController _mapController;
  final List<Marker> _markers = [];
  bool _isLoading = false;
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    _latitude = widget.initialLatitude ?? 30.0444;
    _longitude = widget.initialLongitude ?? 31.2357;
    _address = '';
    _mapController = MapController();
    _initMap();
  }

  Future<void> _initMap() async {
    // استخدم الموقع الأولي إذا تم توفيره
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _updateLocation(widget.initialLatitude!, widget.initialLongitude!);
    } else {
      // استخدم موقع افتراضي أولاً لتجنب الشاشة الفارغة
      setState(() {
        _latitude = 30.0444; // موقع افتراضي (القاهرة)
        _longitude = 31.2357;
        _markers.clear();
        _markers.add(
          createOsmMarker(
            id: 'defaultLocation',
            position: LatLng(_latitude, _longitude),
            title: 'الموقع المحدد',
          ),
        );
      });
      
      // ثم حاول الحصول على الموقع الحالي
      try {
        // فحص إذا كانت الصلاحيات متوفرة
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
            // ابق على الموقع الافتراضي إذا تم رفض الصلاحية
            return;
          }
        }
        
        // الحصول على الموقع الحالي
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 5),
        ).catchError((e) {
          print("خطأ في _initMap: $e");
          // استخدام الموقع الافتراضي في حالة عدم الحصول على الموقع
          return null;
        });
        
        if (position != null) {
          _updateLocation(position.latitude, position.longitude);
        }
      } catch (e) {
        print("استثناء في _initMap: $e");
        // استمر باستخدام الموقع الافتراضي في حالة الخطأ
      }
    }
  }

  void _updateLocation(double latitude, double longitude) async {
    setState(() {
      _latitude = latitude;
      _longitude = longitude;
      _isLoading = true;
    });

    try {
      // الحصول على العنوان من الإحداثيات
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
        
        // تكوين العنوان أو استخدام الإحداثيات إذا لم يتوفر عنوان
        String formattedAddress = addressParts.isNotEmpty 
            ? addressParts.join(", ") 
            : "${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}";
            
        setState(() {
          _address = formattedAddress;
        });
      } else {
        // استخدام الإحداثيات إذا لم يتم العثور على عنوان
        setState(() {
          _address = "${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}";
        });
      }
    } catch (e) {
      // استخدام الإحداثيات في حالة حدوث خطأ
      setState(() {
        _address = "${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}";
      });
      print("خطأ في الحصول على العنوان: $e");
    }

    // تحديث العلامة على الخريطة
    setState(() {
      _markers.clear();
      _markers.add(
        createOsmMarker(
          id: 'selectedLocation',
          position: LatLng(latitude, longitude),
          title: 'الموقع المحدد',
        ),
      );
      _isLoading = false;
    });

    // تحديث مركز الخريطة
    _mapController.move(LatLng(latitude, longitude), 15);
  }

  void _handleConfirmLocation() {
    widget.onLocationSelected(_latitude, _longitude, _address);
  }

  void _handleUseCurrentLocation() async {
    try {
      setState(() {
        _isLoading = true;
      });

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
        _showError('تم رفض الوصول إلى الموقع بشكل دائم. يرجى تغيير ذلك في إعدادات الجهاز.');
        return;
      }

      // الحصول على الموقع الحالي
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      ).catchError((e) {
        print("خطأ في الحصول على الموقع: $e");
        // استخدام موقع افتراضي في حالة الفشل (القاهرة)
        _showError('تعذر الحصول على الموقع الحالي، سيتم استخدام موقع افتراضي');
        return Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      });
      
      _updateLocation(position.latitude, position.longitude);
    } catch (e) {
      _showError('حدث خطأ أثناء تحديد الموقع: $e');
      print("استثناء في _handleUseCurrentLocation: $e");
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
        backgroundColor: Colors.red,
      ),
    );
  }

  void _handleSearchResultSelected(LocationSearchResult result) {
    _updateLocation(result.latitude, result.longitude);
    setState(() {
      _isSearchVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختيار الموقع'),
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
          OpenStreetMapWidget(
            center: LatLng(_latitude, _longitude),
            markers: _markers,
            height: MediaQuery.of(context).size.height,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: (position) {
              _updateLocation(position.latitude, position.longitude);
              // إغلاق البحث إذا كان مفتوحًا
              if (_isSearchVisible) {
                setState(() {
                  _isSearchVisible = false;
                });
              }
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

          // منطقة البحث (إذا كانت مرئية)
          if (_isSearchVisible)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: OsmAddressSearchWidget(
                  onLocationSelected: _handleSearchResultSelected,
                  useMockService: false, // استخدام الخدمة الحقيقية
                ),
              ),
            ),

          // معلومات الموقع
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
                          onPressed: _handleUseCurrentLocation,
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
                          onPressed: _handleConfirmLocation,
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

          // زر العودة للمركز
          Positioned(
            right: 16,
            bottom: 200,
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