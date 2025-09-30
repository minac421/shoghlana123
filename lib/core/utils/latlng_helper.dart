import 'package:latlong2/latlong.dart' as osm;
import 'dart:math' as math;

/// مساعد للعمل مع إحداثيات OpenStreetMap
class LatLngHelper {
  /// إنشاء إحداثيات OpenStreetMap من خلال قيم مباشرة للعرض والطول
  static osm.LatLng create(double latitude, double longitude) {
    return osm.LatLng(latitude, longitude);
  }
}

/// حساب المسافة بين نقطتين إحداثيات بالكيلومترات
double calculateDistance(osm.LatLng point1, osm.LatLng point2) {
  const double earthRadius = 6371; // نصف قطر الأرض بالكيلومتر
  
  // تحويل الإحداثيات من درجات إلى راديان
  final double lat1 = point1.latitude * (math.pi / 180);
  final double lon1 = point1.longitude * (math.pi / 180);
  final double lat2 = point2.latitude * (math.pi / 180);
  final double lon2 = point2.longitude * (math.pi / 180);
  
  // صيغة هافرساين (Haversine formula)
  final double dLat = lat2 - lat1;
  final double dLon = lon2 - lon1;
  
  final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1) * math.cos(lat2) *
      math.sin(dLon / 2) * math.sin(dLon / 2);
      
  final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  final double distance = earthRadius * c;
  
  return distance;
}

/// حساب نقطة على مسافة معينة وزاوية معينة من نقطة البداية
osm.LatLng calculateLatLngAtDistance(osm.LatLng start, double distanceKm, double bearingDegrees) {
  const double earthRadius = 6371.0; // بالكيلومتر
  
  // تحويل من درجات إلى راديان
  final double lat1 = start.latitude * (math.pi / 180);
  final double lon1 = start.longitude * (math.pi / 180);
  final double bearingRad = bearingDegrees * (math.pi / 180);
  
  // حساب الإحداثيات الجديدة
  final double lat2 = math.asin(math.sin(lat1) * math.cos(distanceKm / earthRadius) +
      math.cos(lat1) * math.sin(distanceKm / earthRadius) * math.cos(bearingRad));
  
  final double lon2 = lon1 + math.atan2(
      math.sin(bearingRad) * math.sin(distanceKm / earthRadius) * math.cos(lat1),
      math.cos(distanceKm / earthRadius) - math.sin(lat1) * math.sin(lat2));
  
  // تحويل من راديان إلى درجات
  final double lat2Deg = lat2 * (180 / math.pi);
  final double lon2Deg = lon2 * (180 / math.pi);
  
  return osm.LatLng(lat2Deg, lon2Deg);
}

/// إنشاء قائمة نقاط لتكوين دائرة حول مركز
List<osm.LatLng> createCirclePoints(osm.LatLng center, double radiusKm, {int steps = 36}) {
  List<osm.LatLng> points = [];
  
  for (int i = 0; i <= steps; i++) {
    final double bearing = (i * 360 / steps);
    points.add(calculateLatLngAtDistance(center, radiusKm, bearing));
  }
  
  return points;
}

/// التحقق مما إذا كانت النقطة داخل دائرة
bool isPointInCircle(osm.LatLng point, osm.LatLng center, double radiusKm) {
  double distance = calculateDistance(point, center);
  return distance <= radiusKm;
} 