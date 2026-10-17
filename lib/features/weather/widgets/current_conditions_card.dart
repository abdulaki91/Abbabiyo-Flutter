import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../models/weather_forecast.dart';

/// Hero card with the current conditions on a sky gradient.
class CurrentConditionsCard extends ConsumerWidget {
  const CurrentConditionsCard({super.key, required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final current = forecast.current;
    final today = forecast.today;
    final textTheme = context.textTheme;
    final onSky = context.semanticColors.onWeatherGradient;

    return Semantics(
      container: true,
      label:
          '${forecast.locationName}, ${formatters.temperature(current.temperature)}, '
          '${current.condition.label(l10n)}',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.xlAll,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: context.semanticColors.weatherGradient,
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.place_rounded, color: onSky, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      forecast.locationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(color: onSky),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatters.temperature(current.temperature),
                          style: textTheme.displayLarge?.copyWith(
                            color: onSky,
                            fontWeight: FontWeight.w300,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          current.condition.label(l10n),
                          style: textTheme.titleLarge?.copyWith(color: onSky),
                        ),
                        if (current.apparentTemperature case final feels?)
                          Text(
                            l10n.weatherFeelsLike(
                              formatters.temperature(feels),
                            ),
                            style: textTheme.bodyMedium?.copyWith(
                              color: onSky.withValues(alpha: 0.85),
                            ),
                          ),
                        if (today != null)
                          Text(
                            l10n.weatherHighLow(
                              formatters.temperature(today.maxTemperature),
                              formatters.temperature(today.minTemperature),
                            ),
                            style: textTheme.bodyMedium?.copyWith(
                              color: onSky.withValues(alpha: 0.85),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    current.condition.icon(isDay: current.isDay),
                    size: 88,
                    color: onSky.withValues(alpha: 0.95),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: context.isDarkMode ? 0.16 : 0.5,
                  ),
                  borderRadius: AppRadius.lgAll,
                ),
                child: Row(
                  children: [
                    _Metric(
                      icon: Icons.water_drop_outlined,
                      label: l10n.weatherHumidity,
                      value: current.humidity == null
                          ? '—'
                          : formatters.percent(current.humidity!),
                    ),
                    _Metric(
                      icon: Icons.air_rounded,
                      label: l10n.weatherWind,
                      value: current.windSpeed == null
                          ? '—'
                          : l10n.weatherWindSpeed(
                              current.windSpeed!.toStringAsFixed(0),
                            ),
                      direction: current.windDirection,
                    ),
                    _Metric(
                      icon: Icons.umbrella_outlined,
                      label: l10n.weatherRainfall,
                      value: l10n.weatherMillimeters(
                        (today?.precipitationSum ?? current.precipitation ?? 0)
                            .toStringAsFixed(1),
                      ),
                    ),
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

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.label,
    required this.value,
    this.direction,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Wind direction in degrees (shows a rotated arrow).
  final double? direction;

  @override
  Widget build(BuildContext context) {
    final onSky = context.semanticColors.onWeatherGradient;
    final textTheme = context.textTheme;
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: onSky),
              if (direction != null) ...[
                const SizedBox(width: 2),
                Transform.rotate(
                  // Arrow points where the wind blows to.
                  angle: (direction! + 180) * math.pi / 180,
                  child: Icon(Icons.navigation_rounded, size: 14, color: onSky),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(color: onSky),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: onSky.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
