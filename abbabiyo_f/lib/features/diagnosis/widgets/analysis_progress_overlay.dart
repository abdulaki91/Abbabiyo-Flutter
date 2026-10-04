import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/images.dart';
import '../providers/diagnosis_providers.dart';

/// Full-screen progress for the three analysis steps.
class AnalysisProgressOverlay extends StatelessWidget {
  const AnalysisProgressOverlay({
    super.key,
    required this.state,
    required this.onCancel,
  });

  final DiagnosisAnalyzing state;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [
      (AnalysisStep.uploading, l10n.diagnosisStepUploading),
      (AnalysisStep.detecting, l10n.diagnosisStepDetecting),
      (AnalysisStep.preparingAdvice, l10n.diagnosisStepAdvice),
    ];
    final currentIndex = AnalysisStep.values.indexOf(state.step);
    final overall = (currentIndex + (state.uploadProgress ?? 0.5)) / 3;

    return ColoredBox(
      color: context.colors.scrim.withValues(alpha: 0.55),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(AppSpacing.xxl),
            color: context.colors.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Semantics(
                liveRegion: true,
                label: steps[currentIndex].$2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: AppRadius.lgAll,
                        child: SizedBox.square(
                          dimension: 96,
                          child: AppFileImage(path: state.imagePath),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.diagnosisAnalyzingTitle,
                      textAlign: TextAlign.center,
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ClipRRect(
                      borderRadius: AppRadius.pillAll,
                      child: LinearProgressIndicator(
                        value: overall,
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (var i = 0; i < steps.length; i++)
                      _StepRow(
                        label: steps[i].$2,
                        status: i < currentIndex
                            ? _StepStatus.done
                            : i == currentIndex
                            ? _StepStatus.active
                            : _StepStatus.pending,
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton.text(
                      label: l10n.commonCancel,
                      onPressed: onCancel,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _StepStatus { done, active, pending }

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.status});

  final String label;
  final _StepStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Widget leading = switch (status) {
      _StepStatus.done => Icon(
        Icons.check_circle_rounded,
        color: context.semanticColors.success,
      ),
      _StepStatus.active => const SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2.4),
      ),
      _StepStatus.pending => Icon(
        Icons.radio_button_unchecked,
        color: colors.outline,
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        children: [
          SizedBox.square(dimension: 24, child: Center(child: leading)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyLarge?.copyWith(
                color: status == _StepStatus.pending
                    ? colors.onSurfaceVariant
                    : colors.onSurface,
                fontWeight: status == _StepStatus.active
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
