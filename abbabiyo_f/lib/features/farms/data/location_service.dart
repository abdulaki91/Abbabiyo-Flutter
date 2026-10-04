import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/mock_delay.dart';
import '../models/farm_location.dart';
import 'mock/farms_mock_data.dart';

/// The device's current position, used to capture farm coordinates.
abstract interface class LocationService {
  /// Throws [ApiException] with `locationServiceDisabled`,
  /// `locationPermissionDenied` or `timeout`.
  Future<GeoPoint> currentPosition();
}

final class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<GeoPoint> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const ApiException(ApiErrorCode.locationServiceDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const ApiException(ApiErrorCode.locationPermissionDenied);
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return (lat: position.latitude, lon: position.longitude);
    } on TimeoutException catch (error) {
      throw ApiException(ApiErrorCode.timeout, cause: error);
    }
  }
}

final class MockLocationService implements LocationService {
  const MockLocationService();

  @override
  Future<GeoPoint> currentPosition() async {
    await MockDelay.medium();
    return FarmsMockData.devicePosition;
  }
}
