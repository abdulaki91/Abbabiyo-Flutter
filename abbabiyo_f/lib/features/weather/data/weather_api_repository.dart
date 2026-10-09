import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';
import '../models/weather_forecast.dart';
import 'weather_repository.dart';

/// Open-Meteo forecast API (keyless). See CONTRACT.md §5.
final class OpenMeteoWeatherRepository implements WeatherRepository {
  OpenMeteoWeatherRepository(this._dio, {required this.baseUrl});

  final Dio _dio;
  final String baseUrl;

  static const _current =
      'temperature_2m,relative_humidity_2m,apparent_temperature,'
      'precipitation,weather_code,wind_speed_10m,wind_direction_10m,is_day';
  static const _hourly =
      'temperature_2m,precipitation_probability,weather_code';
  static const _daily =
      'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,'
      'precipitation_probability_max,relative_humidity_2m_mean,'
      'wind_speed_10m_max';

  @override
  Future<WeatherForecast> fetchForecast({
    required double lat,
    required double lon,
    required String locationName,
  }) async {
    final Response<Object?> response;
    try {
      // Open-Meteo occasionally answers 503 for a moment.
      response = await withRetries(
        () => _dio.get<Object?>(
          '$baseUrl/forecast',
          queryParameters: {
            'latitude': lat,
            'longitude': lon,
            'current': _current,
            'hourly': _hourly,
            'daily': _daily,
            'timezone': 'auto',
            'forecast_days': 14,
            'forecast_hours': 24,
          },
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final status = response.statusCode ?? 0;
    final body = response.data;
    if (status < 200 || status >= 300 || body is! Map) {
      throw ApiException(
        status == 400 ? ApiErrorCode.validation : ApiErrorCode.server,
        statusCode: status,
        message: 'Open-Meteo request failed',
      );
    }
    return WeatherForecast.fromOpenMeteo(
      asJsonMap(body),
      locationName: locationName,
    );
  }
}
