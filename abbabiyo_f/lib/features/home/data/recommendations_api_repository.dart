import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import '../models/farm_recommendations.dart';
import 'recommendations_repository.dart';

/// `POST /api/recommendations` (CONTRACT.md §4). Slow: the backend calls
/// Open-Meteo and Gemini on every request.
final class ApiRecommendationsRepository implements RecommendationsRepository {
  ApiRecommendationsRepository(this._client, {required this.timeout});

  final ApiClient _client;
  final Duration timeout;

  @override
  Future<FarmRecommendations> fetch({
    required int farmerId,
    required int farmId,
    required String languageCode,
  }) async {
    final data = await _client.post(
      '/recommendations',
      body: {'farmerId': farmerId, 'farmId': farmId, 'language': languageCode},
      receiveTimeout: timeout,
    );
    return FarmRecommendations.fromJson(asJsonMap(data));
  }
}
