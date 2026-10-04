import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';

/// Grid of shortcuts to the main features.
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final semantic = context.semanticColors;
    final actions = [
      (
        Icons.center_focus_strong_rounded,
        l10n.homeActionDiagnose,
        colors.primary,
        context.goDiagnose,
      ),
      (
        Icons.chat_bubble_rounded,
        l10n.homeActionAskAi,
        semantic.info,
        () => context.goChat(),
      ),
      (
        Icons.wb_sunny_rounded,
        l10n.weatherTitle,
        semantic.warning,
        context.pushWeather,
      ),
      (
        Icons.medication_rounded,
        l10n.treatmentsTitle,
        colors.tertiary,
        context.pushTreatments,
      ),
      (
        Icons.groups_rounded,
        l10n.communityTitle,
        semantic.success,
        context.goCommunity,
      ),
      (
        Icons.agriculture_rounded,
        l10n.farmsTitle,
        colors.secondary,
        context.pushFarms,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 6 : 3;
        const spacing = AppSpacing.sm;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final (icon, label, color, onTap) in actions)
              SizedBox(
                width: width,
                child: _ActionTile(
                  icon: icon,
                  label: label,
                  color: color,
                  onTap: onTap,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: context.colors.surfaceContainerLow,
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md,
              horizontal: AppSpacing.xs,
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
