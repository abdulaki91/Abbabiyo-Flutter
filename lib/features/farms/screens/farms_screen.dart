import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../models/farm_location.dart';
import '../providers/farms_providers.dart';
import '../widgets/farm_tile.dart';

/// The user's farm locations; one of them is the active farm.
class FarmsScreen extends ConsumerWidget {
  const FarmsScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    FarmLocation farm,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.farmsDeleteTitle,
      message: l10n.farmsDeleteMessage(farm.name),
      confirmLabel: l10n.commonDelete,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(farmsProvider.notifier).remove(farm.id);
      if (context.mounted) {
        showAppSnackBar(context, l10n.farmsDeleted, type: SnackType.success);
      }
    } on Object catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  Future<void> _setActive(
    BuildContext context,
    WidgetRef ref,
    FarmLocation farm,
  ) async {
    await ref.read(selectedFarmIdProvider.notifier).select(farm.id);
    if (context.mounted) {
      showAppSnackBar(
        context,
        context.l10n.farmsActiveChanged(farm.name),
        type: SnackType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final farms = ref.watch(farmsProvider);
    final activeFarm = ref.watch(selectedFarmProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.farmsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: context.pushNewFarm,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(l10n.farmsAdd),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(farmsProvider.notifier).refresh(),
        child: AsyncValueView<List<FarmLocation>>(
          value: farms,
          onRetry: () => ref.invalidate(farmsProvider),
          loading: const _FarmsSkeleton(),
          isEmpty: (list) => list.isEmpty,
          empty: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: EmptyView(
                  icon: Icons.agriculture_outlined,
                  title: l10n.farmsEmptyTitle,
                  message: l10n.farmsEmptyMessage,
                  actionLabel: l10n.farmsAdd,
                  onAction: context.pushNewFarm,
                ),
              ),
            ),
          ),
          data: (list) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              PageBody(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: InfoBanner(
                    message: l10n.farmsActiveHint,
                    icon: Icons.wb_sunny_outlined,
                  ),
                ),
              ),
              for (final farm in list)
                PageBody(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: FarmTile(
                      farm: farm,
                      isActive: farm.id == activeFarm?.id,
                      onSetActive: () => _setActive(context, ref, farm),
                      onEdit: () => context.pushEditFarm(farm.id),
                      onDelete: () => _delete(context, ref, farm),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FarmsSkeleton extends StatelessWidget {
  const _FarmsSkeleton();

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: SkeletonScope(
          child: Column(
            children: [
              for (var i = 0; i < 3; i++)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.md),
                  child: Skeleton(height: 112, radius: AppRadius.lg),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
