import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small synchronous-read key/value store for non-sensitive data
/// (settings, on-device history). Backed by [SharedPreferencesWithCache] in
/// the app and by [InMemoryKeyValueStore] in tests.
abstract interface class KeyValueStore {
  String? getString(String key);
  bool? getBool(String key);
  int? getInt(String key);
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, bool value);
  Future<void> setInt(String key, int value);
  Future<void> remove(String key);
}

/// Keys used across the app. Feature-specific keys are prefixed with the
/// feature name to avoid collisions.
abstract final class StorageKeys {
  static const themeMode = 'settings.themeMode';
  static const language = 'settings.language';
  static const calendar = 'settings.calendar';
  static const weatherAlerts = 'settings.weatherAlerts';
  static const onboardingCompleted = 'settings.onboardingCompleted';
  static const selectedFarmId = 'farms.selectedFarmId';
  static const diagnosisHistory = 'diagnosis.history';
  static const chatConversations = 'chat.conversations';
  static const notifications = 'notifications.items';
  static const notificationsState = 'notifications.state';
  static const communityGuidelinesAccepted = 'community.guidelinesAccepted';

  /// Namespaces on-device data per user, e.g. `chat.conversations.42`, so a
  /// shared phone never shows another farmer's history.
  static String forUser(String key, int userId) => '$key.$userId';
}

final class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<SharedPreferencesStore> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    return SharedPreferencesStore(prefs);
  }

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  int? getInt(String key) => _prefs.getInt(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

final class InMemoryKeyValueStore implements KeyValueStore {
  InMemoryKeyValueStore([Map<String, Object>? initial])
    : _values = {...?initial};

  final Map<String, Object> _values;

  @override
  String? getString(String key) => _values[key] as String?;

  @override
  bool? getBool(String key) => _values[key] as bool?;

  @override
  int? getInt(String key) => _values[key] as int?;

  @override
  Future<void> setString(String key, String value) async =>
      _values[key] = value;

  @override
  Future<void> setBool(String key, bool value) async => _values[key] = value;

  @override
  Future<void> setInt(String key, int value) async => _values[key] = value;

  @override
  Future<void> remove(String key) async => _values.remove(key);
}

/// Overridden in `bootstrap()` (and in tests).
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => throw UnimplementedError('keyValueStoreProvider must be overridden'),
);
