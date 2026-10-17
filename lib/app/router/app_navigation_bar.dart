import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// One tab of [AppNavigationBar].
typedef AppNavDestination = ({
  String label,
  IconData icon,
  IconData selectedIcon,
});

/// The phone navigation bar: a floating rounded dock with a pill that slides
/// to the selected tab. Colors and text styles come from
/// [NavigationBarThemeData] (see `AppTheme`).
///
/// Every tab keeps its label visible; long labels shrink to fit.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _radius = 26.0;
  static const _pillSize = Size(56, 32);
  static const _pillTop = 10.0;
  static const _duration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final theme = NavigationBarTheme.of(context);
    final background = theme.backgroundColor ?? const Color(0xFF192139);
    final pillColor = theme.indicatorColor ?? const Color(0xFFE0A64B);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(background, Colors.white, 0.07)!, background],
          ),
          // Dark: a navy dock with a faint light edge. Light: a white dock
          // that floats on a soft warm shadow.
          border: isDark
              ? Border.all(color: Colors.white.withValues(alpha: 0.12))
              : null,
          boxShadow: [
            BoxShadow(
              color: (theme.shadowColor ?? background).withValues(
                alpha: isDark ? 0.5 : 0.16,
              ),
              blurRadius: isDark ? 24 : 28,
              spreadRadius: isDark ? 0 : -4,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SizedBox(
          height: theme.height ?? 68,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / destinations.length;
              return Stack(
                children: [
                  // The pill slides behind the selected icon.
                  AnimatedPositioned(
                    duration: _duration,
                    curve: Curves.easeOutBack,
                    top: _pillTop,
                    left:
                        itemWidth * selectedIndex +
                        (itemWidth - _pillSize.width) / 2,
                    width: _pillSize.width,
                    height: _pillSize.height,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: pillColor,
                        borderRadius: AppRadius.pillAll,
                        boxShadow: [
                          BoxShadow(
                            color: pillColor.withValues(alpha: 0.45),
                            blurRadius: 14,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < destinations.length; i++)
                        Expanded(
                          child: _NavItem(
                            destination: destinations[i],
                            selected: i == selectedIndex,
                            theme: theme,
                            pillSize: _pillSize,
                            pillTop: _pillTop,
                            duration: _duration,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              onSelected(i);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.theme,
    required this.pillSize,
    required this.pillTop,
    required this.duration,
    required this.onTap,
  });

  final AppNavDestination destination;
  final bool selected;
  final NavigationBarThemeData theme;
  final Size pillSize;
  final double pillTop;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final states = {if (selected) WidgetState.selected};
    final iconTheme = theme.iconTheme?.resolve(states);
    final labelStyle = theme.labelTextStyle?.resolve(states);
    final splash = (theme.indicatorColor ?? Colors.white).withValues(
      alpha: 0.16,
    );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onTap,
          containedInkWell: false,
          radius: 36,
          splashColor: splash,
          highlightColor: Colors.transparent,
          child: Column(
            children: [
              SizedBox(height: pillTop),
              SizedBox.fromSize(
                size: pillSize,
                child: Center(
                  child: AnimatedScale(
                    scale: selected ? 1.08 : 1,
                    duration: duration,
                    curve: Curves.easeOutBack,
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: iconTheme?.color),
                      duration: duration,
                      builder: (_, color, _) => Icon(
                        selected ? destination.selectedIcon : destination.icon,
                        size: iconTheme?.size ?? 24,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  style: labelStyle ?? const TextStyle(),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      // Follows the user's text size, up to what fits the bar.
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
