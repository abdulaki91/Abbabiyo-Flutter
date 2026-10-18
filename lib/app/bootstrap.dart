import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/config/app_info.dart';
import '../core/errors/error_reporter.dart';
import '../core/storage/key_value_store.dart';
import '../features/weather_widget/data/weather_widget_background.dart';
import '../features/weather_widget/data/weather_widget_store.dart';
import 'app.dart';

/// Initializes platform services, then runs the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Until the reporter is ready: print only.
  FlutterError.onError = FlutterError.presentError;
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };

  // Date symbols for `intl` (English and Amharic; Oromo uses built-in names).
  await initializeDateFormatting();
  final keyValueStore = await SharedPreferencesStore.create();
  final appInfo = await _readAppInfo();

  final container = ProviderContainer(
    // Errors surface immediately; screens offer an explicit retry.
    retry: (_, _) => null,
    overrides: [
      keyValueStoreProvider.overrideWithValue(keyValueStore),
      appInfoProvider.overrideWithValue(appInfo),
    ],
  );

  // Unexpected errors go to the backend (see ErrorReporter).
  final reporter = container.read(errorReporterProvider);
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    reporter.reportFlutterError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    reporter.report(error, stack, fatal: true);
    return true;
  };

  runApp(
    UncontrolledProviderScope(container: container, child: const AbbAbiyoApp()),
  );

  // Reports kept from earlier sessions (sent while the app starts).
  unawaited(reporter.flushQueue());
  // Lets the home screen widget fetch the forecast while the app is closed.
  unawaited(
    HomeWidgetWeatherStore.registerBackgroundRefresh(
      weatherWidgetBackgroundCallback,
    ),
  );
}

Future<AppInfo> _readAppInfo() async {
  try {
    return AppInfo.fromPackageInfo(await PackageInfo.fromPlatform());
  } on Object {
    return AppInfo.unknown;
  }
}
