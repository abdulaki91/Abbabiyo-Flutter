import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../diagnosis/models/diagnosis.dart';
import '../../diagnosis/providers/diagnosis_providers.dart';
import '../../diagnosis/widgets/diagnosis_widgets.dart';
import '../providers/treatments_providers.dart';
import '../widgets/safety_widgets.dart';

/// Treatment plans from the user's diagnoses.
class TreatmentsScreen extends ConsumerWidget {
  const TreatmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plans = ref.watch(treatmentPlansProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.treatmentsTitle)),
      body: AsyncValueView<List<Diagnosis>>(
        value: plans,
        onRetry: () => ref.invalidate(diagnosisHistoryProvider),
        isEmpty: (items) => items.isEmpty,
        empty: EmptyView(
          icon: Icons.medication_outlined,
          title: l10n.treatmentsEmptyTitle,
          message: l10n.treatmentsEmptyMessage,
          actionLabel: l10n.diagnosisStart,
          onAction: context.goDiagnose,
        ),
        data: (items) => ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            const PageBody(child: SafetySummaryCard()),
            for (final diagnosis in items)
              PageBody(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: _PlanCard(diagnosis: diagnosis),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({required this.diagnosis});

  final Diagnosis diagnosis;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final treatments = diagnosis.treatments;
    final colors = context.colors;

    return AppCard(
      outlined: true,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => context.pushDiagnosisResult(diagnosis.id),
            child: Padding(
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
                        Text(
                          l10n.treatmentsFor(diagnosis.diseaseName(l10n)),
                          style: context.textTheme.titleSmall,
                        ),
                        Text(
                          '${formatters.date(diagnosis.createdAt)} · '
                          '${l10n.treatmentsMedicineCount(treatments.length)}',
                          style: context.textTheme.bodySmall?.copyWith(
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
          const Divider(),
          for (var i = 0; i < treatments.length; i++)
            ListTile(
              leading: Icon(Icons.medication_outlined, color: colors.tertiary),
              title: Text(treatments[i].name),
              subtitle: treatments[i].instructions == null
                  ? null
                  : Text(
                      treatments[i].instructions!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.pushTreatment(diagnosis.id, i),
            ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
