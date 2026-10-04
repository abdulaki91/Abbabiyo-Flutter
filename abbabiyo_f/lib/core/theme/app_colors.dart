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

  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1E7B47),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFC9F0D6),
    onPrimaryContainer: Color(0xFF00210F),
    secondary: Color(0xFF4E6355),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD0E8D6),
    onSecondaryContainer: Color(0xFF0B1F14),
    tertiary: Color(0xFF835C00),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFDEA6),
    onTertiaryContainer: Color(0xFF291800),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF7FAF5),
    onSurface: Color(0xFF191C19),
    onSurfaceVariant: Color(0xFF414941),
    outline: Color(0xFF717970),
    outlineVariant: Color(0xFFC1C9BF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF1F5EF),
    surfaceContainer: Color(0xFFEBEFE9),
    surfaceContainerHigh: Color(0xFFE5E9E3),
    surfaceContainerHighest: Color(0xFFDFE4DD),
    inverseSurface: Color(0xFF2E312E),
    onInverseSurface: Color(0xFFEFF1EC),
    inversePrimary: Color(0xFF8CD9A4),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFF1E7B47),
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
