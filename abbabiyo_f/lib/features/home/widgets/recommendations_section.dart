import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../farms/providers/farms_providers.dart';
import '../models/farm_recommendations.dart';
import '../providers/home_providers.dart';

/// AI farming recommendations for the active farm.
class RecommendationsSection extends ConsumerWidget {
  const RecommendationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recommendations = ref.watch(farmRecommendationsProvider);
    final farm = ref.watch(selectedFarmProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: SectionHeader(title: l10n.homeRecommendations)),
            StatusChip(
              icon: Icons.auto_awesome_rounded,
              label: l10n.homeAiGenerated,
              backgroundColor: context.colors.primaryContainer,
              foregroundColor: context.colors.onPrimaryContainer,
            ),
          ],
        ),
        if (farm != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              l10n.homeRecommendationsFor(farm.name),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        AnimatedSwitcher(
          duration: AppDurations.normal,
          child: switch (recommendations) {
            AsyncValue(hasValue: true, value: final value?) =>
              value.tips.isEmpty
                  ? Text(
                      l10n.homeRecommendationsEmpty,
                      key: const ValueKey('empty'),
                    )
                  : _Tips(key: const ValueKey('tips'), recommendations: value),
            // While reloading (e.g. after the first farm is added) the
            // previous "no farm" result is kept, so check loading and errors
            // before it.
            AsyncValue(isLoading: true) => const _TipsLoading(
              key: ValueKey('loading'),
            ),
            AsyncValue(:final error?) => AppCard(
              key: const ValueKey('error'),
              outlined: true,
              child: ErrorView(
                error: error,
                compact: true,
                onRetry: () => ref.invalidate(farmRecommendationsProvider),
              ),
            ),
            AsyncValue(hasValue: true) => AppCard(
              key: const ValueKey('no-farm'),
              outlined: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.homeRecommendationsNoFarm),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.tonal(
                    label: l10n.weatherAddFarm,
                    icon: Icons.add_location_alt_outlined,
                    onPressed: context.pushNewFarm,
                  ),
                ],
              ),
            ),
            _ => const _TipsLoading(key: ValueKey('loading')),
          },
        ),
      ],
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips({super.key, required this.recommendations});

  final FarmRecommendations recommendations;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tips = recommendations.tips;
    return Column(
      children: [
        for (var i = 0; i < tips.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              outlined: true,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(tips[i], style: context.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _TipsLoading extends StatelessWidget {
  const _TipsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.homeRecommendationsLoading,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SkeletonScope(
          child: Column(
            children: [
              for (var i = 0; i < 3; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Skeleton(height: 56, radius: AppRadius.lg),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
