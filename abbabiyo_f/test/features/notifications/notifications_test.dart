import 'package:abbabiyo_f/core/config/app_config.dart';
import 'package:abbabiyo_f/core/l10n/l10n.dart';
import 'package:abbabiyo_f/core/storage/key_value_store.dart';
import 'package:abbabiyo_f/core/theme/app_colors.dart';
import 'package:abbabiyo_f/core/theme/app_semantic_colors.dart';
import 'package:abbabiyo_f/core/utils/formatters.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/notifications/models/app_notification.dart';
import 'package:abbabiyo_f/features/notifications/providers/notifications_providers.dart';
import 'package:abbabiyo_f/features/notifications/screens/notifications_screen.dart';
import 'package:abbabiyo_f/features/notifications/widgets/notification_content.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const _realConfig = AppConfig(
  apiBaseUrl: 'https://api.test',
  useMockData: false,
  diseaseDetectorUrl: '',
  openMeteoBaseUrl: '',
);

AppNotification _item(String id, {bool read = false}) => AppNotification(
  id: id,
  kind: NotificationKind.welcome,
  createdAt: DateTime(2026, 10, 4),
  isRead: read,
);

void main() {
  group('NotificationsNotifier', () {
    late InMemoryKeyValueStore store;

    ProviderContainer container({int userId = 1}) {
      final c = ProviderContainer(
        overrides: [
          ...baseOverrides(config: _realConfig, keyValueStore: store),
          currentUserIdProvider.overrideWithValue(userId),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    setUp(() => store = InMemoryKeyValueStore());

    test('adds without duplicates and tracks unread items', () async {
      final c = container();
      final inbox = c.read(notificationsProvider.notifier);
      await inbox.add(_item('a'));
      await inbox.add(_item('a'));
      await inbox.add(_item('b', read: true));
      expect(c.read(notificationsProvider), hasLength(2));
      expect(c.read(unreadNotificationsCountProvider), 1);

      await inbox.markAllRead();
      expect(c.read(unreadNotificationsCountProvider), 0);
    });

    test('persists per user', () async {
      await container(userId: 1)
          .read(notificationsProvider.notifier)
          .add(_item('x'));
      expect(container(userId: 1).read(notificationsProvider), hasLength(1));
      expect(container(userId: 2).read(notificationsProvider), isEmpty);
    });

    test('demo mode seeds a realistic inbox', () {
      final c = ProviderContainer(
        overrides: [
          ...baseOverrides(keyValueStore: store),
          currentUserIdProvider.overrideWithValue(1),
        ],
      );
      addTearDown(c.dispose);
      expect(c.read(notificationsProvider), isNotEmpty);
    });
  });

  test('renders every notification kind in the current language', () {
    for (final language in AppLanguage.values) {
      final l10n = lookupAppLocalizations(language.locale);
      final formatters = AppFormatters(
        language: language,
        useEthiopianCalendar: true,
        l10n: l10n,
      );
      final items = [
        _item('w'),
        AppNotification(
          id: 'rain',
          kind: NotificationKind.weatherAlert,
          createdAt: DateTime.now(),
          data: {
            'alertType': 'heavyRain',
            'date': DateTime.now().toIso8601String(),
            'value': 30,
            'location': 'Adama',
          },
        ),
        AppNotification(
          id: 'd',
          kind: NotificationKind.diagnosis,
          createdAt: DateTime.now(),
          data: {
            'diagnosisId': 'd1',
            'label': 'Corn___Common_Rust',
            'confidence': 94.6,
          },
        ),
        AppNotification(
          id: 'p',
          kind: NotificationKind.communityActivity,
          createdAt: DateTime.now(),
          data: {'postId': 5, 'likes': 2, 'comments': 1, 'excerpt': 'Hi'},
        ),
      ];
      for (final item in items) {
        final content = NotificationContent.of(
          item,
          l10n: l10n,
          formatters: formatters,
          colors: AppColors.lightScheme,
          semantic: AppSemanticColors.light,
        );
        expect(content.title, isNotEmpty);
        expect(content.body, isNotEmpty);
      }
    }
  });

  testWidgets('notifications screen shows items and marks all read', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const NotificationsScreen(),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.weatherAlertHeavyRainTitle), findsOneWidget);
    expect(find.text(enL10n.notificationsCommunityTitle), findsOneWidget);

    await tester.tap(find.byTooltip(enL10n.notificationsMarkAllRead));
    await tester.pumpAndSettle();
    expect(find.byTooltip(enL10n.notificationsMarkAllRead), findsNothing);
  });

  testWidgets('empty inbox shows the empty state', (tester) async {
    await pumpApp(
      tester,
      const NotificationsScreen(),
      config: _realConfig,
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.notificationsEmptyTitle), findsOneWidget);
  });
}
