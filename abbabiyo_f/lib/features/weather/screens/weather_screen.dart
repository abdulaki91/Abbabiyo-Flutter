import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../farms/models/farm_location.dart';
import '../../farms/providers/farms_providers.dart';
import '../models/weather_forecast.dart';
import '../providers/weather_providers.dart';
import '../widgets/current_conditions_card.dart';
import '../widgets/forecast_widgets.dart';

/// Detailed weather for the user's farms.
class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final farms = ref.watch(farmsProvider);
    final selected = ref.watch(selectedFarmProvider);

    final Widget body;
    if (farms.hasError && !farms.hasValue) {
      body = ErrorView(
        error: farms.error,
        onRetry: () => ref.invalidate(farmsProvider),
      );
    } else if (!farms.hasValue || !selected.hasValue) {
      body = const _WeatherSkeleton();
    } else if (selected.value == null) {
      body = EmptyView(
        icon: Icons.cloud_outlined,
        title: l10n.weatherNoFarmTitle,
        message: l10n.weatherNoFarmMessage,
        actionLabel: l10n.weatherAddFarm,
        onAction: context.pushNewFarm,
      );
    } else {
      body = _FarmWeather(
        farms: farms.requireValue,
        farm: selected.requireValue!,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.weatherTitle),
        actions: [
          AppIconButton(
            icon: Icons.agriculture_outlined,
            tooltip: l10n.weatherManageFarms,
            onPressed: context.pushFarms,
          ),
        ],
      ),
      body: AnimatedSwitcher(duration: AppDurations.normal, child: body),
    );
  }
}

class _FarmWeather extends ConsumerWidget {
  const _FarmWeather({required this.farms, required this.farm});

  final List<FarmLocation> farms;
  final FarmLocation farm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecast = ref.watch(weatherForecastProvider(farm));

    Future<void> refresh() async {
      ref.invalidate(weatherForecastProvider(farm));
      await ref
          .read(weatherForecastProvider(farm).future)
          .catchError((_) => forecast.requireValue);
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (farms.length > 1)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: PageBody.gutterOf(context),
                    vertical: AppSpacing.sm,
                  ),
                  itemCount: farms.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = farms[index];
                    return ChoiceChip(
                      label: Text(item.name),
                      avatar: const Icon(Icons.agriculture_outlined, size: 18),
                      // The selected color is enough; a checkmark would cover
                      // the avatar icon.
                      showCheckmark: false,
                      selected: item.id == farm.id,
                      onSelected: (_) => ref
                          .read(selectedFarmIdProvider.notifier)
                          .select(item.id),
                    );
                  },
                ),
              ),
            ),
          ...switch (forecast) {
            AsyncValue(hasValue: true, :final value?) => _forecastSlivers(
              context,
              ref,
              value,
            ),
            AsyncValue(:final error?) => [
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(error: error, onRetry: refresh),
              ),
            ],
            _ => [const SliverToBoxAdapter(child: _WeatherSkeleton())],
          },
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _forecastSlivers(
    BuildContext context,
    WidgetRef ref,
    WeatherForecast forecast,
  ) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final daily = forecast.daily;
    final rangeMin = daily.isEmpty
        ? 0.0
        : daily.map((d) => d.minTemperature).reduce((a, b) => a < b ? a : b);
    final rangeMax = daily.isEmpty
        ? 1.0
        : daily.map((d) => d.maxTemperature).reduce((a, b) => a > b ? a : b);

    return [
      SliverPageBody(
        vertical: AppSpacing.sm,
        sliver: SliverList.list(
          children: [
            CurrentConditionsCard(forecast: forecast),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                l10n.commonUpdatedAt(formatters.relative(forecast.fetchedAt)),
                textAlign: TextAlign.end,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            if (forecast.hourly.isNotEmpty)
              SectionHeader(title: l10n.weatherNext24Hours),
          ],
        ),
      ),
      if (forecast.hourly.isNotEmpty)
        SliverToBoxAdapter(child: HourlyForecastStrip(hours: forecast.hourly)),
      SliverPageBody(
        sliver: SliverList.list(
          children: [
            if (daily.isNotEmpty) ...[
              SectionHeader(title: l10n.weatherDailyForecast(daily.length)),
              AppCard(
                outlined: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < daily.length; i++) ...[
                      if (i > 0) const Divider(),
                      DailyForecastTile(
                        day: daily[i],
                        rangeMin: rangeMin,
                        rangeMax: rangeMax,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            SeasonCard(date: DateTime.now()),
          ],
        ),
      ),
    ];
  }
}

class _WeatherSkeleton extends StatelessWidget {
  const _WeatherSkeleton();

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: SkeletonScope(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              const Skeleton(height: 260, radius: AppRadius.xl),
              const SizedBox(height: AppSpacing.xxl),
              const Skeleton(height: 18, width: 160),
              const SizedBox(height: AppSpacing.md),
              const Skeleton(height: 110, radius: AppRadius.lg),
              const SizedBox(height: AppSpacing.xxl),
              for (var i = 0; i < 4; i++) ...[
                const Skeleton(height: 40),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
