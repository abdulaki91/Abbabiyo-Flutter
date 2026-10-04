import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/json.dart';
import '../../../core/theme/app_semantic_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../diagnosis/models/diagnosis.dart';
import '../../weather/models/weather_alert.dart';
import '../models/app_notification.dart';

/// Localized presentation of an [AppNotification].
final class NotificationContent {
  const NotificationContent({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    this.route,
  });

  factory NotificationContent.of(
    AppNotification notification, {
    required AppLocalizations l10n,
    required AppFormatters formatters,
    required ColorScheme colors,
    required AppSemanticColors semantic,
  }) {
    final data = notification.data;
    switch (notification.kind) {
      case NotificationKind.welcome:
        return NotificationContent(
          icon: Icons.waving_hand_outlined,
          color: colors.primary,
          title: l10n.notificationsWelcomeTitle,
          body: l10n.notificationsWelcomeBody,
        );
      case NotificationKind.weatherAlert:
        final type = WeatherAlertType.values.firstWhere(
          (t) => t.name == data.readString('alertType'),
          orElse: () => WeatherAlertType.heavyRain,
        );
        final alert = WeatherAlert(
          type: type,
          date: data.readDateTimeOrNull('date') ?? notification.createdAt,
          value: data.readDouble('value'),
          locationName: data.readString('location'),
        );
        return NotificationContent(
          icon: alert.icon,
          color: semantic.warning,
          title: alert.title(l10n),
          body: alert.body(l10n, formatters),
          route: AppRoutes.weather,
        );
      case NotificationKind.diagnosis:
        final label = CropDiseaseLabel.parse(data.readString('label'));
        final percent = '${data.readDouble('confidence').round()}%';
        final crop = label.cropName(l10n);
        return NotificationContent(
          icon: label.isHealthy
              ? Icons.verified_outlined
              : Icons.coronavirus_outlined,
          color: label.isHealthy ? semantic.success : semantic.severityHigh,
          title: l10n.notificationsDiagnosisTitle,
          body: label.isHealthy
              ? l10n.notificationsDiagnosisHealthyBody(crop, percent)
              : l10n.notificationsDiagnosisBody(
                  label.conditionName(l10n),
                  crop,
                  percent,
                ),
          route: AppRoutes.diagnosis(data.readString('diagnosisId')),
        );
      case NotificationKind.communityActivity:
        final likes = data.readInt('likes');
        final comments = data.readInt('comments');
        final parts = [
          if (comments > 0) l10n.notificationsNewComments(comments),
          if (likes > 0) l10n.notificationsNewLikes(likes),
        ];
        final excerpt = data.readString('excerpt');
        return NotificationContent(
          icon: Icons.forum_outlined,
          color: semantic.info,
          title: l10n.notificationsCommunityTitle,
          body: [
            parts.join(' · '),
            if (excerpt.isNotEmpty) '“$excerpt”',
          ].join('\n'),
          route: data.readIntOrNull('postId') == null
              ? null
              : AppRoutes.post(data.readInt('postId')),
        );
    }
  }

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  /// Where tapping the notification navigates (null: nowhere).
  final String? route;
}

