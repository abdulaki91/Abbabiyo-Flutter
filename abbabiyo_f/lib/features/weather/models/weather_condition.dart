import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';

/// Weather condition derived from a WMO weather code (Open-Meteo).
enum WeatherCondition {
  clear,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  freezingDrizzle,
  rain,
  freezingRain,
  snow,
  rainShowers,
  snowShowers,
  thunderstorm,
  thunderstormHail,
  unknown;

  static WeatherCondition fromWmo(int? code) => switch (code) {
    0 => clear,
    1 => mainlyClear,
    2 => partlyCloudy,
    3 => overcast,
    45 || 48 => fog,
    51 || 53 || 55 => drizzle,
    56 || 57 => freezingDrizzle,
    61 || 63 || 65 => rain,
    66 || 67 => freezingRain,
    71 || 73 || 75 || 77 => snow,
    80 || 81 || 82 => rainShowers,
    85 || 86 => snowShowers,
    95 => thunderstorm,
    96 || 99 => thunderstormHail,
    _ => unknown,
  };

  bool get isWet => switch (this) {
    drizzle ||
    freezingDrizzle ||
    rain ||
    freezingRain ||
    rainShowers ||
    thunderstorm ||
    thunderstormHail => true,
    _ => false,
  };

  String label(AppLocalizations l10n) => switch (this) {
    clear => l10n.weatherClear,
    mainlyClear => l10n.weatherMainlyClear,
    partlyCloudy => l10n.weatherPartlyCloudy,
    overcast => l10n.weatherOvercast,
    fog => l10n.weatherFog,
    drizzle => l10n.weatherDrizzle,
    freezingDrizzle => l10n.weatherFreezingDrizzle,
    rain => l10n.weatherRain,
    freezingRain => l10n.weatherFreezingRain,
    snow => l10n.weatherSnow,
    rainShowers => l10n.weatherRainShowers,
    snowShowers => l10n.weatherSnowShowers,
    thunderstorm => l10n.weatherThunderstorm,
    thunderstormHail => l10n.weatherThunderstormHail,
    unknown => l10n.weatherUnknown,
  };

  IconData icon({bool isDay = true}) => switch (this) {
    clear => isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
    mainlyClear => isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
    partlyCloudy =>
      isDay ? Icons.wb_cloudy_outlined : Icons.nights_stay_outlined,
    overcast => Icons.cloud_rounded,
    fog => Icons.foggy,
    drizzle || freezingDrizzle => Icons.grain_rounded,
    rain || freezingRain || rainShowers => Icons.water_drop_rounded,
    snow || snowShowers => Icons.ac_unit_rounded,
    thunderstorm || thunderstormHail => Icons.thunderstorm_rounded,
    unknown => Icons.help_outline_rounded,
  };
}
