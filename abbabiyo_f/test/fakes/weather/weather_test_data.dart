import 'package:abbabiyo_f/features/weather/models/weather_condition.dart';
import 'package:abbabiyo_f/features/weather/models/weather_forecast.dart';

/// Realistic Kiremt-season weather around Adama (1,600 m).
abstract final class WeatherTestData {
  static const _dailyMax = [
    26.0,
    25.0,
    23.5,
    24.0,
    27.0,
    28.5,
    27.5,
    25.0,
    24.5,
    26.0,
    27.0,
    26.5,
    25.5,
    26.0,
  ];
  static const _dailyMin = [
    15.0,
    14.5,
    14.0,
    13.5,
    15.5,
    16.0,
    15.5,
    14.0,
    13.5,
    14.5,
    15.0,
    15.5,
    14.5,
    14.0,
  ];
  static const _dailyRain = [
    2.4,
    6.8,
    24.5,
    9.1,
    0.0,
    0.0,
    1.2,
    12.6,
    4.0,
    0.0,
    0.0,
    3.3,
    7.5,
    1.0,
  ];
  static const _dailyChance = [
    40.0,
    65.0,
    90.0,
    70.0,
    10.0,
    5.0,
    25.0,
    75.0,
    50.0,
    10.0,
    5.0,
    35.0,
    60.0,
    20.0,
  ];
  static const _dailyCode = [2, 61, 63, 80, 1, 0, 2, 95, 61, 1, 0, 3, 61, 2];

  static WeatherForecast forecast({
    required String locationName,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final hourStart = DateTime(now.year, now.month, now.day, now.hour);
    // Current conditions follow the same daily curve as the hourly forecast,
    // so "now" matches the first hourly slot.
    final temperature = _hourlyTemperature(now.hour);
    return WeatherForecast(
      locationName: locationName,
      timezone: 'Africa/Addis_Ababa',
      fetchedAt: now,
      current: CurrentWeather(
        time: now,
        temperature: temperature,
        apparentTemperature: temperature + 0.5,
        humidity: 58,
        windSpeed: 14.4,
        windDirection: 120,
        precipitation: 0,
        condition: _hourlyCondition(now.hour),
        isDay: now.hour >= 6 && now.hour < 19,
      ),
      hourly: [
        for (var i = 0; i < 24; i++)
          HourlyForecast(
            time: hourStart.add(Duration(hours: i)),
            temperature: _hourlyTemperature(
              hourStart.add(Duration(hours: i)).hour,
            ),
            condition: _hourlyCondition(hourStart.add(Duration(hours: i)).hour),
            precipitationProbability: (i % 6) * 10.0 + 5,
          ),
      ],
      daily: [
        for (var i = 0; i < _dailyMax.length; i++)
          DailyForecast(
            date: today.add(Duration(days: i)),
            condition: WeatherCondition.fromWmo(_dailyCode[i]),
            maxTemperature: _dailyMax[i],
            minTemperature: _dailyMin[i],
            precipitationSum: _dailyRain[i],
            precipitationProbability: _dailyChance[i],
            humidityMean: 55 + (i % 4) * 6,
            windSpeedMax: 18 + (i % 5) * 3.5,
          ),
      ],
    );
  }

  static double _hourlyTemperature(int hour) {
    if (hour < 6) return 15 + hour * 0.2;
    if (hour < 14) return 16 + (hour - 6) * 1.2;
    if (hour < 19) return 25.5 - (hour - 14) * 0.9;
    return 21 - (hour - 19) * 1.0;
  }

  static WeatherCondition _hourlyCondition(int hour) {
    if (hour >= 15 && hour <= 18) return WeatherCondition.rainShowers;
    if (hour >= 10 && hour < 15) return WeatherCondition.partlyCloudy;
    return WeatherCondition.mainlyClear;
  }
}
