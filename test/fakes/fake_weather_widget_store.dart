import 'dart:async';

import 'package:abbabiyo/features/weather_widget/data/weather_widget_store.dart';
import 'package:abbabiyo/features/weather_widget/models/weather_widget_data.dart';

/// In-memory widget storage, read back like the plugin does.
final class FakeWeatherWidgetStore implements WeatherWidgetStore {
  FakeWeatherWidgetStore({this.initialLaunch});

  final Map<String, Object> values = {};
  final List<WeatherWidgetData> saved = [];
  final Uri? initialLaunch;
  final _launches = StreamController<Uri?>.broadcast();

  WeatherWidgetData? get last => saved.lastOrNull;

  /// A tap on the widget while the app runs.
  void tap(Uri uri) => _launches.add(uri);

  @override
  Future<void> save(WeatherWidgetData data) async {
    saved.add(data);
    for (final MapEntry(:key, :value) in data.toStorage().entries) {
      if (value == null) {
        values.remove(key);
      } else {
        values[key] = value;
      }
    }
  }

  @override
  Future<WidgetRefreshConfig?> loadRefreshConfig() async {
    final lat = double.tryParse('${values[WeatherWidgetKeys.farmLat]}');
    final lon = double.tryParse('${values[WeatherWidgetKeys.farmLon]}');
    final name = values[WeatherWidgetKeys.farmName] as String?;
    if (values[WeatherWidgetKeys.status] != WeatherWidgetStatus.ok.value ||
        name == null ||
        lat == null ||
        lon == null) {
      return null;
    }
    return WidgetRefreshConfig(
      farmName: name,
      lat: lat,
      lon: lon,
      languageCode: values[WeatherWidgetKeys.language] as String? ?? 'en',
      ethiopianCalendar:
          values[WeatherWidgetKeys.ethiopianCalendar] as bool? ?? false,
      showAlerts: values[WeatherWidgetKeys.showAlerts] as bool? ?? true,
    );
  }

  @override
  Future<Uri?> initialLaunchUri() async => initialLaunch;

  @override
  Stream<Uri?> get launches => _launches.stream;
}
