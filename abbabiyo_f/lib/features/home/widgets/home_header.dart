import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/ethiopian_calendar.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../auth/providers/auth_providers.dart';
import '../../notifications/providers/notifications_providers.dart';

/// Greeting, date, season, notifications bell and avatar.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  String _greeting(AppLocalizations l10n, String name, DateTime now) {
    if (now.hour < 12) return l10n.homeGreetingMorning(name);
    if (now.hour < 17) return l10n.homeGreetingAfternoon(name);
    return l10n.homeGreetingEvening(name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final formatters = ref.watch(formattersProvider);
    final now = DateTime.now();
    final season = EthiopianSeason.fromDate(now);
    final firstName = (user?.name ?? '').firstWord;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${formatters.weekday(now)}, ${formatters.date(now)}',
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            AppIconButton(
              icon: Icons.notifications_none_rounded,
              tooltip: l10n.notificationsTitle,
              badgeCount: unread,
              onPressed: context.pushNotifications,
            ),
            const SizedBox(width: AppSpacing.xs),
            Semantics(
              button: true,
              label: l10n.navProfile,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: context.goProfile,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: UserAvatar(
                    name: user?.name ?? '',
                    imageUrl: user?.profilePicture,
                    radius: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            _greeting(l10n, firstName, now),
            style: context.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.homeSubtitle,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        StatusChip(
          icon: season.icon,
          label: '${l10n.seasonCurrent}: ${season.label(l10n)}',
          backgroundColor: context.colors.tertiaryContainer,
          foregroundColor: context.colors.onTertiaryContainer,
        ),
      ],
    );
  }
}
