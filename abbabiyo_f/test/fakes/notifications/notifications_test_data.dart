import 'package:abbabiyo_f/features/notifications/models/app_notification.dart';

/// A sample inbox for tests.
abstract final class NotificationsTestData {
  static List<AppNotification> seed(DateTime now) {
    final tomorrow = now.add(const Duration(days: 1));
    return [
      AppNotification(
        id: 'weather-heavyRain-demo',
        kind: NotificationKind.weatherAlert,
        createdAt: now.subtract(const Duration(minutes: 40)),
        data: {
          'alertType': 'heavyRain',
          'date': DateTime(
            tomorrow.year,
            tomorrow.month,
            tomorrow.day,
          ).toIso8601String(),
          'value': 24.5,
          'location': 'Maize farm, Adama',
        },
      ),
      AppNotification(
        id: 'post-109-demo',
        kind: NotificationKind.communityActivity,
        createdAt: now.subtract(const Duration(hours: 5)),
        data: {
          'postId': 109,
          'comments': 1,
          'likes': 1,
          'excerpt': 'Which improved maize variety do you use around Adama?',
        },
      ),
      AppNotification(
        id: 'welcome',
        kind: NotificationKind.welcome,
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
    ];
  }
}
