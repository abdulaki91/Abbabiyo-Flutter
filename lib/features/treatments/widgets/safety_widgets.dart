import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/layout.dart';
import '../../diagnosis/widgets/diagnosis_widgets.dart';

/// Standard pesticide-safety guidance given with every treatment (also
/// included when a treatment is shared).
List<(IconData, String)> safetyWarnings(AppLocalizations l10n) => [
  (Icons.masks_outlined, l10n.treatmentsWarningPpe),
  (Icons.straighten_rounded, l10n.treatmentsWarningLabel),
  (Icons.schedule_rounded, l10n.treatmentsWarningHarvest),
  (Icons.child_care_rounded, l10n.treatmentsWarningChildren),
  (Icons.water_rounded, l10n.treatmentsWarningWater),
  (Icons.air_rounded, l10n.treatmentsWarningWind),
  (Icons.support_agent_rounded, l10n.treatmentsWarningExpert),
];

/// [safetyWarnings] as a list of rows.
class SafetyWarningsList extends StatelessWidget {
  const SafetyWarningsList({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.semanticColors.warning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (icon, text) in safetyWarnings(context.l10n))
          IconTextRow(icon: icon, text: text, iconColor: color),
      ],
    );
  }
}

/// Short safety summary card for the treatments list.
class SafetySummaryCard extends StatelessWidget {
  const SafetySummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semanticColors;
    return AppCard(
      color: semantic.warningContainer,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.health_and_safety_outlined,
            color: semantic.onWarningContainer,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.treatmentsSafetyTitle,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: semantic.onWarningContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.treatmentsSafetySummary,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: semantic.onWarningContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
