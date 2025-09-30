import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/open_street_map_widget.dart';
import '../../../../core/services/osm_search_service.dart';
import '../../../../core/utils/latlng_helper.dart';
import '../../../../core/services/worker_location_service.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../orders/presentation/cubit/order_cubit.dart';
import '../../../orders/presentation/cubit/order_state.dart';

class NearbyOrdersMapPage extends StatefulWidget {
  const NearbyOrdersMapPage({Key? key}) : super(key: key);

  @override
  State<NearbyOrdersMapPage> createState() => _NearbyOrdersMapPageState();
}

class _NearbyOrdersMapPageState extends State<NearbyOrdersMapPage> {
  late MapController _mapController;
  final List<Marker> _markers = [];
  LatLng _workerLocation = const LatLng(30.0444, 31.2357); // القاهرة كموقع افتراضي
  double _filterRadius = 10.0; // نصف قطر البحث بالكيلومترات
  bool _isLoading = false;
  List<OrderModel> _nearbyOrders = [];
  OrderModel? _selectedOrder;
  
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _initializeMap();
  }
  
  Future<void> _initializeMap() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // استرداد موقع الصنايعي ونطاق خدمته
      final authState = context.read<AuthCubit>().state;
      if (authState.user != null) {
        final service = WorkerLocationService();
        final savedArea = await service.getSavedServiceArea();
        
        if (savedArea != null) {
          setState(() {
            _workerLocation = LatLng(savedArea.latitude, savedArea.longitude);
            _filterRadius = savedArea.radius;
          });
        }
      }
      
      await _loadNearbyOrders();
    } catch (e) {
      _showError('حدث خطأ أثناء تحميل البيانات: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  Future<void> _loadNearbyOrders() async {
    try {
      // في البيئة الحقيقية، ستقوم بجلب الطلبات من الخادم أو من OrderCubit
      // هنا نستخدم بيانات وهمية للتوضيح
      
      // طلبات وهمية قريبة
      final ordersCubit = context.read<OrderCubit>();
      List<OrderModel> orders = ordersCubit.state.orders;
      
      if (orders.isEmpty) {
        // إذا لم تكن هناك طلبات، أضف بعض البيانات الوهمية للتجربة
        orders = [
          OrderModel(
            id: '1',
            serviceName: 'صيانة كهرباء',
            description: 'مشكلة في الأسلاك الكهربائية بغرفة المعيشة',
            location: 'المعادي، القاهرة',
            price: 150,
            date: DateTime.now().subtract(const Duration(hours: 2)),
            status: OrderStatus.pending,
            clientId: 'client1',
            clientName: 'محمد أحمد',
            latitude: 30.0588,
            longitude: 31.2234,
          ),
          OrderModel(
            id: '2',
            serviceName: 'تصليح تكييف',
            description: 'التكييف لا يبرد بشكل جيد',
            location: 'مدينة نصر، القاهرة',
            price: 200,
            date: DateTime.now().subtract(const Duration(hours: 5)),
            status: OrderStatus.pending,
            clientId: 'client2',
            clientName: 'أحمد خالد',
            latitude: 30.0700,
            longitude: 31.2800,
          ),
          OrderModel(
            id: '3',
            serviceName: 'سباكة',
            description: 'تسريب ماء في المطبخ تحت الحوض',
            location: 'المهندسين، الجيزة',
            price: 120,
            date: DateTime.now().subtract(const Duration(hours: 8)),
            status: OrderStatus.pending,
            clientId: 'client3',
            clientName: 'عمر محمود',
            latitude: 30.0556,
            longitude: 31.2090,
          ),
        ];
      }
      
      setState(() {
        _nearbyOrders = orders;
        _updateMarkersOnMap();
      });
    } catch (e) {
      _showError('حدث خطأ أثناء تحميل الطلبات: $e');
    }
  }
  
  // تحديث العلامات على الخريطة
  void _updateMarkersOnMap() {
    _markers.clear();
    
    // إضافة موقع الصنايعي
    _markers.add(
      createOsmMarker(
        id: 'workerLocation',
        position: _workerLocation,
        title: 'موقعي',
        icon: Icon(
          Icons.person_pin_circle,
          color: AppTheme.deepBlue,
          size: 40,
        ),
      ),
    );
    
    // إضافة الطلبات كعلامات
    for (final order in _nearbyOrders) {
      if (order.latitude != null && order.longitude != null) {
        final orderPosition = LatLng(order.latitude!, order.longitude!);
        
        // حساب المسافة بين الصنايعي والطلب
        final double distanceKm = _calculateDistance(
          _workerLocation.latitude,
          _workerLocation.longitude,
          order.latitude!,
          order.longitude!,
        );
        
        // تصفية حسب نصف القطر
        if (distanceKm <= _filterRadius) {
          _markers.add(
            createOsmMarker(
              id: 'order_${order.id}',
              position: orderPosition,
              title: order.serviceName,
              snippet: '${distanceKm.toStringAsFixed(1)} كم',
              icon: Icon(
                _getServiceIcon(order.serviceName),
                color: AppTheme.errorColor,
                size: 30,
              ),
              onTap: () {
                _selectOrder(order);
              },
            ),
          );
        }
      }
    }
    
    // تحريك الخريطة لعرض جميع العلامات
    if (_markers.length > 1) {
      // حساب الحدود التي تشمل جميع العلامات
      double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
      
      for (final marker in _markers) {
        minLat = min(minLat, marker.point.latitude);
        maxLat = max(maxLat, marker.point.latitude);
        minLng = min(minLng, marker.point.longitude);
        maxLng = max(maxLng, marker.point.longitude);
      }
      
      // انتقال الخريطة للمنتصف
      _mapController.fitBounds(
        LatLngBounds(
          LatLng(minLat, minLng),
          LatLng(maxLat, maxLng),
        ),
        options: const FitBoundsOptions(padding: EdgeInsets.all(50)),
      );
    } else if (_markers.isNotEmpty) {
      _mapController.move(_markers.first.point, 13);
    }
  }
  
  // حساب المسافة بين نقطتين بالكيلومترات
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return calculateDistance(
      LatLng(lat1, lon1),
      LatLng(lat2, lon2),
    );
  }
  
  // تحويل من درجة إلى راديان
  double _toRadians(double degree) {
    return degree * (pi / 180);
  }
  
  // تحديد طلب
  void _selectOrder(OrderModel order) {
    setState(() {
      _selectedOrder = order;
    });
    
    // التأكد من أن الطلب مرئي على الخريطة
    if (order.latitude != null && order.longitude != null) {
      _mapController.move(LatLng(order.latitude!, order.longitude!), 15);
    }
  }
  
  // أيقونة مناسبة لنوع الخدمة
  IconData _getServiceIcon(String serviceName) {
    switch (serviceName.toLowerCase()) {
      case 'كهرباء':
      case 'صيانة كهرباء':
        return Icons.electrical_services;
      case 'سباكة':
        return Icons.plumbing;
      case 'نجارة':
        return Icons.carpenter;
      case 'تكييف':
      case 'تصليح تكييف':
        return Icons.ac_unit;
      case 'نقل أثاث':
        return Icons.chair;
      case 'تنظيف':
        return Icons.cleaning_services;
      default:
        return Icons.handyman;
    }
  }
  
  // عرض رسالة خطأ
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الطلبات القريبة'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNearbyOrders,
            tooltip: 'تحديث الطلبات',
          ),
        ],
      ),
      body: Stack(
        children: [
          // الخريطة
          OpenStreetMapWidget(
            center: _workerLocation,
            markers: _markers,
            height: MediaQuery.of(context).size.height,
            zoom: 12,
            onMapCreated: (controller) {
              _mapController = controller;
            },
          ),

          // دائرة نطاق البحث
          Positioned.fill(
            child: CustomPaint(
              painter: ServiceRadiusPainter(
                center: _workerLocation,
                radiusKm: _filterRadius,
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

          // شريط عدد الطلبات القريبة
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.handyman, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'الطلبات المتاحة: ${_markers.length - 1}', // طرح 1 لعدم احتساب علامة الصنايعي
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: _showFilterOptions,
                    tooltip: 'تصفية الطلبات',
                  ),
                ],
              ),
            ),
          ),

          // تفاصيل الطلب المحدد
          if (_selectedOrder != null)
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _getServiceIcon(_selectedOrder!.serviceName),
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedOrder!.serviceName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              Text(
                                'العميل: ${_selectedOrder!.clientName}',
                                style: TextStyle(
                                  color: AppTheme.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_selectedOrder!.price.toString()} ج.م',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // وصف الطلب
                    Text(
                      _selectedOrder!.description,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    // الموقع
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppTheme.textMedium,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _selectedOrder!.location,
                            style: TextStyle(
                              color: AppTheme.textMedium,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // أزرار الإجراءات
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // إغلاق تفاصيل الطلب
                              setState(() {
                                _selectedOrder = null;
                              });
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('إغلاق'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // قبول الطلب
                              _acceptOrder(_selectedOrder!);
                            },
                            icon: const Icon(Icons.check),
                            label: const Text('قبول الطلب'),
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
  
  // عرض خيارات التصفية
  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تصفية الطلبات',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ضبط نطاق البحث
                  Text(
                    'نطاق البحث: ${_filterRadius.toStringAsFixed(1)} كم',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _filterRadius,
                    min: 1.0,
                    max: 50.0,
                    divisions: 49,
                    label: '${_filterRadius.toStringAsFixed(1)} كم',
                    onChanged: (value) {
                      setModalState(() {
                        _filterRadius = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  // أزرار الإجراءات
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('إلغاء'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            // تطبيق التصفية
                            _updateMarkersOnMap();
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: AppTheme.cardColor,
                        ),
                        child: const Text('تطبيق'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
  
  // قبول الطلب
  void _acceptOrder(OrderModel order) {
    // هنا يمكن إضافة منطق قبول الطلب
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم قبول الطلب: ${order.serviceName}'),
        backgroundColor: AppTheme.successColor,
      ),
    );
    
    setState(() {
      _selectedOrder = null;
      // تحديث القائمة بعد قبول الطلب (إزالته من القائمة)
      _nearbyOrders.removeWhere((o) => o.id == order.id);
      _updateMarkersOnMap();
    });
  }
}

// رسام نطاق الخدمة على الخريطة
class ServiceRadiusPainter extends CustomPainter {
  final LatLng center;
  final double radiusKm;
  final MapController mapController;
  
  ServiceRadiusPainter({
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
      ..color = AppTheme.primaryColor.withOpacity(0.1)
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
      ..strokeWidth = 1.5;
    
    canvas.drawCircle(
      Offset(centerPixel.x, centerPixel.y),
      radiusPixels,
      borderPaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant ServiceRadiusPainter oldDelegate) {
    return center != oldDelegate.center || 
           radiusKm != oldDelegate.radiusKm || 
           mapController != oldDelegate.mapController;
  }
} 