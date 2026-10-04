import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/ethiopian_calendar.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/layout.dart';
import '../models/weather_forecast.dart';

/// Horizontal list of the next hours.
class HourlyForecastStrip extends ConsumerWidget {
  const HourlyForecastStrip({super.key, required this.hours});

  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return SizedBox(
      height: 120 * textScale.clamp(1.0, 1.4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: PageBody.gutterOf(context)),
        itemCount: hours.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final hour = hours[index];
          final chance = hour.precipitationProbability;
          return Container(
            width: 68,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: index == 0
                  ? colors.primaryContainer
                  : colors.surfaceContainerLow,
              borderRadius: AppRadius.lgAll,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  index == 0 ? l10n.weatherNow : formatters.time(hour.time),
                  style: context.textTheme.labelMedium,
                ),
                Icon(
                  hour.condition.icon(
                    isDay: hour.time.hour >= 6 && hour.time.hour < 19,
                  ),
                ),
                Text(
                  formatters.temperature(hour.temperature),
                  style: context.textTheme.titleSmall,
                ),
                Text(
                  chance == null ? '' : formatters.percent(chance),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.semanticColors.info,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// One day of the daily forecast with a min–max temperature bar.
class DailyForecastTile extends ConsumerWidget {
  const DailyForecastTile({
    super.key,
    required this.day,
    required this.rangeMin,
    required this.rangeMax,
  });

  final DailyForecast day;

  /// Lowest/highest temperatures across the whole list, for the bar scale.
  final double rangeMin;
  final double rangeMax;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final offset = DateTime(
      day.date.year,
      day.date.month,
      day.date.day,
    ).difference(today).inDays;
    final dayName = switch (offset) {
      0 => l10n.timeToday,
      1 => l10n.timeTomorrow,
      _ => formatters.weekday(day.date),
    };
    final rain = day.precipitationSum ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall,
                ),
                Text(
                  formatters.shortDate(day.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: day.condition.label(l10n),
            child: Icon(day.condition.icon(), color: colors.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 56,
            child: rain >= 0.1
                ? Text(
                    l10n.weatherMillimeters(
                      rain.toStringAsFixed(rain >= 10 ? 0 : 1),
                    ),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.semanticColors.info,
                    ),
                  )
                : null,
          ),
          SizedBox(
            width: 36,
            child: Text(
              formatters.temperature(day.minTemperature),
              textAlign: TextAlign.end,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _TemperatureRangeBar(
              min: day.minTemperature,
              max: day.maxTemperature,
              rangeMin: rangeMin,
              rangeMax: rangeMax,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 36,
            child: Text(
              formatters.temperature(day.maxTemperature),
              style: context.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _TemperatureRangeBar extends StatelessWidget {
  const _TemperatureRangeBar({
    required this.min,
    required this.max,
    required this.rangeMin,
    required this.rangeMax,
  });

  final double min;
  final double max;
  final double rangeMin;
  final double rangeMax;

  @override
  Widget build(BuildContext context) {
    final span = (rangeMax - rangeMin).abs() < 0.1 ? 1.0 : rangeMax - rangeMin;
    final start = ((min - rangeMin) / span).clamp(0.0, 1.0);
    final end = ((max - rangeMin) / span).clamp(start, 1.0);
    final semantic = context.semanticColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Container(
          height: 6,
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHighest,
            borderRadius: AppRadius.pillAll,
          ),
          child: Stack(
            children: [
              Positioned(
                left: width * start,
                width: (width * (end - start)).clamp(6.0, width),
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillAll,
                    gradient: LinearGradient(
                      colors: [semantic.info, semantic.warning],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Current Ethiopian season with a short farming tip.
class SeasonCard extends StatelessWidget {
  const SeasonCard({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final season = EthiopianSeason.fromDate(date);
    final tip = switch (season) {
      EthiopianSeason.bega => l10n.weatherSeasonTipBega,
      EthiopianSeason.belg => l10n.weatherSeasonTipBelg,
      EthiopianSeason.kiremt => l10n.weatherSeasonTipKiremt,
      EthiopianSeason.meher => l10n.weatherSeasonTipMeher,
    };
    final colors = context.colors;
    return AppCard(
      color: colors.tertiaryContainer,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(season.icon, color: colors.onTertiaryContainer, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.seasonCurrent,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.onTertiaryContainer,
                  ),
                ),
                Text(
                  season.label(l10n),
                  style: context.textTheme.titleMedium?.copyWith(
                    color: colors.onTertiaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  tip,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.onTertiaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
