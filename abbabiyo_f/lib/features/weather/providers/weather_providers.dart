import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../farms/models/farm_location.dart';
import '../../farms/providers/farms_providers.dart';
import '../data/weather_api_repository.dart';
import '../data/weather_mock_repository.dart';
import '../data/weather_repository.dart';
import '../models/weather_alert.dart';
import '../models/weather_forecast.dart';

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.useMockData
      ? const MockWeatherRepository()
      : OpenMeteoWeatherRepository(
          ref.watch(externalDioProvider),
          baseUrl: config.openMeteoBaseUrl,
        );
});

/// How long a forecast is reused before it is fetched again.
const weatherCacheDuration = Duration(minutes: 15);

/// Forecast for a farm, cached for [weatherCacheDuration].
final weatherForecastProvider = FutureProvider.autoDispose
    .family<WeatherForecast, FarmLocation>((ref, farm) async {
      final link = ref.keepAlive();
      final timer = Timer(weatherCacheDuration, link.close);
      ref.onDispose(timer.cancel);
      return ref
          .watch(weatherRepositoryProvider)
          .fetchForecast(lat: farm.lat, lon: farm.lon, locationName: farm.name);
    });

/// Forecast for the active farm, or null when the user has no farm.
/// Used by the home dashboard and weather alerts.
final selectedFarmWeatherProvider =
    FutureProvider.autoDispose<WeatherForecast?>((ref) async {
      final farm = await ref.watch(selectedFarmProvider.future);
      if (farm == null) return null;
      return ref.watch(weatherForecastProvider(farm).future);
    });

/// Alerts for the active farm's next days (empty when there is no farm).
final selectedFarmWeatherAlertsProvider =
    FutureProvider.autoDispose<List<WeatherAlert>>((ref) async {
      final forecast = await ref.watch(selectedFarmWeatherProvider.future);
      return forecast == null ? const [] : detectWeatherAlerts(forecast);
    });
