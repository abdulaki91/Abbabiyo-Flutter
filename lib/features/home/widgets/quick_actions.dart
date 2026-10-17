import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/layout.dart';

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

    final tiles = [
      for (final (icon, label, color, onTap) in actions)
        _ActionTile(icon: icon, label: label, color: color, onTap: onTap),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 6 : 3;
        // Rows of equal-height tiles, even when one label wraps to 2 lines.
        return Column(
          spacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < tiles.length; i += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    for (final tile in tiles.skip(i).take(columns))
                      Expanded(child: tile),
                  ],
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
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.xlAll,
          boxShadow: AppCard.softShadow(context),
        ),
        child: Material(
          color: context.isDarkMode
              ? context.colors.surfaceContainerLow
              : context.colors.surfaceContainerLowest,
          borderRadius: AppRadius.xlAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.xlAll,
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
      ),
    );
  }
}
