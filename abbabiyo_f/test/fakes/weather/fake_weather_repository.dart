import 'package:abbabiyo_f/features/weather/models/weather_forecast.dart';

import 'weather_test_data.dart';

import 'package:abbabiyo_f/features/weather/data/weather_repository.dart';

/// Deterministic highland weather for tests.
final class FakeWeatherRepository implements WeatherRepository {
  const FakeWeatherRepository();

  @override
  Future<WeatherForecast> fetchForecast({
    required double lat,
    required double lon,
    required String locationName,
  }) async {
    return WeatherTestData.forecast(
      locationName: locationName,
      now: DateTime.now(),
    );
  }
}
