import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../models/diagnosis.dart';
import '../providers/diagnosis_providers.dart';
import '../widgets/diagnosis_widgets.dart';

/// All saved diagnoses on this device.
class DiagnosisHistoryScreen extends ConsumerWidget {
  const DiagnosisHistoryScreen({super.key});

  Future<void> _clearAll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.diagnosisClearHistoryConfirm,
      confirmLabel: l10n.diagnosisClearHistory,
      destructive: true,
      icon: Icons.delete_sweep_outlined,
    );
    if (confirmed) await ref.read(diagnosisHistoryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final history = ref.watch(diagnosisHistoryProvider);
    final hasItems = history.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.diagnosisHistoryTitle),
        actions: [
          if (hasItems)
            IconButton(
              tooltip: l10n.diagnosisClearHistory,
              onPressed: () => _clearAll(context, ref),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: AsyncValueView<List<Diagnosis>>(
        value: history,
        onRetry: () => ref.invalidate(diagnosisHistoryProvider),
        isEmpty: (items) => items.isEmpty,
        empty: EmptyView(
          icon: Icons.history_rounded,
          title: l10n.diagnosisHistoryEmptyTitle,
          message: l10n.diagnosisHistoryEmptyMessage,
          actionLabel: l10n.diagnosisStart,
          onAction: context.goDiagnose,
        ),
        data: (items) => ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final diagnosis = items[index];
            return PageBody(
              child: Dismissible(
                key: ValueKey(diagnosis.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.errorContainer,
                    borderRadius: AppRadius.lgAll,
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: context.colors.onErrorContainer,
                  ),
                ),
                confirmDismiss: (_) => showConfirmDialog(
                  context,
                  title: l10n.diagnosisDeleteConfirm,
                  confirmLabel: l10n.commonDelete,
                  destructive: true,
                ),
                onDismissed: (_) async {
                  await ref
                      .read(diagnosisHistoryProvider.notifier)
                      .remove(diagnosis.id);
                  if (context.mounted) {
                    showAppSnackBar(context, l10n.diagnosisDeleted);
                  }
                },
                child: DiagnosisTile(
                  diagnosis: diagnosis,
                  onTap: () => context.pushDiagnosisResult(diagnosis.id),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
