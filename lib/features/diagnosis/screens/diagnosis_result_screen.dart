import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/share/share_sheet.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/simple_markdown.dart';
import '../../../core/widgets/state_views.dart';
import '../models/diagnosis.dart';
import '../providers/diagnosis_providers.dart';
import '../widgets/diagnosis_share.dart';
import '../widgets/diagnosis_widgets.dart';

/// Result of a crop analysis: disease, confidence, treatment and advice.
class DiagnosisResultScreen extends ConsumerWidget {
  const DiagnosisResultScreen({super.key, required this.diagnosisId});

  final String diagnosisId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final diagnosis = ref.watch(diagnosisByIdProvider(diagnosisId));
    return switch (diagnosis) {
      AsyncData(value: final value?) => _Result(diagnosis: value),
      AsyncData() => Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.search_off_rounded,
          title: l10n.diagnosisNotFound,
          actionLabel: l10n.diagnosisStart,
          onAction: context.goDiagnose,
        ),
      ),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(diagnosisHistoryProvider),
        ),
      ),
      _ => const Scaffold(body: LoadingView()),
    };
  }
}

class _Result extends ConsumerWidget {
  const _Result({required this.diagnosis});

  final Diagnosis diagnosis;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.diagnosisDeleteConfirm,
      confirmLabel: l10n.commonDelete,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(diagnosisHistoryProvider.notifier).remove(diagnosis.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.diagnosisDeleted, type: SnackType.success);
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    final semantic = context.semanticColors;
    final healthy = diagnosis.isHealthy;
    final prescription = diagnosis.prescription;
    final treatments = diagnosis.treatments;
    final disease = diagnosis.diseaseName(l10n);
    final crop = diagnosis.cropName(l10n);
    final confidence = diagnosis.prediction.confidence;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            foregroundColor: Colors.white,
            backgroundColor: colors.primary,
            actions: [
              ShareIconButton(
                content: () => diagnosisShareContent(
                  diagnosis,
                  context.l10n,
                  ref.read(formattersProvider),
                ),
              ),
              IconButton(
                tooltip: l10n.commonDelete,
                onPressed: () => _delete(context, ref),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: diagnosisHeroTag(diagnosis.id),
                child: AppFileImage(
                  path: diagnosis.imagePath,
                  semanticLabel: l10n.diagnosisPhotoSemantic,
                ),
              ),
            ),
          ),
          SliverPageBody(
            vertical: AppSpacing.lg,
            sliver: SliverList.list(
              children: [
                _StatusBanner(healthy: healthy),
                const SizedBox(height: AppSpacing.lg),
                Text(disease, style: context.textTheme.headlineSmall),
                if (prescription.disease.isNotEmpty &&
                    prescription.disease.toLowerCase() != disease.toLowerCase())
                  Text(
                    prescription.disease,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusChip(label: crop, icon: Icons.eco_outlined),
                    StatusChip(
                      label: formatters.date(diagnosis.createdAt),
                      icon: Icons.event_outlined,
                      backgroundColor: colors.surfaceContainerHigh,
                      foregroundColor: colors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                ConfidenceMeter(confidence: confidence),
                if (confidence < 60) ...[
                  const SizedBox(height: AppSpacing.md),
                  InfoBanner(
                    message: l10n.diagnosisLowConfidence,
                    icon: Icons.warning_amber_rounded,
                    tone: InfoBannerTone.warning,
                  ),
                ],
                if (prescription.description.isNotEmpty) ...[
                  SectionHeader(
                    title: healthy
                        ? l10n.diagnosisAboutHealthy
                        : l10n.diagnosisAbout,
                  ),
                  SimpleMarkdown(
                    prescription.description,
                    style: context.textTheme.bodyLarge,
                  ),
                ],
                SectionHeader(title: l10n.diagnosisTreatments),
                if (treatments.isEmpty)
                  InfoBanner(
                    message: healthy
                        ? l10n.diagnosisNoTreatmentHealthy
                        : l10n.diagnosisNoTreatment,
                    icon: healthy
                        ? Icons.check_circle_outline
                        : Icons.info_outline_rounded,
                    tone: healthy
                        ? InfoBannerTone.success
                        : InfoBannerTone.info,
                  )
                else
                  for (var i = 0; i < treatments.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _TreatmentCard(
                        treatment: treatments[i],
                        onTap: () => context.pushTreatment(diagnosis.id, i),
                      ),
                    ),
                if (prescription.farmerRecommendations.isNotEmpty) ...[
                  SectionHeader(title: l10n.diagnosisAdvice),
                  for (final advice in prescription.farmerRecommendations)
                    IconTextRow(
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: semantic.success,
                      text: stripMarkdown(advice),
                    ),
                ],
                if (!healthy) ...[
                  const SizedBox(height: AppSpacing.lg),
                  InfoBanner(
                    message: l10n.diagnosisSafetyNotice,
                    icon: Icons.health_and_safety_outlined,
                    tone: InfoBannerTone.warning,
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                AppButton(
                  label: l10n.diagnosisAskAi,
                  icon: Icons.chat_bubble_outline_rounded,
                  expand: true,
                  onPressed: () => context.goChat(
                    prompt: healthy
                        ? l10n.diagnosisAskAiHealthyPrompt(crop)
                        : l10n.diagnosisAskAiPrompt(crop, disease),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton.outlined(
                  label: l10n.diagnosisDiagnoseAnother,
                  icon: Icons.add_a_photo_outlined,
                  expand: true,
                  onPressed: context.goDiagnose,
                ),
                SizedBox(height: MediaQuery.paddingOf(context).bottom),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.healthy});

  final bool healthy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semanticColors;
    final background = healthy
        ? semantic.successContainer
        : semantic.warningContainer;
    final foreground = healthy
        ? semantic.onSuccessContainer
        : semantic.onWarningContainer;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.lgAll,
      ),
      child: Row(
        children: [
          Icon(
            healthy ? Icons.verified_rounded : Icons.coronavirus_outlined,
            color: foreground,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              healthy
                  ? l10n.diagnosisHealthyTitle
                  : l10n.diagnosisDiseaseDetected,
              style: context.textTheme.titleMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreatmentCard extends StatelessWidget {
  const _TreatmentCard({required this.treatment, required this.onTap});

  final Treatment treatment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: onTap,
      outlined: true,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          IconBadge(
            icon: Icons.medication_outlined,
            size: 44,
            backgroundColor: colors.tertiaryContainer,
            color: colors.onTertiaryContainer,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(treatment.name, style: context.textTheme.titleSmall),
                if (treatment.instructions case final instructions?)
                  Text(
                    instructions,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
