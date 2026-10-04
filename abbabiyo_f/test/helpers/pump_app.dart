import 'package:abbabiyo_f/core/config/app_config.dart';
import 'package:abbabiyo_f/core/l10n/fallback_localizations.dart';
import 'package:abbabiyo_f/core/l10n/l10n.dart';
import 'package:abbabiyo_f/core/storage/key_value_store.dart';
import 'package:abbabiyo_f/core/storage/session_store.dart';
import 'package:abbabiyo_f/core/theme/app_theme.dart';
import 'package:abbabiyo_f/core/utils/mock_delay.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Configuration used by tests: mock repositories, fake base URL.
const testConfig = AppConfig(
  apiBaseUrl: 'https://api.test',
  useMockData: true,
  diseaseDetectorUrl: 'https://detector.test/predict',
  openMeteoBaseUrl: 'https://weather.test/v1',
);

/// Base overrides for any test that builds providers: in-memory storage,
/// mock data, the given language.
List<Override> baseOverrides({
  AppLanguage language = AppLanguage.english,
  Map<String, Object>? storage,
  SessionStore? sessionStore,
  AppConfig config = testConfig,
  bool onboardingCompleted = true,
  KeyValueStore? keyValueStore,
}) {
  MockDelay.enabled = false;
  return [
    appConfigProvider.overrideWithValue(config),
    keyValueStoreProvider.overrideWithValue(
      keyValueStore ??
          InMemoryKeyValueStore({
            StorageKeys.language: language.code,
            StorageKeys.onboardingCompleted: onboardingCompleted,
            ...?storage,
          }),
    ),
    sessionStoreProvider.overrideWithValue(
      sessionStore ?? InMemorySessionStore(),
    ),
  ];
}

/// Pumps [child] inside a MaterialApp with the app's theme and
/// localizations, and a ProviderScope with [baseOverrides] + [overrides].
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  AppLanguage language = AppLanguage.english,
  ThemeMode themeMode = ThemeMode.light,
  Map<String, Object>? storage,
  KeyValueStore? keyValueStore,
  AppConfig config = testConfig,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        ...baseOverrides(
          language: language,
          storage: storage,
          keyValueStore: keyValueStore,
          config: config,
        ),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        locale: language.locale,
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: child,
      ),
    ),
  );
}

/// English strings for assertions.
AppLocalizations get enL10n => lookupAppLocalizations(const Locale('en'));
