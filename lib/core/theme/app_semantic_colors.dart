import 'package:material_ui/material_ui.dart';

/// Status colors that Material's [ColorScheme] has no roles for.
/// Access with `context.semanticColors`.
@immutable
final class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.severityLow,
    required this.severityMedium,
    required this.severityHigh,
    required this.weatherGradient,
    required this.onWeatherGradient,
    required this.brandGradient,
    required this.onBrandGradient,
    required this.cardShadow,
  });

  static const light = AppSemanticColors(
    success: Color(0xFF2E7D55),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD3EFDF),
    onSuccessContainer: Color(0xFF163B27),
    warning: Color(0xFF9A5800),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFE3C2),
    onWarningContainer: Color(0xFF2F1500),
    info: Color(0xFF3D6E9E),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFD6E6F6),
    onInfoContainer: Color(0xFF15314F),
    severityLow: Color(0xFF2E9E5E),
    severityMedium: Color(0xFFD08A00),
    severityHigh: Color(0xFFC62828),
    // Pastel sky and peach, with dark text (as in soft pastel designs).
    weatherGradient: [Color(0xFFDDEDFA), Color(0xFFB7D2EC)],
    onWeatherGradient: Color(0xFF1F3550),
    brandGradient: [Color(0xFFFFE6D7), Color(0xFFFBC4A6)],
    onBrandGradient: Color(0xFF4A2414),
    cardShadow: Color(0x249A5B3A),
  );

  static const dark = AppSemanticColors(
    success: Color(0xFF8CD9A4),
    onSuccess: Color(0xFF00391C),
    successContainer: Color(0xFF00532B),
    onSuccessContainer: Color(0xFFA7F5BE),
    warning: Color(0xFFFFB95C),
    onWarning: Color(0xFF4A2800),
    warningContainer: Color(0xFF6A3C00),
    onWarningContainer: Color(0xFFFFDCBC),
    info: Color(0xFF9FCAFF),
    onInfo: Color(0xFF003258),
    infoContainer: Color(0xFF00497D),
    onInfoContainer: Color(0xFFD3E4FF),
    severityLow: Color(0xFF8CD9A4),
    severityMedium: Color(0xFFFFB95C),
    severityHigh: Color(0xFFFF8A80),
    weatherGradient: [Color(0xFF1E3A5F), Color(0xFF0F2238)],
    onWeatherGradient: Color(0xFFFFFFFF),
    brandGradient: [Color(0xFF0F3D24), Color(0xFF1E5B37)],
    onBrandGradient: Color(0xFFFFFFFF),
    // Dark cards use an outline instead of a shadow.
    cardShadow: Color(0x00000000),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color severityLow;
  final Color severityMedium;
  final Color severityHigh;

  /// Sky gradient for weather hero cards, with [onWeatherGradient] text.
  final List<Color> weatherGradient;
  final Color onWeatherGradient;

  /// Brand gradient for hero headers, with [onBrandGradient] text.
  final List<Color> brandGradient;
  final Color onBrandGradient;

  /// Soft shadow under cards (transparent where cards are outlined).
  final Color cardShadow;

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? severityLow,
    Color? severityMedium,
    Color? severityHigh,
    List<Color>? weatherGradient,
    Color? onWeatherGradient,
    List<Color>? brandGradient,
    Color? onBrandGradient,
    Color? cardShadow,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      severityLow: severityLow ?? this.severityLow,
      severityMedium: severityMedium ?? this.severityMedium,
      severityHigh: severityHigh ?? this.severityHigh,
      weatherGradient: weatherGradient ?? this.weatherGradient,
      onWeatherGradient: onWeatherGradient ?? this.onWeatherGradient,
      brandGradient: brandGradient ?? this.brandGradient,
      onBrandGradient: onBrandGradient ?? this.onBrandGradient,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> mixAll(List<Color> a, List<Color> b) => [
      for (var i = 0; i < a.length && i < b.length; i++) mix(a[i], b[i]),
    ];
    return AppSemanticColors(
      success: mix(success, other.success),
      onSuccess: mix(onSuccess, other.onSuccess),
      successContainer: mix(successContainer, other.successContainer),
      onSuccessContainer: mix(onSuccessContainer, other.onSuccessContainer),
      warning: mix(warning, other.warning),
      onWarning: mix(onWarning, other.onWarning),
      warningContainer: mix(warningContainer, other.warningContainer),
      onWarningContainer: mix(onWarningContainer, other.onWarningContainer),
      info: mix(info, other.info),
      onInfo: mix(onInfo, other.onInfo),
      infoContainer: mix(infoContainer, other.infoContainer),
      onInfoContainer: mix(onInfoContainer, other.onInfoContainer),
      severityLow: mix(severityLow, other.severityLow),
      severityMedium: mix(severityMedium, other.severityMedium),
      severityHigh: mix(severityHigh, other.severityHigh),
      weatherGradient: mixAll(weatherGradient, other.weatherGradient),
      onWeatherGradient: mix(onWeatherGradient, other.onWeatherGradient),
      brandGradient: mixAll(brandGradient, other.brandGradient),
      onBrandGradient: mix(onBrandGradient, other.onBrandGradient),
      cardShadow: mix(cardShadow, other.cardShadow),
    );
  }
}
