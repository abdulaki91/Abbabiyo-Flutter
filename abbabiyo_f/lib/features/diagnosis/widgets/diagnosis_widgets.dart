import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../models/diagnosis.dart';

String diagnosisHeroTag(String id) => 'diagnosis-photo-$id';

/// Localized "disease" and "crop" names of a diagnosis.
extension DiagnosisNames on Diagnosis {
  String diseaseName(AppLocalizations l10n) => label.conditionName(l10n);
  String cropName(AppLocalizations l10n) => label.cropName(l10n);
}

/// Colors for a confidence percentage.
Color confidenceColor(BuildContext context, double confidence) {
  final semantic = context.semanticColors;
  if (confidence >= 80) return semantic.success;
  if (confidence >= 60) return semantic.warning;
  return context.colors.error;
}

/// Labelled confidence bar.
class ConfidenceMeter extends StatelessWidget {
  const ConfidenceMeter({super.key, required this.confidence});

  /// 0–100.
  final double confidence;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = confidenceColor(context, confidence);
    final percent =
        '${confidence.toStringAsFixed(confidence >= 99.5 ? 0 : 1)}%';
    return Semantics(
      label: '${l10n.diagnosisConfidence} $percent',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.diagnosisConfidence,
                    style: context.textTheme.labelLarge,
                  ),
                ),
                Text(
                  percent,
                  style: context.textTheme.titleMedium?.copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: confidence / 100),
                duration: AppDurations.slow,
                curve: AppDurations.curve,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  color: color,
                  backgroundColor: context.colors.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A saved diagnosis in lists (history, recent, home activity).
class DiagnosisTile extends ConsumerWidget {
  const DiagnosisTile({super.key, required this.diagnosis, this.onTap});

  final Diagnosis diagnosis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final healthy = diagnosis.isHealthy;
    final semantic = context.semanticColors;
    final color = healthy ? semantic.success : semantic.warning;

    return AppCard(
      onTap: onTap,
      outlined: true,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Hero(
            tag: diagnosisHeroTag(diagnosis.id),
            child: ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: SizedBox.square(
                dimension: 56,
                child: AppFileImage(path: diagnosis.imagePath),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diagnosis.diseaseName(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${diagnosis.cropName(l10n)} · ${formatters.relative(diagnosis.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            healthy ? Icons.check_circle_rounded : Icons.coronavirus_outlined,
            color: color,
            semanticLabel: healthy
                ? l10n.diagnosisHealthy
                : l10n.diagnosisDiseaseDetected,
          ),
        ],
      ),
    );
  }
}

/// A row with an icon and text (tips, advice, warnings).
class IconTextRow extends StatelessWidget {
  const IconTextRow({
    super.key,
    required this.icon,
    required this.text,
    this.iconColor,
  });

  final IconData icon;
  final String text;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor ?? context.colors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: context.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
