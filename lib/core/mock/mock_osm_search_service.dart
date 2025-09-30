import 'package:http/http.dart' as http;
import '../services/osm_search_service.dart';
import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// محاكاة لخدمة البحث عن المواقع في OpenStreetMap
class MockOsmSearchService extends OsmSearchService {
  MockOsmSearchService() : super(client: http.Client());
  
  @override
  Future<Either<Failure, List<LocationSearchResult>>> searchLocation(String query) async {
    await Future.delayed(const Duration(milliseconds: 800)); // محاكاة شبكة حقيقية
    
    // نتائج وهمية للبحث
    final mockResults = [
      LocationSearchResult(
        displayName: 'القاهرة، مصر',
        latitude: 30.0444,
        longitude: 31.2357,
        type: 'city',
        country: 'مصر',
        city: 'القاهرة',
      ),
      LocationSearchResult(
        displayName: 'الإسكندرية، مصر',
        latitude: 31.2001,
        longitude: 29.9187,
        type: 'city',
        country: 'مصر',
        city: 'الإسكندرية',
      ),
      LocationSearchResult(
        displayName: 'الجيزة، محافظة الجيزة، مصر',
        latitude: 30.0131,
        longitude: 31.2089,
        type: 'city',
        country: 'مصر',
        city: 'الجيزة',
      ),
      LocationSearchResult(
        displayName: 'شرم الشيخ، جنوب سيناء، مصر',
        latitude: 27.9158,
        longitude: 34.3300,
        type: 'city',
        country: 'مصر',
        city: 'شرم الشيخ',
      ),
      LocationSearchResult(
        displayName: 'الأقصر، مصر',
        latitude: 25.6872,
        longitude: 32.6396,
        type: 'city',
        country: 'مصر',
        city: 'الأقصر',
      ),
      LocationSearchResult(
        displayName: 'أسوان، مصر',
        latitude: 24.0889,
        longitude: 32.8998,
        type: 'city',
        country: 'مصر',
        city: 'أسوان',
      ),
    ];
    
    if (query.isEmpty) return const Right([]);
    
    // تصفية النتائج بناءً على الاستعلام
    final filteredResults = mockResults
        .where((result) => 
            result.displayName.contains(query) || 
            (result.city != null && result.city!.contains(query)))
        .toList();
    
    return Right(filteredResults);
  }
  
  @override
  Future<Either<Failure, LocationSearchResult>> reverseGeocode(double latitude, double longitude) async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    // موقع وهمي يستند إلى الإحداثيات
    return Right(
      LocationSearchResult(
        displayName: 'موقع وهمي (${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)})',
        latitude: latitude,
        longitude: longitude,
        type: 'address',
        country: 'مصر',
        city: _getCityBasedOnCoordinates(latitude, longitude),
      ),
    );
  }
  
  // دالة مساعدة تعيد اسم مدينة تقريبي بناءً على الإحداثيات
  String _getCityBasedOnCoordinates(double lat, double lng) {
    // التحقق من إحداثيات القاهرة تقريبًا
    if (lat >= 29.8 && lat <= 30.2 && lng >= 31.0 && lng <= 31.5) {
      return 'القاهرة';
    }
    // التحقق من إحداثيات الإسكندرية تقريبًا
    else if (lat >= 31.0 && lat <= 31.3 && lng >= 29.8 && lng <= 30.0) {
      return 'الإسكندرية';
    }
    // افتراضي
    return 'مدينة غير معروفة';
  }
} 