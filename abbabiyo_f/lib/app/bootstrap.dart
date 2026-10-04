import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../core/storage/key_value_store.dart';
import 'app.dart';

/// Initializes platform services, then runs the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    // Hook a crash reporter in here (e.g. Crashlytics/Sentry) when added.
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };

  // Date symbols for `intl` (English and Amharic; Oromo uses built-in names).
  await initializeDateFormatting();
  final keyValueStore = await SharedPreferencesStore.create();

  runApp(
    ProviderScope(
      // Errors surface immediately; screens offer an explicit retry.
      retry: (_, _) => null,
      overrides: [keyValueStoreProvider.overrideWithValue(keyValueStore)],
      child: const AbbAbiyoApp(),
    ),
  );
}
