import 'package:flutter/foundation.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../weather/models/weather_alert.dart';
import '../../weather/models/weather_condition.dart';
import '../../weather/models/weather_forecast.dart';

/// Keys of the widget storage, read by FarmWeatherWidgetProvider.kt
/// (android/app/src/main/kotlin/...). Keep both files in sync.
abstract final class WeatherWidgetKeys {
  static const status = 'farmWeather.status';
  static const message = 'farmWeather.message';
  static const staleMessage = 'farmWeather.staleMessage';
  static const updatedTemplate = 'farmWeather.updatedTemplate';
  static const updatedAt = 'farmWeather.updatedAt';
  static const location = 'farmWeather.location';
  static const icon = 'farmWeather.icon';
  static const temperature = 'farmWeather.temperature';
  static const condition = 'farmWeather.condition';
  static const details = 'farmWeather.details';
  static const alertTitle = 'farmWeather.alertTitle';
  static const alertBody = 'farmWeather.alertBody';

  // Read back by the background refresh.
  static const farmName = 'farmWeather.farmName';
  static const farmLat = 'farmWeather.farmLat';
  static const farmLon = 'farmWeather.farmLon';
  static const language = 'farmWeather.language';
  static const ethiopianCalendar = 'farmWeather.ethiopianCalendar';
  static const showAlerts = 'farmWeather.showAlerts';
}

/// What the widget shows besides weather.
enum WeatherWidgetStatus {
  ok('ok'),
  noFarm('noFarm'),
  signedOut('signedOut');

  const WeatherWidgetStatus(this.value);

  /// Stored value (matched in Kotlin).
  final String value;
}

/// What the background refresh needs to fetch and render the forecast
/// without the app: the active farm and the farmer's display settings.
@immutable
final class WidgetRefreshConfig {
  const WidgetRefreshConfig({
    required this.farmName,
    required this.lat,
    required this.lon,
    required this.languageCode,
    required this.ethiopianCalendar,
    required this.showAlerts,
  });

  final String farmName;
  final double lat;
  final double lon;
  final String languageCode;
  final bool ethiopianCalendar;
  final bool showAlerts;

  bool isSameFarm(WidgetRefreshConfig other) =>
      other.lat == lat && other.lon == lon && other.farmName == farmName;
}

/// Everything the home screen widget displays, already localized: the
/// native widget only places these strings.
@immutable
final class WeatherWidgetData {
  const WeatherWidgetData._({
    required this.status,
    required this.staleMessage,
    required this.updatedTemplate,
    this.message,
    this.updatedAt,
    this.location,
    this.icon,
    this.temperature,
    this.condition,
    this.details,
    this.alertTitle,
    this.alertBody,
    this.refresh,
  });

  /// Nobody is signed in: no farm data on the home screen.
  factory WeatherWidgetData.signedOut(AppLocalizations l10n) =>
      WeatherWidgetData._(
        status: WeatherWidgetStatus.signedOut,
        message: l10n.widgetSignedOut,
        staleMessage: l10n.widgetOutOfDate,
        updatedTemplate: l10n.commonUpdatedAt(_timePlaceholder),
      );

  factory WeatherWidgetData.noFarm(AppLocalizations l10n) =>
      WeatherWidgetData._(
        status: WeatherWidgetStatus.noFarm,
        message: l10n.weatherNoFarmTitle,
        staleMessage: l10n.widgetOutOfDate,
        updatedTemplate: l10n.commonUpdatedAt(_timePlaceholder),
      );

  /// Today's weather for the active farm and its first alert (when
  /// [WidgetRefreshConfig.showAlerts]).
  factory WeatherWidgetData.forecast({
    required WeatherForecast forecast,
    required WidgetRefreshConfig refresh,
    required AppLocalizations l10n,
    required AppFormatters formatters,
    required DateTime now,
  }) {
    final current = forecast.current;
    final today = forecast.today;
    final alerts = refresh.showAlerts
        ? detectWeatherAlerts(forecast)
        : const <WeatherAlert>[];
    final alert = alerts.firstOrNull;
    return WeatherWidgetData._(
      status: WeatherWidgetStatus.ok,
      staleMessage: l10n.widgetOutOfDate,
      updatedTemplate: l10n.commonUpdatedAt(_timePlaceholder),
      updatedAt: now,
      location: forecast.locationName,
      icon: weatherEmoji(current.condition, isDay: current.isDay),
      temperature: formatters.temperature(current.temperature),
      condition: current.condition.label(l10n),
      details: [
        if (today != null)
          l10n.weatherHighLow(
            formatters.temperature(today.maxTemperature),
            formatters.temperature(today.minTemperature),
          ),
        if (today?.precipitationProbability case final chance?)
          '${l10n.weatherRainChance} ${formatters.percent(chance)}',
      ].join(' · '),
      alertTitle: switch (alert) {
        null => null,
        _ when alerts.length > 1 =>
          '${alert.title(l10n)} (+${alerts.length - 1})',
        _ => alert.title(l10n),
      },
      alertBody: alert?.body(l10n, formatters, now: now),
      refresh: refresh,
    );
  }

  /// Replaced by the time in Kotlin.
  static const _timePlaceholder = '{time}';

  final WeatherWidgetStatus status;
  final String? message;
  final String staleMessage;

  /// e.g. "Updated: {time}".
  final String updatedTemplate;
  final DateTime? updatedAt;
  final String? location;
  final String? icon;
  final String? temperature;
  final String? condition;
  final String? details;
  final String? alertTitle;
  final String? alertBody;
  final WidgetRefreshConfig? refresh;

  /// Storage entries; null values remove the key.
  Map<String, Object?> toStorage() => {
    WeatherWidgetKeys.status: status.value,
    WeatherWidgetKeys.message: message,
    WeatherWidgetKeys.staleMessage: staleMessage,
    WeatherWidgetKeys.updatedTemplate: updatedTemplate,
    WeatherWidgetKeys.updatedAt: updatedAt?.millisecondsSinceEpoch,
    WeatherWidgetKeys.location: location,
    WeatherWidgetKeys.icon: icon,
    WeatherWidgetKeys.temperature: temperature,
    WeatherWidgetKeys.condition: condition,
    WeatherWidgetKeys.details: details,
    WeatherWidgetKeys.alertTitle: alertTitle,
    WeatherWidgetKeys.alertBody: alertBody,
    WeatherWidgetKeys.farmName: refresh?.farmName,
    // Strings: the plugin stores doubles in a way only Dart reads back.
    WeatherWidgetKeys.farmLat: refresh?.lat.toString(),
    WeatherWidgetKeys.farmLon: refresh?.lon.toString(),
    WeatherWidgetKeys.language: refresh?.languageCode,
    WeatherWidgetKeys.ethiopianCalendar: refresh?.ethiopianCalendar,
    WeatherWidgetKeys.showAlerts: refresh?.showAlerts,
  };
}

/// Weather symbol for the widget (a launcher widget can't use the app's
/// icon font).
String weatherEmoji(WeatherCondition condition, {bool isDay = true}) =>
    switch (condition) {
      WeatherCondition.clear => isDay ? '☀️' : '🌙',
      WeatherCondition.mainlyClear => isDay ? '🌤️' : '🌙',
      WeatherCondition.partlyCloudy => isDay ? '⛅' : '☁️',
      WeatherCondition.overcast => '☁️',
      WeatherCondition.fog => '🌫️',
      WeatherCondition.drizzle || WeatherCondition.rainShowers => '🌦️',
      WeatherCondition.freezingDrizzle ||
      WeatherCondition.rain ||
      WeatherCondition.freezingRain => '🌧️',
      WeatherCondition.snow || WeatherCondition.snowShowers => '🌨️',
      WeatherCondition.thunderstorm ||
      WeatherCondition.thunderstormHail => '⛈️',
      WeatherCondition.unknown => '🌡️',
    };
