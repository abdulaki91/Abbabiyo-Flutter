import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/weather/data/mock/weather_mock_data.dart';
import 'package:abbabiyo_f/features/weather/models/weather_alert.dart';
import 'package:abbabiyo_f/features/weather/models/weather_condition.dart';
import 'package:abbabiyo_f/features/weather/models/weather_forecast.dart';
import 'package:abbabiyo_f/features/weather/screens/weather_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// Shape captured from a live Open-Meteo response (CONTRACT.md §5).
const _openMeteo = {
  'timezone': 'Africa/Addis_Ababa',
  'current': {
    'time': '2026-10-04T17:00',
    'temperature_2m': 26.6,
    'relative_humidity_2m': 30,
    'apparent_temperature': 22.5,
    'precipitation': 0.0,
    'weather_code': 1,
    'wind_speed_10m': 24.0,
    'wind_direction_10m': 76,
    'is_day': 1,
  },
  'hourly': {
    'time': ['2026-10-04T17:00', '2026-10-04T18:00'],
    'temperature_2m': [26.6, 25.2],
    'precipitation_probability': [1, 0],
    'weather_code': [1, 1],
  },
  'daily': {
    'time': ['2026-10-04', '2026-10-05', '2026-10-06'],
    'weather_code': [2, 63, 3],
    'temperature_2m_max': [28.0, 27.9, 33.4],
    'temperature_2m_min': [17.1, 17.7, null],
    'precipitation_sum': [0.0, 26.0, 0.0],
    'precipitation_probability_max': [2, 80, 8],
    'relative_humidity_2m_mean': [43, 45, 44],
    'wind_speed_10m_max': [26.7, 25.1, 23.5],
  },
};

void main() {
  test('parses the Open-Meteo response, skipping incomplete days', () {
    final forecast = WeatherForecast.fromOpenMeteo(
      _openMeteo,
      locationName: 'Adama',
    );
    expect(forecast.current.temperature, 26.6);
    expect(forecast.current.condition, WeatherCondition.mainlyClear);
    expect(forecast.current.isDay, isTrue);
    expect(forecast.hourly, hasLength(2));
    // The third day has a null minimum temperature.
    expect(forecast.daily, hasLength(2));
    expect(forecast.daily[1].precipitationSum, 26.0);
  });

  test('maps WMO codes', () {
    expect(WeatherCondition.fromWmo(0), WeatherCondition.clear);
    expect(WeatherCondition.fromWmo(63), WeatherCondition.rain);
    expect(WeatherCondition.fromWmo(99), WeatherCondition.thunderstormHail);
    expect(WeatherCondition.fromWmo(null), WeatherCondition.unknown);
  });

  test('detects heavy rain, heat and wind in the next days', () {
    final forecast = WeatherForecast(
      locationName: 'Adama',
      fetchedAt: DateTime(2026, 10, 4),
      current: CurrentWeather(
        time: DateTime(2026, 10, 4),
        temperature: 20,
        condition: WeatherCondition.clear,
      ),
      hourly: const [],
      daily: [
        DailyForecast(
          date: DateTime(2026, 10, 4),
          condition: WeatherCondition.rain,
          maxTemperature: 25,
          minTemperature: 12,
          precipitationSum: 31,
          windSpeedMax: 45,
        ),
        DailyForecast(
          date: DateTime(2026, 10, 5),
          condition: WeatherCondition.clear,
          maxTemperature: 34,
          minTemperature: 15,
        ),
        DailyForecast(
          date: DateTime(2026, 10, 6),
          condition: WeatherCondition.clear,
          maxTemperature: 26,
          minTemperature: 12,
        ),
        // Beyond the 3-day look-ahead: ignored.
        for (var i = 7; i < 10; i++)
          DailyForecast(
            date: DateTime(2026, 10, i),
            condition: WeatherCondition.clear,
            maxTemperature: 25,
            minTemperature: 0,
          ),
      ],
    );
    final types = detectWeatherAlerts(forecast).map((a) => a.type).toSet();
    expect(types, {
      WeatherAlertType.heavyRain,
      WeatherAlertType.strongWind,
      WeatherAlertType.heat,
    });
  });

  test('mock forecast has 14 days and 24 hours', () {
    final forecast = WeatherMockData.forecast(
      locationName: 'Adama',
      now: DateTime(2026, 10, 4, 9),
    );
    expect(forecast.daily, hasLength(14));
    expect(forecast.hourly, hasLength(24));
  });

  testWidgets('weather screen shows the active farm forecast', (tester) async {
    await pumpApp(
      tester,
      const WeatherScreen(),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();

    // The mock repository's farms; the newest is active by default.
    expect(find.text('Teff field, Bishoftu'), findsWidgets);
    expect(find.text(enL10n.weatherNext24Hours), findsOneWidget);
    final current = WeatherMockData.forecast(
      locationName: 'Teff field, Bishoftu',
      now: DateTime.now(),
    ).current;
    expect(find.text('${current.temperature.round()}°'), findsWidgets);
  });
}
