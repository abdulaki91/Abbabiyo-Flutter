import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';

/// Home dashboard entry to the fertilizer and seed calculator.
class CalculatorShortcutCard extends StatelessWidget {
  const CalculatorShortcutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return AppCard(
      onTap: context.pushCalculator,
      semanticLabel: l10n.calculatorTitle,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          IconBadge(
            icon: Icons.calculate_rounded,
            size: 48,
            backgroundColor: colors.tertiaryContainer,
            color: colors.onTertiaryContainer,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.calculatorTitle, style: context.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.calculatorShortcutSubtitle,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }
}
