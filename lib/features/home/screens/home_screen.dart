import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/update/update_widgets.dart';
import '../../../core/widgets/layout.dart';
import '../../calculator/widgets/calculator_shortcut_card.dart';
import '../../community/providers/community_providers.dart';
import '../../farms/providers/farms_providers.dart';
import '../../weather/providers/weather_providers.dart';
import '../../weather/widgets/weather_summary_card.dart';
import '../providers/home_providers.dart';
import '../widgets/home_header.dart';
import '../widgets/quick_actions.dart';
import '../widgets/recent_activity_section.dart';
import '../widgets/recommendations_section.dart';

/// Home dashboard (tab root).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    final farm = ref.read(selectedFarmProvider).value;
    if (farm != null) ref.invalidate(weatherForecastProvider(farm));
    ref
      ..invalidate(farmsProvider)
      ..invalidate(farmRecommendationsProvider)
      ..invalidate(myPostsProvider);
    try {
      await ref.read(selectedFarmWeatherProvider.future);
    } on Object {
      // Errors are shown by the sections.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            children: [
              PageBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const HomeHeader(),
                    const SizedBox(height: AppSpacing.xl),
                    const UpdateAvailableBanner(),
                    const WeatherSummaryCard(),
                    SectionHeader(title: context.l10n.homeQuickActions),
                    const QuickActionsGrid(),
                    const SizedBox(height: AppSpacing.md),
                    const CalculatorShortcutCard(),
                    const RecommendationsSection(),
                    const RecentActivitySection(),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
