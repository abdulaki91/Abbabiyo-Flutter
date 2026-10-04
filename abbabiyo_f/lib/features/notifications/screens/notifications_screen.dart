import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../models/app_notification.dart';
import '../providers/notifications_providers.dart';
import '../widgets/notification_content.dart';

enum _MenuAction { markAllRead, clearAll }

/// On-device notifications inbox.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _onMenu(
    BuildContext context,
    WidgetRef ref,
    _MenuAction action,
  ) async {
    final notifier = ref.read(notificationsProvider.notifier);
    switch (action) {
      case _MenuAction.markAllRead:
        await notifier.markAllRead();
      case _MenuAction.clearAll:
        final l10n = context.l10n;
        final confirmed = await showConfirmDialog(
          context,
          title: l10n.notificationsClearConfirm,
          confirmLabel: l10n.notificationsClearAll,
          destructive: true,
        );
        if (confirmed) await notifier.clear();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifications = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final today = notifications
        .where((n) => !n.createdAt.isBefore(startOfToday))
        .toList();
    final earlier = notifications
        .where((n) => n.createdAt.isBefore(startOfToday))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (unread > 0)
            IconButton(
              tooltip: l10n.notificationsMarkAllRead,
              onPressed: () =>
                  ref.read(notificationsProvider.notifier).markAllRead(),
              icon: const Icon(Icons.done_all_rounded),
            ),
          if (notifications.isNotEmpty)
            PopupMenuButton<_MenuAction>(
              tooltip: l10n.notificationsMoreOptions,
              onSelected: (action) => _onMenu(context, ref, action),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _MenuAction.markAllRead,
                  enabled: unread > 0,
                  child: Text(l10n.notificationsMarkAllRead),
                ),
                PopupMenuItem(
                  value: _MenuAction.clearAll,
                  child: Text(l10n.notificationsClearAll),
                ),
              ],
            ),
        ],
      ),
      body: notifications.isEmpty
          ? EmptyView(
              icon: Icons.notifications_none_rounded,
              title: l10n.notificationsEmptyTitle,
              message: l10n.notificationsEmptyMessage,
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                if (today.isNotEmpty) ...[
                  PageBody(child: SectionHeader(title: l10n.timeToday)),
                  for (final n in today) _Tile(notification: n),
                ],
                if (earlier.isNotEmpty) ...[
                  PageBody(
                    child: SectionHeader(title: l10n.notificationsEarlier),
                  ),
                  for (final n in earlier) _Tile(notification: n),
                ],
              ],
            ),
    );
  }
}

class _Tile extends ConsumerWidget {
  const _Tile({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    final content = NotificationContent.of(
      notification,
      l10n: l10n,
      formatters: formatters,
      colors: colors,
      semantic: context.semanticColors,
    );
    final unread = !notification.isRead;

    return PageBody(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Dismissible(
          key: ValueKey(notification.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: AppRadius.lgAll,
            ),
            child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
          ),
          onDismissed: (_) {
            ref.read(notificationsProvider.notifier).remove(notification.id);
            showAppSnackBar(context, l10n.notificationsDeleted);
          },
          child: Semantics(
            label: unread ? l10n.notificationsUnread : null,
            child: AppCard(
              color: unread
                  ? colors.primaryContainer.withValues(alpha: 0.35)
                  : null,
              outlined: !unread,
              padding: const EdgeInsets.all(AppSpacing.md),
              onTap: () {
                ref
                    .read(notificationsProvider.notifier)
                    .markRead(notification.id);
                final route = content.route;
                if (route != null) context.push(route);
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconBadge(
                    icon: content.icon,
                    size: 44,
                    color: content.color,
                    backgroundColor: content.color.withValues(alpha: 0.14),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                content.title,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (unread)
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          content.body,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          formatters.relative(notification.createdAt),
                          style: context.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
