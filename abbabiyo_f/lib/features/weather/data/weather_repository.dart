import '../models/weather_forecast.dart';

/// Weather for a location.
///
/// The AbbAbiyo backend has no standalone weather endpoint (it only embeds a
/// daily forecast in `POST /api/recommendations`), so the app calls
/// Open-Meteo directly — the same provider the backend uses. Swap the
/// implementation here if a backend weather endpoint is added.
abstract interface class WeatherRepository {
  Future<WeatherForecast> fetchForecast({
    required double lat,
    required double lon,
    required String locationName,
  });
}
