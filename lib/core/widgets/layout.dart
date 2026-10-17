import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../utils/extensions.dart';

/// Constrains page content to a readable width on tablets and applies the
/// standard horizontal gutter.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.child,
    this.padding,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  final Widget child;

  /// Overrides the default horizontal gutter.
  final EdgeInsetsGeometry? padding;
  final double maxWidth;

  static double gutterOf(BuildContext context) =>
      context.screenWidth >= AppBreakpoints.compact
      ? AppSpacing.pageGutterWide
      : AppSpacing.pageGutter;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding:
              padding ?? EdgeInsets.symmetric(horizontal: gutterOf(context)),
          child: child,
        ),
      ),
    );
  }
}

/// Sliver version of [PageBody] for CustomScrollViews.
class SliverPageBody extends StatelessWidget {
  const SliverPageBody({super.key, required this.sliver, this.vertical = 0});

  final Widget sliver;
  final double vertical;

  @override
  Widget build(BuildContext context) {
    final width = context.screenWidth;
    final gutter = PageBody.gutterOf(context);
    final extra = width > AppSpacing.maxContentWidth + 2 * gutter
        ? (width - AppSpacing.maxContentWidth) / 2
        : gutter;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: extra, vertical: vertical),
      sliver: sliver,
    );
  }
}

/// Title row for a page section with an optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.only(
      top: AppSpacing.xxl,
      bottom: AppSpacing.md,
    ),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.textTheme.titleMedium),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Surface card with optional tap ripple.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    this.outlined = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool outlined;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    // Dark: tonal or outlined cards. Light: white cards floating on the cream
    // background with a soft shadow (outlined cards look the same).
    final bordered = outlined && isDark;
    Widget card = Card(
      color: color ?? (bordered ? colors.surface : null),
      shape: bordered
          ? RoundedRectangleBorder(
              borderRadius: AppRadius.xlAll,
              side: BorderSide(color: colors.outlineVariant),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (!isDark) {
      card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.xlAll,
          boxShadow: softShadow(context),
        ),
        child: card,
      );
    }
    if (semanticLabel == null) return card;
    return Semantics(button: onTap != null, label: semanticLabel, child: card);
  }

  /// The soft shadow under light-theme cards (none in the dark theme).
  static List<BoxShadow> softShadow(BuildContext context) {
    final color = context.semanticColors.cardShadow;
    if (color.a == 0) return const [];
    return [
      BoxShadow(
        color: color,
        blurRadius: 24,
        spreadRadius: -6,
        offset: const Offset(0, 10),
      ),
    ];
  }
}

/// Small rounded label (status, tags, counts).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final foreground = foregroundColor ?? context.colors.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.colors.secondaryContainer,
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
