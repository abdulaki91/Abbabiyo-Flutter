import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import 'weather_forecast.dart';

enum WeatherAlertType { heavyRain, heat, frost, strongWind }

/// A notable weather event for a farm in the next few days.
@immutable
final class WeatherAlert {
  const WeatherAlert({
    required this.type,
    required this.date,
    required this.value,
    required this.locationName,
  });

  final WeatherAlertType type;
  final DateTime date;

  /// mm for rain, °C for heat/frost, km/h for wind.
  final double value;
  final String locationName;

  /// Stable id used to avoid duplicate notifications.
  String get id =>
      'weather-${type.name}-${date.year}-${date.month}-${date.day}-'
      '${locationName.trim().toLowerCase()}';

  IconData get icon => switch (type) {
    WeatherAlertType.heavyRain => Icons.water_drop_rounded,
    WeatherAlertType.heat => Icons.thermostat_rounded,
    WeatherAlertType.frost => Icons.ac_unit_rounded,
    WeatherAlertType.strongWind => Icons.air_rounded,
  };

  String title(AppLocalizations l10n) => switch (type) {
    WeatherAlertType.heavyRain => l10n.weatherAlertHeavyRainTitle,
    WeatherAlertType.heat => l10n.weatherAlertHeatTitle,
    WeatherAlertType.frost => l10n.weatherAlertFrostTitle,
    WeatherAlertType.strongWind => l10n.weatherAlertWindTitle,
  };

  String body(
    AppLocalizations l10n,
    AppFormatters formatters, {
    DateTime? now,
  }) {
    final day = _dayLabel(l10n, formatters, now ?? DateTime.now());
    return switch (type) {
      WeatherAlertType.heavyRain => l10n.weatherAlertHeavyRainBody(
        value.toStringAsFixed(0),
        day,
        locationName,
      ),
      WeatherAlertType.heat => l10n.weatherAlertHeatBody(
        formatters.temperature(value),
        day,
        locationName,
      ),
      WeatherAlertType.frost => l10n.weatherAlertFrostBody(
        formatters.temperature(value),
        day,
        locationName,
      ),
      WeatherAlertType.strongWind => l10n.weatherAlertWindBody(
        value.toStringAsFixed(0),
        day,
        locationName,
      ),
    };
  }

  String _dayLabel(
    AppLocalizations l10n,
    AppFormatters formatters,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final days = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(today).inDays;
    if (days <= 0) return l10n.timeToday;
    if (days == 1) return l10n.timeTomorrow;
    return formatters.weekday(date);
  }
}

/// Alert thresholds, tuned for Ethiopian highland farming.
abstract final class WeatherAlertThresholds {
  static const heavyRainMm = 20.0;
  static const heatCelsius = 32.0;
  static const frostCelsius = 2.0;
  static const strongWindKmh = 40.0;
  static const lookAheadDays = 3;
}

/// Finds rain, heat, frost and wind alerts in the next few days (at most one
/// alert per type: the first day it occurs).
List<WeatherAlert> detectWeatherAlerts(WeatherForecast forecast) {
  final alerts = <WeatherAlertType, WeatherAlert>{};
  void add(WeatherAlertType type, DateTime date, double value) =>
      alerts.putIfAbsent(
        type,
        () => WeatherAlert(
          type: type,
          date: date,
          value: value,
          locationName: forecast.locationName,
        ),
      );

  for (final day in forecast.daily.take(WeatherAlertThresholds.lookAheadDays)) {
    final rain = day.precipitationSum;
    if (rain != null && rain >= WeatherAlertThresholds.heavyRainMm) {
      add(WeatherAlertType.heavyRain, day.date, rain);
    }
    if (day.maxTemperature >= WeatherAlertThresholds.heatCelsius) {
      add(WeatherAlertType.heat, day.date, day.maxTemperature);
    }
    if (day.minTemperature <= WeatherAlertThresholds.frostCelsius) {
      add(WeatherAlertType.frost, day.date, day.minTemperature);
    }
    final wind = day.windSpeedMax;
    if (wind != null && wind >= WeatherAlertThresholds.strongWindKmh) {
      add(WeatherAlertType.strongWind, day.date, wind);
    }
  }
  return alerts.values.toList();
}
