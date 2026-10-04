import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';
import 'weather_condition.dart';

@immutable
final class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.condition,
    this.apparentTemperature,
    this.humidity,
    this.windSpeed,
    this.windDirection,
    this.precipitation,
    this.isDay = true,
  });

  final DateTime time;
  final double temperature;
  final double? apparentTemperature;

  /// Relative humidity, %.
  final double? humidity;

  /// km/h.
  final double? windSpeed;

  /// Degrees the wind comes from (0 = north).
  final double? windDirection;

  /// mm in the current interval.
  final double? precipitation;
  final WeatherCondition condition;
  final bool isDay;
}

@immutable
final class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.condition,
    this.precipitationProbability,
  });

  final DateTime time;
  final double temperature;
  final WeatherCondition condition;
  final double? precipitationProbability;
}

@immutable
final class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.condition,
    required this.maxTemperature,
    required this.minTemperature,
    this.precipitationSum,
    this.precipitationProbability,
    this.humidityMean,
    this.windSpeedMax,
  });

  final DateTime date;
  final WeatherCondition condition;
  final double maxTemperature;
  final double minTemperature;

  /// mm over the day.
  final double? precipitationSum;
  final double? precipitationProbability;
  final double? humidityMean;

  /// km/h.
  final double? windSpeedMax;
}

/// Current conditions plus hourly and daily forecasts for one location.
@immutable
final class WeatherForecast {
  const WeatherForecast({
    required this.locationName,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    this.timezone,
  });

  /// Parses an Open-Meteo `/forecast` response (CONTRACT.md §5).
  factory WeatherForecast.fromOpenMeteo(
    JsonMap json, {
    required String locationName,
    DateTime? fetchedAt,
  }) {
    final current = json.readMapOrNull('current') ?? const {};
    final hourly = json.readMapOrNull('hourly') ?? const {};
    final daily = json.readMapOrNull('daily') ?? const {};

    final hourlyTimes = hourly.readStringList('time');
    final hourlyTemps = hourly.readNullableDoubleList('temperature_2m');
    final hourlyRain = hourly.readNullableDoubleList(
      'precipitation_probability',
    );
    final hourlyCodes = hourly.readNullableDoubleList('weather_code');

    final dailyTimes = daily.readStringList('time');
    final dailyCodes = daily.readNullableDoubleList('weather_code');
    final dailyMax = daily.readNullableDoubleList('temperature_2m_max');
    final dailyMin = daily.readNullableDoubleList('temperature_2m_min');
    final dailyRain = daily.readNullableDoubleList('precipitation_sum');
    final dailyRainChance = daily.readNullableDoubleList(
      'precipitation_probability_max',
    );
    final dailyHumidity = daily.readNullableDoubleList(
      'relative_humidity_2m_mean',
    );
    final dailyWind = daily.readNullableDoubleList('wind_speed_10m_max');

    T? at<T>(List<T?> list, int i) => i < list.length ? list[i] : null;

    return WeatherForecast(
      locationName: locationName,
      timezone: json.readStringOrNull('timezone'),
      fetchedAt: fetchedAt ?? DateTime.now(),
      current: CurrentWeather(
        time: current.readDateTimeOrNull('time') ?? DateTime.now(),
        temperature: current.readDouble('temperature_2m'),
        apparentTemperature: current.readDoubleOrNull('apparent_temperature'),
        humidity: current.readDoubleOrNull('relative_humidity_2m'),
        windSpeed: current.readDoubleOrNull('wind_speed_10m'),
        windDirection: current.readDoubleOrNull('wind_direction_10m'),
        precipitation: current.readDoubleOrNull('precipitation'),
        condition: WeatherCondition.fromWmo(
          current.readIntOrNull('weather_code'),
        ),
        isDay: current.readIntOrNull('is_day') != 0,
      ),
      hourly: [
        for (var i = 0; i < hourlyTimes.length; i++)
          if (DateTime.tryParse(hourlyTimes[i]) case final time?)
            if (at(hourlyTemps, i) case final temperature?)
              HourlyForecast(
                time: time,
                temperature: temperature,
                condition: WeatherCondition.fromWmo(
                  at(hourlyCodes, i)?.toInt(),
                ),
                precipitationProbability: at(hourlyRain, i),
              ),
      ],
      daily: [
        for (var i = 0; i < dailyTimes.length; i++)
          if (DateTime.tryParse(dailyTimes[i]) case final date?)
            if ((at(dailyMax, i), at(dailyMin, i)) case (
              final max?,
              final min?,
            ))
              DailyForecast(
                date: date,
                condition: WeatherCondition.fromWmo(at(dailyCodes, i)?.toInt()),
                maxTemperature: max,
                minTemperature: min,
                precipitationSum: at(dailyRain, i),
                precipitationProbability: at(dailyRainChance, i),
                humidityMean: at(dailyHumidity, i),
                windSpeedMax: at(dailyWind, i),
              ),
      ],
    );
  }

  final String locationName;
  final String? timezone;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime fetchedAt;

  DailyForecast? get today => daily.isEmpty ? null : daily.first;
}
