import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart' as osm;
import 'package:dartz/dartz.dart';
import '../utils/latlng_helper.dart';

import '../error/failures.dart';

class LocationService {
  // الحصول على الموقع الحالي
  Future<Either<Failure, Position>> getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // التحقق مما إذا كانت خدمات الموقع ممكنة
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return Left(LocationFailure('خدمات الموقع غير مفعلة. يرجى تفعيلها من إعدادات الجهاز.'));
      }

      // التحقق من صلاحيات الوصول إلى الموقع
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return Left(PermissionFailure('تم رفض صلاحية الوصول إلى الموقع'));
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return Left(PermissionFailure(
            'تم رفض صلاحية الوصول إلى الموقع بشكل دائم. يرجى تفعيلها من إعدادات التطبيق.'));
      }

      // الحصول على الموقع الحالي
      final position = await Geolocator.getCurrentPosition();
      return Right(position);
    } catch (e) {
      return Left(LocationFailure('حدث خطأ أثناء الحصول على الموقع: $e'));
    }
  }

  // تحويل العنوان إلى إحداثيات
  Future<Either<Failure, osm.LatLng>> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final location = locations.first;
        return Right(osm.LatLng(location.latitude, location.longitude));
      } else {
        return Left(LocationFailure('لم يتم العثور على إحداثيات للعنوان المدخل'));
      }
    } catch (e) {
      return Left(LocationFailure('حدث خطأ أثناء تحويل العنوان إلى إحداثيات: $e'));
    }
  }

  // تحويل الإحداثيات إلى عنوان
  Future<Either<Failure, String>> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final address = '${place.street}, ${place.subLocality}, ${place.locality}, ${place.country}';
        return Right(address);
      } else {
        return Left(LocationFailure('لم يتم العثور على عنوان للإحداثيات المدخلة'));
      }
    } catch (e) {
      return Left(LocationFailure('حدث خطأ أثناء تحويل الإحداثيات إلى عنوان: $e'));
    }
  }

  // حساب المسافة بين موقعين بالكيلومتر
  double calculateDistance(osm.LatLng start, osm.LatLng end) {
    return Geolocator.distanceBetween(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    ) / 1000; // تحويل من متر إلى كيلومتر
  }

  // التحقق مما إذا كان الموقع ضمن نطاق معين
  bool isLocationWithinRange(osm.LatLng userLocation, osm.LatLng serviceLocation, double rangeInKm) {
    final distance = calculateDistance(userLocation, serviceLocation);
    return distance <= rangeInKm;
  }

  // الحصول على قائمة المواقع القريبة ضمن نطاق معين
  List<T> getNearbyLocations<T>({
    required osm.LatLng userLocation,
    required List<T> locations,
    required double rangeInKm,
    required osm.LatLng Function(T) getLocationFromItem,
  }) {
    return locations.where((location) {
      final locationLatLng = getLocationFromItem(location);
      return isLocationWithinRange(userLocation, locationLatLng, rangeInKm);
    }).toList();
  }
}

// موقع وهمي للأغراض التجريبية
class MockLocationService extends LocationService {
  @override
  Future<Either<Failure, Position>> getCurrentLocation() async {
    try {
      // موقع وهمي في وسط القاهرة
      return Right(Position(
        latitude: 30.0444,
        longitude: 31.2357,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 50.0,
        heading: 90.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      ));
    } catch (e) {
      return Left(LocationFailure('حدث خطأ أثناء محاكاة الموقع: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> getAddressFromCoordinates(double latitude, double longitude) async {
    // عنوان وهمي
    return const Right('شارع التحرير، وسط البلد، القاهرة، مصر');
  }
} 