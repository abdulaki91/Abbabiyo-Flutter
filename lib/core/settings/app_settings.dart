import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../l10n/l10n.dart';
import '../storage/key_value_store.dart';

/// Which calendar dates are shown in.
enum CalendarSystem {
  /// Ethiopian calendar for Afaan Oromo and Amharic, Gregorian for English.
  auto,
  ethiopian,
  gregorian,
}

/// User preferences stored on the device (the backend stores none).
@immutable
final class AppSettings {
  const AppSettings({
    required this.language,
    this.themeMode = ThemeMode.system,
    this.calendar = CalendarSystem.auto,
    this.weatherAlerts = true,
    this.onboardingCompleted = false,
  });

  final AppLanguage language;
  final ThemeMode themeMode;
  final CalendarSystem calendar;

  /// Whether weather alerts are added to the on-device notifications inbox.
  final bool weatherAlerts;

  /// The welcome screen has been completed at least once.
  final bool onboardingCompleted;

  bool get usesEthiopianCalendar => switch (calendar) {
    CalendarSystem.ethiopian => true,
    CalendarSystem.gregorian => false,
    CalendarSystem.auto => language != AppLanguage.english,
  };

  AppSettings copyWith({
    AppLanguage? language,
    ThemeMode? themeMode,
    CalendarSystem? calendar,
    bool? weatherAlerts,
    bool? onboardingCompleted,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      calendar: calendar ?? this.calendar,
      weatherAlerts: weatherAlerts ?? this.weatherAlerts,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.calendar == calendar &&
      other.weatherAlerts == weatherAlerts &&
      other.onboardingCompleted == onboardingCompleted;

  @override
  int get hashCode => Object.hash(
    language,
    themeMode,
    calendar,
    weatherAlerts,
    onboardingCompleted,
  );
}

final class AppSettingsNotifier extends Notifier<AppSettings> {
  KeyValueStore get _store => ref.read(keyValueStoreProvider);

  @override
  AppSettings build() {
    final store = ref.watch(keyValueStoreProvider);
    final storedLanguage = AppLanguage.tryFromCode(
      store.getString(StorageKeys.language),
    );
    return AppSettings(
      language: storedLanguage ?? _deviceLanguage(),
      themeMode: _enumByName(
        ThemeMode.values,
        store.getString(StorageKeys.themeMode),
        ThemeMode.system,
      ),
      calendar: _enumByName(
        CalendarSystem.values,
        store.getString(StorageKeys.calendar),
        CalendarSystem.auto,
      ),
      weatherAlerts: store.getBool(StorageKeys.weatherAlerts) ?? true,
      onboardingCompleted:
          store.getBool(StorageKeys.onboardingCompleted) ?? false,
    );
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    await _store.setString(StorageKeys.language, language.code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _store.setString(StorageKeys.themeMode, mode.name);
  }

  Future<void> setCalendar(CalendarSystem calendar) async {
    state = state.copyWith(calendar: calendar);
    await _store.setString(StorageKeys.calendar, calendar.name);
  }

  Future<void> setWeatherAlerts(bool enabled) async {
    state = state.copyWith(weatherAlerts: enabled);
    await _store.setBool(StorageKeys.weatherAlerts, enabled);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await _store.setBool(StorageKeys.onboardingCompleted, true);
  }

  static AppLanguage _deviceLanguage() {
    for (final locale in PlatformDispatcher.instance.locales) {
      final language = AppLanguage.tryFromCode(locale.languageCode);
      if (language != null) return language;
    }
    return AppLanguage.english;
  }

  static T _enumByName<T extends Enum>(
    List<T> values,
    String? name,
    T fallback,
  ) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

/// The current app language (also sent to the AI endpoints).
final appLanguageProvider = Provider<AppLanguage>(
  (ref) => ref.watch(appSettingsProvider.select((s) => s.language)),
);
