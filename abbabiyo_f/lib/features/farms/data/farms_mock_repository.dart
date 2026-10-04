import '../../../core/network/api_exception.dart';
import '../../../core/utils/mock_delay.dart';
import '../models/farm_location.dart';
import 'farms_repository.dart';
import 'mock/farms_mock_data.dart';

/// In-memory farms for demo mode and tests.
final class MockFarmsRepository implements FarmsRepository {
  MockFarmsRepository([List<FarmLocation>? seed])
    : _farms = [...(seed ?? FarmsMockData.farms)];

  final List<FarmLocation> _farms;
  var _nextId = 100;

  List<FarmLocation> get _sorted => [..._farms]
    ..sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );

  @override
  Future<List<FarmLocation>> fetchFarms(int userId) async {
    await MockDelay.short();
    return _sorted;
  }

  @override
  Future<List<FarmLocation>> addFarm({
    required int userId,
    required String name,
    required double lat,
    required double lon,
  }) async {
    await MockDelay.short();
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
    await MockDelay.short();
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
    await MockDelay.short();
    _farms.removeWhere((f) => f.id == farmId);
    return _sorted;
  }
}
