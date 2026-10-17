import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_semantic_colors.dart';
import 'app_spacing.dart';

/// Light and dark [ThemeData] for AbbAbiyo (Material 3).
abstract final class AppTheme {
  static ThemeData get light =>
      _build(AppColors.lightScheme, AppSemanticColors.light);

  static ThemeData get dark =>
      _build(AppColors.darkScheme, AppSemanticColors.dark);

  static ThemeData _build(ColorScheme scheme, AppSemanticColors semantic) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    // ThemeData.textTheme only carries colors; sizes are added when the theme
    // is localized. Component themes below need full styles, so start from
    // the Material 3 size geometry.
    final geometry = Typography.material2021(colorScheme: scheme).englishLike;
    final text = _textTheme(geometry.merge(base.textTheme), scheme);
    final isDark = scheme.brightness == Brightness.dark;
    // Shapes are shared by both themes: soft, rounded cards and pill
    // buttons. Light surfaces are white on cream with soft shadows (see
    // AppCard); dark surfaces keep their tonal colors and outlines.
    const pill = StadiumBorder();

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [semantic],
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surfaceTint,
        elevation: 0,
        scrolledUnderElevation: isDark ? 2 : 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: isDark
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: pill,
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: pill,
          backgroundColor: isDark ? null : scheme.surfaceContainerLowest,
          side: BorderSide(
            color: isDark ? scheme.outlineVariant : scheme.outline,
          ),
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: pill,
          textStyle: text.labelLarge,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: pill,
          backgroundColor: isDark ? null : scheme.surfaceContainerLowest,
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.6)
            : scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        errorMaxLines: 3,
        helperMaxLines: 3,
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
        side: isDark
            ? BorderSide(color: scheme.outlineVariant)
            : BorderSide.none,
        backgroundColor: isDark ? null : scheme.surfaceContainer,
        selectedColor: scheme.primaryContainer,
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      // Main navigation. Dark: the brand colors (navy + gold, like the logo).
      // Light: a white dock with a coral pill. Read by AppNavigationBar and
      // NavigationRail.
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: isDark
            ? AppColors.brandNavy
            : scheme.surfaceContainerLowest,
        indicatorColor: isDark ? AppColors.brandGold : scheme.primary,
        shadowColor: isDark ? AppColors.brandNavy : scheme.shadow,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? (isDark ? AppColors.brandNavy : scheme.onPrimary)
                : (isDark ? _navUnselected : scheme.onSurfaceVariant),
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontSize: 11.5,
            letterSpacing: 0.2,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isDark ? AppColors.brandGold : scheme.primary)
                : (isDark ? _navUnselected : scheme.onSurfaceVariant),
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark
            ? AppColors.brandNavy
            : scheme.surfaceContainerLowest,
        indicatorColor: isDark ? AppColors.brandGold : scheme.primary,
        selectedIconTheme: IconThemeData(
          color: isDark ? AppColors.brandNavy : scheme.onPrimary,
        ),
        unselectedIconTheme: IconThemeData(
          color: isDark ? _navUnselected : scheme.onSurfaceVariant,
        ),
        selectedLabelTextStyle: text.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.brandGold : scheme.primary,
        ),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(
          color: isDark ? _navUnselected : scheme.onSurfaceVariant,
        ),
        labelType: NavigationRailLabelType.all,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: isDark ? 2 : 4,
        highlightElevation: isDark ? 4 : 6,
        shape: pill,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerLowest,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xxlAll),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: text.bodyLarge?.copyWith(color: scheme.onSurface),
        subtitleTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
        circularTrackColor: Colors.transparent,
      ),
    );
  }

  /// Unselected icons and labels on the navy navigation surfaces.
  static const _navUnselected = Color(0xB3FFFFFF);

  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    TextStyle? weight(TextStyle? style, FontWeight w) =>
        style?.copyWith(fontWeight: w);
    return base
        .copyWith(
          displaySmall: weight(base.displaySmall, FontWeight.w600),
          headlineLarge: weight(base.headlineLarge, FontWeight.w700),
          headlineMedium: weight(base.headlineMedium, FontWeight.w700),
          headlineSmall: weight(base.headlineSmall, FontWeight.w600),
          titleLarge: weight(base.titleLarge, FontWeight.w600),
          titleMedium: weight(base.titleMedium, FontWeight.w600),
          titleSmall: weight(base.titleSmall, FontWeight.w600),
          labelLarge: weight(base.labelLarge, FontWeight.w600),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
  }
}
