import 'dart:convert';

import '../../../core/network/json.dart';
import '../../../core/storage/key_value_store.dart';
import '../models/app_notification.dart';

/// The notifications inbox.
///
/// BACKEND GAP: the backend has no notifications endpoints (it only stores
/// an Expo push token and never sends pushes). The inbox therefore lives on
/// the device and is filled by the app itself (weather alerts, finished
/// diagnoses, activity on the user's posts). Expected endpoints are listed
/// in docs/BACKEND_INTEGRATION.md; implement an API repository with this
/// interface when they exist.
abstract interface class NotificationsRepository {
  List<AppNotification> load(int userId);

  Future<void> save(int userId, List<AppNotification> notifications);

  /// Last seen like/comment counts per post id, to detect new activity.
  Map<int, ({int likes, int comments})> loadPostActivity(int userId);

  Future<void> savePostActivity(
    int userId,
    Map<int, ({int likes, int comments})> activity,
  );
}

final class LocalNotificationsRepository implements NotificationsRepository {
  LocalNotificationsRepository(this._store);

  final KeyValueStore _store;

  static const maxItems = 100;

  @override
  List<AppNotification> load(int userId) {
    final raw = _store.getString(
      StorageKeys.forUser(StorageKeys.notifications, userId),
    );
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return [
        for (final item in decoded)
          if (item is Map) AppNotification.fromJson(asJsonMap(item)),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on FormatException {
      return [];
    }
  }

  @override
  Future<void> save(int userId, List<AppNotification> notifications) =>
      _store.setString(
        StorageKeys.forUser(StorageKeys.notifications, userId),
        jsonEncode([for (final n in notifications.take(maxItems)) n.toJson()]),
      );

  @override
  Map<int, ({int likes, int comments})> loadPostActivity(int userId) {
    final raw = _store.getString(
      StorageKeys.forUser(StorageKeys.notificationsState, userId),
    );
    if (raw == null || raw.isEmpty) return {};
    try {
      final json = asJsonMap(jsonDecode(raw));
      return {
        for (final entry in json.entries)
          ?int.tryParse(entry.key): (
            likes: asJsonMap(entry.value).readInt('likes'),
            comments: asJsonMap(entry.value).readInt('comments'),
          ),
      };
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> savePostActivity(
    int userId,
    Map<int, ({int likes, int comments})> activity,
  ) => _store.setString(
    StorageKeys.forUser(StorageKeys.notificationsState, userId),
    jsonEncode({
      for (final entry in activity.entries)
        '${entry.key}': {
          'likes': entry.value.likes,
          'comments': entry.value.comments,
        },
    }),
  );
}
