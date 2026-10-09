import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import '../models/farm_location.dart';
import 'farms_repository.dart';

/// `/api/farm-locations` (see CONTRACT.md §3). The backend acts on the
/// signed-in user's farms only; the `userId` the app sends must be theirs.
final class ApiFarmsRepository implements FarmsRepository {
  ApiFarmsRepository(this._client);

  final ApiClient _client;

  static List<FarmLocation> _parseList(Object? data) =>
      asJsonMap(data).readObjectList('farmLocations', FarmLocation.fromJson);

  @override
  Future<List<FarmLocation>> fetchFarms(int userId) async =>
      _parseList(await _client.get('/farm-locations/$userId'));

  @override
  Future<List<FarmLocation>> addFarm({
    required int userId,
    required String name,
    required double lat,
    required double lon,
  }) async {
    final data = await _client.post(
      '/farm-locations',
      body: {'userId': userId, 'name': name, 'lat': lat, 'lon': lon},
    );
    return _parseList(data);
  }

  @override
  Future<List<FarmLocation>> updateFarm({
    required int userId,
    required int farmId,
    required String name,
    required double lat,
    required double lon,
  }) async {
    final data = await _client.put(
      '/farm-locations/$farmId',
      body: {'userId': userId, 'name': name, 'lat': lat, 'lon': lon},
    );
    return _parseList(data);
  }

  @override
  Future<List<FarmLocation>> deleteFarm({
    required int userId,
    required int farmId,
  }) async =>
      _parseList(await _client.delete('/farm-locations/$userId/$farmId'));
}
