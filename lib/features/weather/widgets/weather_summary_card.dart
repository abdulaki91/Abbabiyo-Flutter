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
import '../models/weather_forecast.dart';
import '../providers/weather_providers.dart';

/// Compact weather card for the home dashboard (active farm).
/// Handles loading, no-farm and error states itself.
class WeatherSummaryCard extends ConsumerWidget {
  const WeatherSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final weather = ref.watch(selectedFarmWeatherProvider);

    return AnimatedSwitcher(
      duration: AppDurations.normal,
      child: switch (weather) {
        AsyncValue(hasValue: true, value: final forecast?) => _Summary(
          key: const ValueKey('data'),
          forecast: forecast,
        ),
        // While reloading (e.g. after the first farm is added) the previous
        // "no farm" result is kept, so check loading and errors before it.
        AsyncValue(isLoading: true) => const SkeletonCard(
          key: ValueKey('loading'),
          height: 168,
        ),
        AsyncValue(:final error?) => AppCard(
          key: const ValueKey('error'),
          outlined: true,
          child: ErrorView(
            error: error,
            compact: true,
            onRetry: () => ref.invalidate(selectedFarmWeatherProvider),
          ),
        ),
        AsyncValue(hasValue: true) => AppCard(
          key: const ValueKey('empty'),
          outlined: true,
          child: Row(
            children: [
              const IconBadge(icon: Icons.cloud_outlined, size: 48),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.weatherNoFarmTitle,
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.weatherNoFarmMessage,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton.tonal(
                      label: l10n.weatherAddFarm,
                      icon: Icons.add_location_alt_outlined,
                      onPressed: context.pushNewFarm,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _ => const SkeletonCard(key: ValueKey('loading'), height: 168),
      },
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({super.key, required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final current = forecast.current;
    final today = forecast.today;
    final textTheme = context.textTheme;
    final onSky = context.semanticColors.onWeatherGradient;
    final secondary = onSky.withValues(alpha: 0.85);

    return Semantics(
      button: true,
      label:
          '${l10n.weatherOpenDetails}: ${forecast.locationName}, '
          '${formatters.temperature(current.temperature)}, '
          '${current.condition.label(l10n)}',
      child: Material(
        borderRadius: AppRadius.xlAll,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: context.semanticColors.weatherGradient,
            ),
          ),
          child: InkWell(
            onTap: context.pushWeather,
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.place_rounded, size: 16, color: onSky),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            forecast.locationName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(color: onSky),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: secondary),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Text(
                          formatters.temperature(current.temperature),
                          style: textTheme.displayMedium?.copyWith(
                            color: onSky,
                            fontWeight: FontWeight.w300,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                current.condition.label(l10n),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  color: onSky,
                                ),
                              ),
                              if (today != null)
                                Text(
                                  l10n.weatherHighLow(
                                    formatters.temperature(
                                      today.maxTemperature,
                                    ),
                                    formatters.temperature(
                                      today.minTemperature,
                                    ),
                                  ),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: secondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          current.condition.icon(isDay: current.isDay),
                          size: 56,
                          color: onSky,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.lg,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (current.humidity case final humidity?)
                          _Chip(
                            icon: Icons.water_drop_outlined,
                            text:
                                '${l10n.weatherHumidity} ${formatters.percent(humidity)}',
                          ),
                        if (current.windSpeed case final wind?)
                          _Chip(
                            icon: Icons.air_rounded,
                            text: l10n.weatherWindSpeed(
                              wind.toStringAsFixed(0),
                            ),
                          ),
                        if (today?.precipitationProbability case final chance?)
                          _Chip(
                            icon: Icons.umbrella_outlined,
                            text:
                                '${l10n.weatherRainChance} ${formatters.percent(chance)}',
                          ),
                      ],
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

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final onSky = context.semanticColors.onWeatherGradient;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: onSky),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: context.textTheme.labelMedium?.copyWith(color: onSky),
        ),
      ],
    );
  }
}
