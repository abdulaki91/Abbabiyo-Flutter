import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/storage/key_value_store.dart';
import '../../auth/providers/auth_providers.dart';
import '../../community/models/post.dart';
import '../../community/providers/community_providers.dart';
import '../../diagnosis/models/diagnosis.dart';
import '../../diagnosis/providers/diagnosis_providers.dart';
import '../../weather/models/weather_alert.dart';
import '../../weather/providers/weather_providers.dart';
import '../data/mock/notifications_mock_data.dart';
import '../data/notifications_repository.dart';
import '../models/app_notification.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => LocalNotificationsRepository(ref.watch(keyValueStoreProvider)),
);

/// The signed-in user's inbox, newest first.
final class NotificationsNotifier extends Notifier<List<AppNotification>> {
  NotificationsRepository get _repository =>
      ref.read(notificationsRepositoryProvider);

  @override
  List<AppNotification> build() {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];
    final repository = ref.watch(notificationsRepositoryProvider);
    final stored = repository.load(userId);
    if (stored.isEmpty && ref.watch(appConfigProvider).useMockData) {
      final seed = NotificationsMockData.seed(DateTime.now());
      repository.save(userId, seed);
      return seed;
    }
    return stored;
  }

  /// Adds a notification unless one with the same id exists.
  Future<void> add(AppNotification notification) async {
    if (state.any((n) => n.id == notification.id)) return;
    state = [notification, ...state];
    await _persist();
  }

  Future<void> markRead(String id) async {
    state = [for (final n in state) n.id == id ? n.copyWith(isRead: true) : n];
    await _persist();
  }

  Future<void> markAllRead() async {
    state = [for (final n in state) n.isRead ? n : n.copyWith(isRead: true)];
    await _persist();
  }

  Future<void> remove(String id) async {
    state = state.where((n) => n.id != id).toList();
    await _persist();
  }

  Future<void> clear() async {
    state = const [];
    await _persist();
  }

  Future<void> _persist() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId != null) await _repository.save(userId, state);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final unreadNotificationsCountProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => !n.isRead).length,
);

/// Fills the inbox from app events. Kept alive by the main shell while the
/// user is signed in.
final notificationGeneratorProvider = Provider<void>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return;
  final inbox = ref.read(notificationsProvider.notifier);

  // Welcome message, once per user.
  if (!ref.read(notificationsProvider).any((n) => n.id == 'welcome')) {
    Future.microtask(
      () => inbox.add(
        AppNotification(
          id: 'welcome',
          kind: NotificationKind.welcome,
          createdAt: DateTime.now(),
        ),
      ),
    );
  }

  // Weather alerts for the active farm.
  if (ref.watch(appSettingsProvider.select((s) => s.weatherAlerts))) {
    ref.listen(selectedFarmWeatherAlertsProvider, (_, next) {
      for (final alert in next.value ?? const <WeatherAlert>[]) {
        inbox.add(weatherAlertNotification(alert));
      }
    }, fireImmediately: true);
  }

  // A notification for every newly saved diagnosis.
  ref.listen(diagnosisHistoryProvider, (previous, next) {
    final before = previous?.value;
    final after = next.value;
    if (before == null || after == null) return;
    final known = {for (final d in before) d.id};
    for (final diagnosis in after.where((d) => !known.contains(d.id))) {
      inbox.add(diagnosisNotification(diagnosis));
    }
  });

  // New likes/comments on the user's posts since they were last seen.
  final repository = ref.read(notificationsRepositoryProvider);
  ref.listen(myPostsProvider, (_, next) {
    final posts = next.value;
    if (posts == null) return;
    final feed = ref.read(communityFeedProvider).value?.posts ?? const <Post>[];
    final seen = repository.loadPostActivity(userId);
    final updated = {...seen};
    for (final post in posts) {
      final comments =
          post.commentCount ??
          feed.where((p) => p.id == post.id).firstOrNull?.commentCount ??
          seen[post.id]?.comments ??
          0;
      final current = (likes: post.likeCount, comments: comments);
      final previous = seen[post.id];
      updated[post.id] = current;
      if (previous == null) continue;
      final newLikes = current.likes - previous.likes;
      final newComments = current.comments - previous.comments;
      if (newLikes > 0 || newComments > 0) {
        inbox.add(
          communityNotification(
            post,
            newLikes: newLikes.clamp(0, 1 << 30),
            newComments: newComments.clamp(0, 1 << 30),
          ),
        );
      }
    }
    repository.savePostActivity(userId, updated);
  }, fireImmediately: true);
});

AppNotification weatherAlertNotification(WeatherAlert alert) => AppNotification(
  id: alert.id,
  kind: NotificationKind.weatherAlert,
  createdAt: DateTime.now(),
  data: {
    'alertType': alert.type.name,
    'date': alert.date.toIso8601String(),
    'value': alert.value,
    'location': alert.locationName,
  },
);

AppNotification diagnosisNotification(Diagnosis diagnosis) => AppNotification(
  id: 'diagnosis-${diagnosis.id}',
  kind: NotificationKind.diagnosis,
  createdAt: diagnosis.createdAt,
  data: {
    'diagnosisId': diagnosis.id,
    'label': diagnosis.prediction.label,
    'confidence': diagnosis.prediction.confidence,
  },
);

AppNotification communityNotification(
  Post post, {
  required int newLikes,
  required int newComments,
}) {
  final now = DateTime.now();
  return AppNotification(
    id: 'post-${post.id}-${now.millisecondsSinceEpoch}',
    kind: NotificationKind.communityActivity,
    createdAt: now,
    data: {
      'postId': post.id,
      'likes': newLikes,
      'comments': newComments,
      'excerpt': post.text.length > 80
          ? '${post.text.substring(0, 77)}…'
          : post.text,
    },
  );
}
