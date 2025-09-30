import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/open_street_map_widget.dart';
import '../../../../core/utils/latlng_helper.dart';
import '../../domain/models/order_model.dart';

/// مكون خريطة لعرض موقع الطلب
class OrderMapWidget extends StatefulWidget {
  final OrderModel order;
  final double height;
  final bool enableNavigation;

  const OrderMapWidget({
    Key? key,
    required this.order,
    this.height = 150,
    this.enableNavigation = true,
  }) : super(key: key);

  @override
  State<OrderMapWidget> createState() => _OrderMapWidgetState();
}

class _OrderMapWidgetState extends State<OrderMapWidget> {
  late MapController _mapController;
  final List<Marker> _markers = [];

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _initMarker();
  }

  void _initMarker() {
    if (widget.order.latitude != null && widget.order.longitude != null) {
      _markers.add(
        createOsmMarker(
          id: 'orderLocation',
          position: LatLng(widget.order.latitude!, widget.order.longitude!),
          title: 'موقع الطلب',
        ),
      );
    }
  }

  void _openLocationInMaps() async {
    if (widget.order.latitude != null && widget.order.longitude != null) {
      final url = Uri.parse(
        'https://www.openstreetmap.org/?mlat=${widget.order.latitude}&mlon=${widget.order.longitude}&zoom=15',
      );
      try {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل في فتح الخريطة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // إذا لم يكن للطلب إحداثيات، نعرض رسالة بدلاً من الخريطة
    if (widget.order.latitude == null || widget.order.longitude == null) {
      return Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text('لا توجد إحداثيات متاحة لهذا الطلب'),
        ),
      );
    }

    return Column(
      children: [
        // الخريطة
        OpenStreetMapWidget(
          center: LatLng(widget.order.latitude!, widget.order.longitude!),
          height: widget.height,
          markers: _markers,
          zoom: 15,
          onMapCreated: (controller) {
            _mapController = controller;
          },
        ),
        
        // زر فتح الموقع في تطبيق الخرائط
        if (widget.enableNavigation) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _openLocationInMaps,
              icon: const Icon(Icons.directions),
              label: const Text('الحصول على الاتجاهات'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ],
    );
  }
} 