import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'skeleton.dart';
import 'state_views.dart';

/// Renders an [AsyncValue] with consistent loading, error, empty and data
/// states, cross-fading between them.
///
/// While refreshing with previous data available, the data stays visible.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.loading,
    this.onRetry,
    this.isEmpty,
    this.empty,
    this.compact = false,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  /// Defaults to a [SkeletonList].
  final Widget? loading;
  final VoidCallback? onRetry;

  /// When it returns true for loaded data, [empty] is shown instead.
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  /// Use compact error views (inside sections/cards).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (value.hasValue) {
      final current = value.requireValue;
      child = (isEmpty?.call(current) ?? false) && empty != null
          ? empty!
          : data(current);
    } else if (value.hasError) {
      child = ErrorView(
        error: value.error,
        onRetry: onRetry,
        compact: compact,
      );
    } else {
      child = loading ?? const SkeletonList();
    }
    return AnimatedSwitcher(
      duration: AppDurations.normal,
      switchInCurve: AppDurations.curve,
      child: KeyedSubtree(key: ValueKey(_stateKey), child: child),
    );
  }

  String get _stateKey {
    if (value.hasValue) return 'data';
    if (value.hasError) return 'error';
    return 'loading';
  }
}
