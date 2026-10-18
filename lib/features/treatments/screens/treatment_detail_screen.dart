import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/share/share_sheet.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/simple_markdown.dart';
import '../../../core/widgets/state_views.dart';
import '../../diagnosis/models/diagnosis.dart';
import '../../diagnosis/providers/diagnosis_providers.dart';
import '../../diagnosis/widgets/diagnosis_widgets.dart';
import '../providers/treatments_providers.dart';
import '../widgets/safety_widgets.dart';
import '../widgets/treatment_share.dart';

/// One recommended medicine: usage, related disease, advice and warnings.
class TreatmentDetailScreen extends ConsumerWidget {
  const TreatmentDetailScreen({
    super.key,
    required this.diagnosisId,
    required this.index,
  });

  final String diagnosisId;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entry = ref.watch(treatmentProvider((diagnosisId, index)));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.treatmentsTitle),
        actions: [
          if (entry.value case final value?)
            ShareIconButton(
              content: () => treatmentShareContent(
                value.diagnosis,
                value.treatment,
                context.l10n,
              ),
            ),
        ],
      ),
      body: switch (entry) {
        AsyncData(value: final value?) => _Detail(
          diagnosis: value.diagnosis,
          treatment: value.treatment,
        ),
        AsyncData() => EmptyView(
          icon: Icons.search_off_rounded,
          title: l10n.treatmentsNotFound,
        ),
        AsyncError(:final error) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(diagnosisHistoryProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.diagnosis, required this.treatment});

  final Diagnosis diagnosis;
  final Treatment treatment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final disease = diagnosis.diseaseName(l10n);
    final advice = diagnosis.prescription.farmerRecommendations;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      children: [
        PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: Icons.medication_rounded,
                    size: 64,
                    backgroundColor: colors.tertiaryContainer,
                    color: colors.onTertiaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          treatment.name,
                          style: context.textTheme.headlineSmall,
                        ),
                        Text(
                          l10n.treatmentsFor(disease),
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SectionHeader(title: l10n.treatmentsHowToUse),
              AppCard(
                outlined: true,
                child:
                    treatment.instructions == null &&
                        treatment.raw == treatment.name
                    ? Text(l10n.treatmentsNoInstructions)
                    : SimpleMarkdown(
                        treatment.instructions ?? treatment.raw,
                        style: context.textTheme.bodyLarge,
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              InfoBanner(
                message: l10n.treatmentsAiNotice,
                icon: Icons.auto_awesome_outlined,
              ),
              SectionHeader(title: l10n.treatmentsRelatedDisease),
              AppCard(
                outlined: true,
                onTap: () => context.pushDiagnosisResult(diagnosis.id),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: AppRadius.mdAll,
                      child: SizedBox.square(
                        dimension: 52,
                        child: AppFileImage(path: diagnosis.imagePath),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(disease, style: context.textTheme.titleSmall),
                          Text(
                            diagnosis.cropName(l10n),
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              if (advice.isNotEmpty) ...[
                SectionHeader(title: l10n.treatmentsAdvice),
                for (final item in advice)
                  IconTextRow(
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: context.semanticColors.success,
                    text: stripMarkdown(item),
                  ),
              ],
              SectionHeader(title: l10n.treatmentsWarnings),
              const SafetyWarningsList(),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: l10n.treatmentsAskAi,
                icon: Icons.chat_bubble_outline_rounded,
                expand: true,
                onPressed: () => context.goChat(
                  prompt: l10n.treatmentsAskAiPrompt(treatment.name, disease),
                ),
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ],
          ),
        ),
      ],
    );
  }
}
