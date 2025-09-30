import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import '../error/failures.dart';

/// نموذج لنتيجة البحث عن الموقع
class LocationSearchResult {
  final String displayName;
  final double latitude;
  final double longitude;
  final String? type;
  final String? country;
  final String? city;

  LocationSearchResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.type,
    this.country,
    this.city,
  });

  LatLng toLatLng() => LatLng(latitude, longitude);

  factory LocationSearchResult.fromJson(Map<String, dynamic> json) {
    return LocationSearchResult(
      displayName: json['display_name'] ?? '',
      latitude: double.tryParse(json['lat'] ?? '0') ?? 0,
      longitude: double.tryParse(json['lon'] ?? '0') ?? 0,
      type: json['type'],
      country: json['address']?['country'],
      city: json['address']?['city'] ?? json['address']?['town'] ?? json['address']?['village'],
    );
  }
}

/// خدمة البحث عن العناوين باستخدام OpenStreetMap Nominatim API
class OsmSearchService {
  final http.Client client;
  
  OsmSearchService({required this.client});
  
  /// البحث عن عنوان بناءً على نص البحث
  Future<Either<Failure, List<LocationSearchResult>>> searchLocation(String query) async {
    if (query.trim().isEmpty) {
      return const Right([]);
    }
    
    try {
      // تنسيق الرابط للبحث في Nominatim API
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&addressdetails=1&limit=10&accept-language=ar'
      );
      
      final response = await client.get(
        url,
        headers: {
          'User-Agent': 'Shoglana-App', // مهم لاحترام قواعد استخدام Nominatim API
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body);
        final locations = results
            .map((result) => LocationSearchResult.fromJson(result))
            .toList();
        return Right(locations);
      } else {
        return Left(ServerFailure('فشل البحث: ${response.statusCode}'));
      }
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء البحث: $e'));
    }
  }
  
  /// البحث عن عنوان بناءً على الإحداثيات (عملية عكسية للبحث)
  Future<Either<Failure, LocationSearchResult>> reverseGeocode(double latitude, double longitude) async {
    try {
      // تنسيق الرابط للبحث العكسي في Nominatim API
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=$latitude&lon=$longitude&format=json&addressdetails=1&accept-language=ar'
      );
      
      final response = await client.get(
        url,
        headers: {
          'User-Agent': 'Shoglana-App',
        },
      );
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> result = json.decode(response.body);
        return Right(LocationSearchResult.fromJson(result));
      } else {
        return Left(ServerFailure('فشل البحث العكسي: ${response.statusCode}'));
      }
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء البحث العكسي: $e'));
    }
  }
}

/// محاكاة لخدمة البحث للبيئات التجريبية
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
    
    // موقع وهمي لإحداثيات القاهرة
    return Right(
      LocationSearchResult(
        displayName: 'وسط القاهرة، القاهرة، مصر',
        latitude: latitude,
        longitude: longitude,
        type: 'neighbourhood',
        country: 'مصر',
        city: 'القاهرة',
      ),
    );
  }
} 