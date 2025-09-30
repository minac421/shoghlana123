import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

/// مكون خريطة OpenStreetMap للاستخدام في جميع أنحاء التطبيق
class OpenStreetMapWidget extends StatefulWidget {
  /// موقع مركز الخريطة
  final LatLng center;
  
  /// ارتفاع الخريطة
  final double height;
  
  /// علامات تظهر على الخريطة
  final List<Marker> markers;
  
  /// مستوى التكبير
  final double zoom;
  
  /// تحديد ما إذا كان يمكن التحكم بالتكبير/التصغير
  final bool enableZoomControls;
  
  /// تحديد ما إذا كان يمكن التحكم بالخريطة عبر الإيماءات
  final bool enableGestures;
  
  /// دالة يتم استدعاؤها عند النقر على الخريطة
  final Function(LatLng)? onTap;
  
  /// دالة يتم استدعاؤها عند إنشاء الخريطة
  final Function(MapController)? onMapCreated;

  const OpenStreetMapWidget({
    Key? key,
    required this.center,
    this.height = 250,
    this.markers = const [],
    this.zoom = 15,
    this.enableZoomControls = true,
    this.enableGestures = true,
    this.onTap,
    this.onMapCreated,
  }) : super(key: key);

  @override
  State<OpenStreetMapWidget> createState() => _OpenStreetMapWidgetState();
}

class _OpenStreetMapWidgetState extends State<OpenStreetMapWidget> {
  late MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    
    // إذا تم توفير دالة onMapCreated، استدعائها مع المتحكم
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.onMapCreated != null) {
        widget.onMapCreated!(_mapController);
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: widget.center,
            initialZoom: widget.zoom,
            onTap: (tapPosition, point) {
              if (widget.onTap != null) {
                widget.onTap!(point);
              }
            },
            interactionOptions: InteractionOptions(
              enableScrollWheel: widget.enableGestures,
              enableMultiFingerGestureRace: widget.enableGestures,
              flags: widget.enableGestures
                  ? InteractiveFlag.all
                  : InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.shoglana.app',
              tileBuilder: (context, tileWidget, tile) {
                return tileWidget;
              },
              subdomains: const ['a', 'b', 'c'],
              maxNativeZoom: 19,
              maxZoom: 22,
            ),
            MarkerLayer(markers: widget.markers),
            // أزرار التحكم بالتكبير والتصغير
            if (widget.enableZoomControls)
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () async {
                      final url = Uri.parse('https://www.openstreetmap.org/copyright');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      }
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// إنشاء مؤشر (Marker) لاستخدامه مع OpenStreetMap
Marker createOsmMarker({
  required String id,
  required LatLng position,
  String? title,
  String? snippet,
  Widget? icon,
  VoidCallback? onTap,
}) {
  return Marker(
    width: 40.0,
    height: 40.0,
    point: position,
    child: GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          icon ??
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.location_on,
                  color: AppTheme.primaryColor,
                  size: 26,
                ),
              ),
          if (title != null)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    ),
  );
} 