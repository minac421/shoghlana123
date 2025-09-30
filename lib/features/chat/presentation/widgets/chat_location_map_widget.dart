import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/widgets/open_street_map_widget.dart';

/// مكون لعرض الموقع في رسائل المحادثة باستخدام OpenStreetMap
class ChatLocationMapWidget extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double width;
  final double height;
  
  const ChatLocationMapWidget({
    Key? key,
    required this.latitude,
    required this.longitude,
    this.width = 200,
    this.height = 200,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: OpenStreetMapWidget(
          center: LatLng(latitude, longitude),
          markers: [
            createOsmMarker(
              id: 'location',
              position: LatLng(latitude, longitude),
            ),
          ],
          height: height,
          zoom: 15,
          enableZoomControls: false,
          enableGestures: false,
        ),
      ),
    );
  }
} 