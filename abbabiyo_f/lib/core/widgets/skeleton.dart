import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import '../utils/extensions.dart';

/// Provides one shared shimmer animation to all [Skeleton]s below it.
class SkeletonScope extends StatefulWidget {
  const SkeletonScope({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonScope> createState() => _SkeletonScopeState();
}

class _SkeletonScopeState extends State<SkeletonScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.commonLoading,
      child: ExcludeSemantics(
        child: _ShimmerProgress(
          animation: _controller,
          child: widget.child,
        ),
      ),
    );
  }
}

class _ShimmerProgress extends InheritedNotifier<Animation<double>> {
  const _ShimmerProgress({
    required Animation<double> animation,
    required super.child,
  }) : super(notifier: animation);

  static double? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_ShimmerProgress>()
      ?.notifier
      ?.value;
}

/// A rounded placeholder block that shimmers while content loads.
/// Wrap groups of skeletons in a [SkeletonScope].
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
    this.circle = false,
  });

  const Skeleton.circle({super.key, required double size})
    : width = size,
      height = size,
      radius = 0,
      circle = true;

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final base = context.colors.surfaceContainerHighest;
    final highlight = context.colors.surfaceContainerLow;
    final t = _ShimmerProgress.of(context) ?? 0;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(-1 - 2 + 4 * t, 0),
          end: Alignment(1 - 2 + 4 * t, 0),
          colors: [base, highlight, base],
          stops: const [0.25, 0.5, 0.75],
        ),
      ),
    );
  }
}

/// Generic list-tile shaped skeletons (avatar + two lines).
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemCount = 5,
    this.showAvatar = true,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final bool showAvatar;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: ListView.separated(
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
        itemBuilder: (_, _) => Row(
          children: [
            if (showAvatar) ...[
              const Skeleton.circle(size: 44),
              const SizedBox(width: AppSpacing.md),
            ],
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(height: 14),
                  SizedBox(height: AppSpacing.sm),
                  FractionallySizedBox(
                    widthFactor: 0.6,
                    child: Skeleton(height: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card-shaped skeleton block.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.height = 120});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: Skeleton(height: height, radius: AppRadius.lg),
    );
  }
}
