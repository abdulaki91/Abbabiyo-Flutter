import 'package:material_ui/material_ui.dart';

/// Brand colors and the Material 3 color schemes.
///
/// Feature code must use `Theme.of(context).colorScheme` roles or
/// `context.semanticColors`, never these constants directly (except brand
/// surfaces such as the splash backdrop).
abstract final class AppColors {
  /// Navy of the AbbAbiyo logo backdrop.
  static const brandNavy = Color(0xFF192139);

  /// Gold of the AbbAbiyo monogram.
  static const brandGold = Color(0xFFE0A64B);

  /// Leaf green, the primary UI color.
  static const brandGreen = Color(0xFF1E7B47);

  /// Soft pastel light theme: warm cream background, white cards, coral
  /// accent with mint (farm, success) and sky blue (weather, info).
  /// Text colors keep at least 4.5:1 contrast on their backgrounds.
  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFB9522D),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDCCB),
    onPrimaryContainer: Color(0xFF5C2611),
    secondary: Color(0xFF3F7D5C),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD3EFDF),
    onSecondaryContainer: Color(0xFF163B27),
    tertiary: Color(0xFF3D6E9E),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFD6E6F6),
    onTertiaryContainer: Color(0xFF15314F),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFFFF8F3),
    onSurface: Color(0xFF3B2E2A),
    onSurfaceVariant: Color(0xFF75655E),
    outline: Color(0xFFA08E86),
    outlineVariant: Color(0xFFEEDDD3),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFF3EC),
    surfaceContainer: Color(0xFFFCEDE4),
    surfaceContainerHigh: Color(0xFFF7E6DC),
    surfaceContainerHighest: Color(0xFFF2DFD4),
    inverseSurface: Color(0xFF3B2E2A),
    onInverseSurface: Color(0xFFFFF1EA),
    inversePrimary: Color(0xFFFFB596),
    shadow: Color(0xFF7A4A30),
    scrim: Color(0xFF000000),
    // No Material tint over raised surfaces: cards stay pure white.
    surfaceTint: Color(0x00000000),
  );

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8CD9A4),
    onPrimary: Color(0xFF00391C),
    primaryContainer: Color(0xFF00532B),
    onPrimaryContainer: Color(0xFFA7F5BE),
    secondary: Color(0xFFB4CCBA),
    onSecondary: Color(0xFF203528),
    secondaryContainer: Color(0xFF364B3D),
    onSecondaryContainer: Color(0xFFD0E8D6),
    tertiary: Color(0xFFF2BD5C),
    onTertiary: Color(0xFF452B00),
    tertiaryContainer: Color(0xFF634000),
    onTertiaryContainer: Color(0xFFFFDEA6),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF111411),
    onSurface: Color(0xFFE1E3DE),
    onSurfaceVariant: Color(0xFFC1C9BF),
    outline: Color(0xFF8B9389),
    outlineVariant: Color(0xFF414941),
    surfaceContainerLowest: Color(0xFF0C0F0C),
    surfaceContainerLow: Color(0xFF191C19),
    surfaceContainer: Color(0xFF1D201D),
    surfaceContainerHigh: Color(0xFF282B27),
    surfaceContainerHighest: Color(0xFF323632),
    inverseSurface: Color(0xFFE1E3DE),
    onInverseSurface: Color(0xFF2E312E),
    inversePrimary: Color(0xFF1E7B47),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFF8CD9A4),
  );
}
