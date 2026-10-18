import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../models/weather_widget_data.dart';

/// Storage shared with the native home screen widget, and the widget's
/// launch events.
abstract interface class WeatherWidgetStore {
  /// Saves [data] and redraws the widget.
  Future<void> save(WeatherWidgetData data);

  /// The farm and settings saved by the app; null when the widget has no
  /// farm to show (signed out, no farm yet).
  Future<WidgetRefreshConfig?> loadRefreshConfig();

  /// The widget link the app was started from, if any.
  Future<Uri?> initialLaunchUri();

  /// Taps on the widget while the app is running.
  Stream<Uri?> get launches;
}

/// The Android widget (FarmWeatherWidgetProvider.kt) through the
/// home_widget plugin. There is no iOS widget yet (it needs a WidgetKit
/// extension built in Xcode), so other platforms do nothing.
final class HomeWidgetWeatherStore implements WeatherWidgetStore {
  const HomeWidgetWeatherStore();

  /// Fully qualified: the Kotlin package differs from the application id.
  static const _provider = 'com.abdulaki.abbabiyo.FarmWeatherWidgetProvider';

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Lets the widget refresh the forecast in the background (see
  /// weather_widget_background.dart). Called once at start-up.
  static Future<void> registerBackgroundRefresh(
    Future<void> Function(Uri?) callback,
  ) async {
    if (!isSupported) return;
    try {
      await HomeWidget.registerInteractivityCallback(callback);
    } on PlatformException catch (error) {
      debugPrint('Home widget: background refresh unavailable: $error');
    }
  }

  @override
  Future<void> save(WeatherWidgetData data) async {
    if (!isSupported) return;
    try {
      for (final MapEntry(:key, :value) in data.toStorage().entries) {
        // No files are stored, so skip the plugin's file clean-up lookup.
        await HomeWidget.saveWidgetData<Object>(key, value, deleteFile: false);
      }
      await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
    } on PlatformException catch (error) {
      // The widget is a convenience: never fail the app because of it.
      debugPrint('Home widget: could not save: $error');
    }
  }

  @override
  Future<WidgetRefreshConfig?> loadRefreshConfig() async {
    if (!isSupported) return null;
    Future<T?> read<T>(String key) => HomeWidget.getWidgetData<T>(key);
    final status = await read<String>(WeatherWidgetKeys.status);
    final name = await read<String>(WeatherWidgetKeys.farmName);
    final lat = double.tryParse(
      await read<String>(WeatherWidgetKeys.farmLat) ?? '',
    );
    final lon = double.tryParse(
      await read<String>(WeatherWidgetKeys.farmLon) ?? '',
    );
    if (status != WeatherWidgetStatus.ok.value ||
        name == null ||
        lat == null ||
        lon == null) {
      return null;
    }
    return WidgetRefreshConfig(
      farmName: name,
      lat: lat,
      lon: lon,
      languageCode: await read<String>(WeatherWidgetKeys.language) ?? 'en',
      ethiopianCalendar:
          await read<bool>(WeatherWidgetKeys.ethiopianCalendar) ?? false,
      showAlerts: await read<bool>(WeatherWidgetKeys.showAlerts) ?? true,
    );
  }

  @override
  Future<Uri?> initialLaunchUri() async {
    if (!isSupported) return null;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on PlatformException {
      return null;
    }
  }

  @override
  Stream<Uri?> get launches =>
      isSupported ? HomeWidget.widgetClicked : const Stream.empty();
}
