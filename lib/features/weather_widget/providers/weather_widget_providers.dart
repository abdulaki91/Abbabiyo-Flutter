import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/providers/auth_providers.dart';
import '../../farms/providers/farms_providers.dart';
import '../../weather/providers/weather_providers.dart';
import '../data/weather_widget_store.dart';
import '../models/weather_widget_data.dart';

/// Replaced with an in-memory fake in tests.
final weatherWidgetStoreProvider = Provider<WeatherWidgetStore>(
  (ref) => const HomeWidgetWeatherStore(),
);

/// Keeps the home screen widget in step with the app: the active farm's
/// forecast while signed in, a sign-in prompt (no farm data) once signed
/// out. Watched by the app root for the whole app lifetime.
final weatherWidgetSyncProvider = Provider<void>((ref) {
  final store = ref.watch(weatherWidgetStoreProvider);
  final language = ref.watch(appLanguageProvider);
  final formatters = ref.watch(formattersProvider);
  final settings = ref.watch(appSettingsProvider);
  final l10n = lookupAppLocalizations(language.locale);
  final signedOut = ref.watch(
    authControllerProvider.select((auth) => auth is Unauthenticated),
  );
  if (signedOut) {
    unawaited(store.save(WeatherWidgetData.signedOut(l10n)));
    return;
  }
  // Still restoring the session: keep whatever the widget shows.
  if (ref.watch(currentUserIdProvider) == null) return;

  ref.listen(selectedFarmWeatherProvider, (_, next) {
    switch (next) {
      case AsyncData(value: null):
        unawaited(store.save(WeatherWidgetData.noFarm(l10n)));
      case AsyncData(value: final forecast?):
        final farm = ref.read(selectedFarmProvider).value;
        if (farm == null) return;
        final data = WeatherWidgetData.forecast(
          forecast: forecast,
          refresh: WidgetRefreshConfig(
            farmName: farm.name,
            lat: farm.lat,
            lon: farm.lon,
            languageCode: language.code,
            ethiopianCalendar: settings.usesEthiopianCalendar,
            showAlerts: settings.weatherAlerts,
          ),
          l10n: l10n,
          formatters: formatters,
          now: DateTime.now(),
        );
        unawaited(store.save(data));
      default:
      // Loading or failed: the widget keeps its last forecast.
    }
  }, fireImmediately: true);
});
