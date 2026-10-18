import 'package:abbabiyo/app/router/app_routes.dart';
import 'package:abbabiyo/core/l10n/l10n.dart';
import 'package:abbabiyo/core/utils/formatters.dart';
import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo/features/weather/data/weather_repository.dart';
import 'package:abbabiyo/features/weather/models/weather_condition.dart';
import 'package:abbabiyo/features/weather/models/weather_forecast.dart';
import 'package:abbabiyo/features/weather_widget/data/weather_widget_background.dart';
import 'package:abbabiyo/features/weather_widget/models/weather_widget_data.dart';
import 'package:abbabiyo/features/weather_widget/providers/weather_widget_providers.dart';
import 'package:abbabiyo/features/weather_widget/widgets/widget_launch_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/auth/auth_test_data.dart';
import '../../fakes/farms/farms_test_data.dart';
import '../../fakes/fake_weather_widget_store.dart';
import '../../fakes/weather/fake_weather_repository.dart';
import '../../helpers/pump_app.dart';

final _now = DateTime(2026, 10, 18, 9, 30);

/// Clear today; 26 mm of rain tomorrow and 34 °C the day after.
WeatherForecast _forecast({String location = 'Maize farm, Adama'}) {
  DailyForecast day(int offset, {double rain = 0, double max = 26}) =>
      DailyForecast(
        date: DateTime(2026, 10, 18 + offset),
        condition: WeatherCondition.clear,
        maxTemperature: max,
        minTemperature: 14,
        precipitationSum: rain,
        precipitationProbability: offset == 0 ? 40 : 80,
      );
  return WeatherForecast(
    locationName: location,
    fetchedAt: _now,
    current: CurrentWeather(
      time: _now,
      temperature: 22.4,
      condition: WeatherCondition.mainlyClear,
    ),
    hourly: const [],
    daily: [day(0), day(1, rain: 26), day(2, max: 34)],
  );
}

const _config = WidgetRefreshConfig(
  farmName: 'Maize farm, Adama',
  lat: 8.5263,
  lon: 39.2583,
  languageCode: 'en',
  ethiopianCalendar: false,
  showAlerts: true,
);

AppFormatters _formatters(AppLocalizations l10n) => AppFormatters(
  language: AppLanguage.english,
  useEthiopianCalendar: false,
  l10n: l10n,
);

/// Lets the fake repositories and session restore finish.
Future<void> _settle() async {
  for (var i = 0; i < 30; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

final class _ChangingFarmWeather implements WeatherRepository {
  _ChangingFarmWeather(this.store);

  final FakeWeatherWidgetStore store;

  @override
  Future<WeatherForecast> fetchForecast({
    required double lat,
    required double lon,
    required String locationName,
  }) async {
    // The farmer signs out while the forecast loads.
    await store.save(WeatherWidgetData.signedOut(enL10n));
    return _forecast();
  }
}

void main() {
  // Alert bodies name the weekday (done by bootstrap() in the app).
  setUpAll(initializeDateFormatting);

  group('WeatherWidgetData', () {
    test('shows today and the first alert, counting the others', () {
      final data = WeatherWidgetData.forecast(
        forecast: _forecast(),
        refresh: _config,
        l10n: enL10n,
        formatters: _formatters(enL10n),
        now: _now,
      );
      expect(data.status, WeatherWidgetStatus.ok);
      expect(data.location, 'Maize farm, Adama');
      expect(data.temperature, '22°');
      expect(data.icon, '🌤️');
      expect(data.condition, enL10n.weatherMainlyClear);
      expect(
        data.details,
        '${enL10n.weatherHighLow('26°', '14°')} · '
        '${enL10n.weatherRainChance} 40%',
      );
      expect(data.alertTitle, '${enL10n.weatherAlertHeavyRainTitle} (+1)');
      expect(
        data.alertBody,
        enL10n.weatherAlertHeavyRainBody(
          '26',
          enL10n.timeTomorrow,
          'Maize farm, Adama',
        ),
      );
      expect(data.updatedTemplate, enL10n.commonUpdatedAt('{time}'));
    });

    test('leaves alerts out when the farmer turned them off', () {
      final data = WeatherWidgetData.forecast(
        forecast: _forecast(),
        refresh: const WidgetRefreshConfig(
          farmName: 'Maize farm, Adama',
          lat: 8.5263,
          lon: 39.2583,
          languageCode: 'en',
          ethiopianCalendar: false,
          showAlerts: false,
        ),
        l10n: enL10n,
        formatters: _formatters(enL10n),
        now: _now,
      );
      expect(data.alertTitle, isNull);
      expect(data.alertBody, isNull);
    });

    test('stores the farm for the background refresh', () {
      final storage = WeatherWidgetData.forecast(
        forecast: _forecast(),
        refresh: _config,
        l10n: enL10n,
        formatters: _formatters(enL10n),
        now: _now,
      ).toStorage();
      expect(storage[WeatherWidgetKeys.status], 'ok');
      expect(storage[WeatherWidgetKeys.updatedAt], _now.millisecondsSinceEpoch);
      expect(storage[WeatherWidgetKeys.farmLat], '8.5263');
      expect(storage[WeatherWidgetKeys.farmLon], '39.2583');
      expect(storage[WeatherWidgetKeys.language], 'en');
    });

    test('signed out: a prompt and no farm data', () {
      final storage = WeatherWidgetData.signedOut(enL10n).toStorage();
      expect(storage[WeatherWidgetKeys.status], 'signedOut');
      expect(storage[WeatherWidgetKeys.message], enL10n.widgetSignedOut);
      for (final key in [
        WeatherWidgetKeys.location,
        WeatherWidgetKeys.farmName,
        WeatherWidgetKeys.farmLat,
        WeatherWidgetKeys.farmLon,
        WeatherWidgetKeys.alertBody,
      ]) {
        expect(storage.containsKey(key), isTrue);
        expect(storage[key], isNull, reason: key);
      }
    });

    test('has a symbol for every condition, day and night', () {
      expect(weatherEmoji(WeatherCondition.clear, isDay: false), '🌙');
      for (final condition in WeatherCondition.values) {
        expect(weatherEmoji(condition), isNotEmpty);
      }
    });
  });

  group('refreshWeatherWidget', () {
    test('fetches the saved farm in the saved language', () async {
      final store = FakeWeatherWidgetStore();
      await store.save(
        WeatherWidgetData.forecast(
          forecast: _forecast(),
          refresh: const WidgetRefreshConfig(
            farmName: 'Maize farm, Adama',
            lat: 8.5263,
            lon: 39.2583,
            languageCode: 'om',
            ethiopianCalendar: true,
            showAlerts: true,
          ),
          l10n: enL10n,
          formatters: _formatters(enL10n),
          now: _now,
        ),
      );
      final later = _now.add(const Duration(hours: 2));

      await refreshWeatherWidget(
        store: store,
        weather: const FakeWeatherRepository(),
        clock: () => later,
      );

      final om = lookupAppLocalizations(const Locale('om'));
      final refreshed = store.last!;
      expect(store.saved, hasLength(2));
      expect(refreshed.updatedAt, later);
      expect(refreshed.location, 'Maize farm, Adama');
      expect(refreshed.updatedTemplate, om.commonUpdatedAt('{time}'));
      expect(refreshed.refresh!.languageCode, 'om');
    });

    test('does nothing without a farm', () async {
      final store = FakeWeatherWidgetStore();
      await store.save(WeatherWidgetData.noFarm(enL10n));
      await refreshWeatherWidget(
        store: store,
        weather: const FakeWeatherRepository(),
      );
      expect(store.saved, hasLength(1));
    });

    test('drops the forecast when the farmer signed out meanwhile', () async {
      final store = FakeWeatherWidgetStore();
      await store.save(
        WeatherWidgetData.forecast(
          forecast: _forecast(),
          refresh: _config,
          l10n: enL10n,
          formatters: _formatters(enL10n),
          now: _now,
        ),
      );
      await refreshWeatherWidget(
        store: store,
        weather: _ChangingFarmWeather(store),
      );
      expect(store.last!.status, WeatherWidgetStatus.signedOut);
      expect(store.values[WeatherWidgetKeys.farmLat], isNull);
    });
  });

  test('sync: signed out, then the active farm, then signed out', () async {
    final store = FakeWeatherWidgetStore();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: baseOverrides(
        repositories: fakeRepositoryOverrides(weatherWidget: store),
      ),
    );
    addTearDown(container.dispose);
    container.listen(weatherWidgetSyncProvider, (_, _) {});

    await _settle();
    expect(store.last!.status, WeatherWidgetStatus.signedOut);

    await container
        .read(authControllerProvider.notifier)
        .login(
          phoneNumber: AuthTestData.demoPhone,
          password: AuthTestData.demoPassword,
        );
    await _settle();
    final active = store.last!;
    expect(active.status, WeatherWidgetStatus.ok);
    // The newest farm is active by default.
    final farm = FarmsTestData.farms.first;
    expect(active.location, farm.name);
    expect(active.refresh!.lat, farm.lat);

    await container.read(authControllerProvider.notifier).logout();
    await _settle();
    expect(store.last!.status, WeatherWidgetStatus.signedOut);
    expect(store.values[WeatherWidgetKeys.farmName], isNull);
  });

  group('WidgetLaunchHandler', () {
    Future<void> pumpShell(
      WidgetTester tester,
      FakeWeatherWidgetStore store,
    ) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const WidgetLaunchHandler(child: Text('dashboard')),
          ),
          GoRoute(
            path: AppRoutes.weather,
            builder: (_, _) => const Text('weather screen'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            repositories: fakeRepositoryOverrides(weatherWidget: store),
          ),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Runs first: the start-up link is handled once per app run.
    testWidgets('opens the weather screen when started from the widget', (
      tester,
    ) async {
      await pumpShell(
        tester,
        FakeWeatherWidgetStore(initialLaunch: Uri.parse('abbabiyo://weather')),
      );
      expect(find.text('weather screen'), findsOneWidget);
    });

    testWidgets('opens the weather screen on a tap, ignores other links', (
      tester,
    ) async {
      final store = FakeWeatherWidgetStore();
      await pumpShell(tester, store);
      expect(find.text('dashboard'), findsOneWidget);

      store.tap(Uri.parse('abbabiyo://widget/refresh'));
      await tester.pumpAndSettle();
      expect(find.text('weather screen'), findsNothing);

      store.tap(Uri.parse('abbabiyo://weather'));
      await tester.pumpAndSettle();
      expect(find.text('weather screen'), findsOneWidget);
    });
  });
}
