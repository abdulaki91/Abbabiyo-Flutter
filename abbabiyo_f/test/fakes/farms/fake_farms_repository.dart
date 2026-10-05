import 'package:abbabiyo_f/core/network/api_exception.dart';

import 'package:abbabiyo_f/features/farms/models/farm_location.dart';
import 'package:abbabiyo_f/features/farms/data/farms_repository.dart';
import 'package:abbabiyo_f/features/farms/data/location_service.dart';

import 'farms_test_data.dart';

/// In-memory farms for tests.
final class FakeFarmsRepository implements FarmsRepository {
  FakeFarmsRepository([List<FarmLocation>? seed])
    : _farms = [...(seed ?? FarmsTestData.farms)];

  final List<FarmLocation> _farms;
  var _nextId = 100;

  List<FarmLocation> get _sorted => [..._farms]
    ..sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );

  @override
  Future<List<FarmLocation>> fetchFarms(int userId) async {
    return _sorted;
  }

  @override
  Future<List<FarmLocation>> addFarm({
    required int userId,
    required String name,
    required double lat,
    required double lon,
  }) async {
    final now = DateTime.now();
    _farms.add(
      FarmLocation(
        id: _nextId++,
        userId: userId,
        name: name,
        lat: lat,
        lon: lon,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return _sorted;
  }

  @override
  Future<List<FarmLocation>> updateFarm({
    required int userId,
    required int farmId,
    required String name,
    required double lat,
    required double lon,
  }) async {
    final index = _farms.indexWhere((f) => f.id == farmId);
    if (index == -1) {
      throw const ApiException(ApiErrorCode.notFound);
    }
    final old = _farms[index];
    _farms[index] = FarmLocation(
      id: farmId,
      userId: userId,
      name: name,
      lat: lat,
      lon: lon,
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    return _sorted;
  }

  @override
  Future<List<FarmLocation>> deleteFarm({
    required int userId,
    required int farmId,
  }) async {
    _farms.removeWhere((f) => f.id == farmId);
    return _sorted;
  }
}

/// Always reports [FarmsTestData.devicePosition].
final class FakeLocationService implements LocationService {
  const FakeLocationService();

  @override
  Future<GeoPoint> currentPosition() async => FarmsTestData.devicePosition;
}
