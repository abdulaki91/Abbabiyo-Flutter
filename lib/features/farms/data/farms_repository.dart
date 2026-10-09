import '../models/farm_location.dart';

/// Farm locations of a user. Every write returns the user's refreshed list
/// (newest first), as the backend does.
abstract interface class FarmsRepository {
  Future<List<FarmLocation>> fetchFarms(int userId);

  Future<List<FarmLocation>> addFarm({
    required int userId,
    required String name,
    required double lat,
    required double lon,
  });

  Future<List<FarmLocation>> updateFarm({
    required int userId,
    required int farmId,
    required String name,
    required double lat,
    required double lon,
  });

  Future<List<FarmLocation>> deleteFarm({
    required int userId,
    required int farmId,
  });
}
