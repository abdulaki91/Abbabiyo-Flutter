import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../weather/data/weather_api_repository.dart';
import '../../weather/data/weather_repository.dart';
import '../models/weather_widget_data.dart';
import 'weather_widget_store.dart';

/// Runs in a background isolate when the widget asks for fresh weather (every
/// couple of hours, or when the farmer taps ↻), without opening the app.
/// Registered in `bootstrap()`.
@pragma('vm:entry-point')
Future<void> weatherWidgetBackgroundCallback(Uri? uri) async {
  // Weekday names in Amharic alerts.
  await initializeDateFormatting();
  final config = AppConfig.fromEnvironment();
  final dio = Dio(
    BaseOptions(
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
    ),
  );
  try {
    await refreshWeatherWidget(
      store: const HomeWidgetWeatherStore(),
      weather: OpenMeteoWeatherRepository(
        dio,
        baseUrl: config.openMeteoBaseUrl,
      ),
    );
  } on Object catch (error) {
    // Offline or Open-Meteo down: the widget keeps its data and shows it as
    // out of date once it is too old.
    debugPrint('Home widget: background refresh failed: $error');
  } finally {
    dio.close();
  }
}

/// Fetches the saved farm's forecast and saves it for the widget. Does
/// nothing when the widget has no farm, or when the farmer signed out or
/// changed farm while the forecast was loading.
Future<void> refreshWeatherWidget({
  required WeatherWidgetStore store,
  required WeatherRepository weather,
  DateTime Function() clock = DateTime.now,
}) async {
  final config = await store.loadRefreshConfig();
  if (config == null) return;
  final forecast = await weather.fetchForecast(
    lat: config.lat,
    lon: config.lon,
    locationName: config.farmName,
  );
  final current = await store.loadRefreshConfig();
  if (current == null || !current.isSameFarm(config)) return;

  final language =
      AppLanguage.tryFromCode(config.languageCode) ?? AppLanguage.english;
  final l10n = lookupAppLocalizations(language.locale);
  await store.save(
    WeatherWidgetData.forecast(
      forecast: forecast,
      refresh: config,
      l10n: l10n,
      formatters: AppFormatters(
        language: language,
        useEthiopianCalendar: config.ethiopianCalendar,
        l10n: l10n,
      ),
      now: clock(),
    ),
  );
}
