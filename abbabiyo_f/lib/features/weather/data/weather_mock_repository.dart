import '../../../core/utils/mock_delay.dart';
import '../models/weather_forecast.dart';
import 'mock/weather_mock_data.dart';
import 'weather_repository.dart';

/// Deterministic highland weather for demo mode and tests.
final class MockWeatherRepository implements WeatherRepository {
  const MockWeatherRepository();

  @override
  Future<WeatherForecast> fetchForecast({
    required double lat,
    required double lon,
    required String locationName,
  }) async {
    await MockDelay.medium();
    return WeatherMockData.forecast(
      locationName: locationName,
      now: DateTime.now(),
    );
  }
}
