import '../models/farm_recommendations.dart';

/// Season-, weather- and location-based farming advice.
abstract interface class RecommendationsRepository {
  Future<FarmRecommendations> fetch({
    required int farmerId,
    required int farmId,
    required String languageCode,
  });
}
