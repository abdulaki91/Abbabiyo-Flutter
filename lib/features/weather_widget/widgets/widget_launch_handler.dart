import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../providers/weather_widget_providers.dart';

/// Opens the weather screen when the farmer taps the home screen widget.
/// Placed in the signed-in shell, so a cold start lands on the dashboard
/// with the weather screen above it.
class WidgetLaunchHandler extends ConsumerStatefulWidget {
  const WidgetLaunchHandler({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<WidgetLaunchHandler> createState() =>
      _WidgetLaunchHandlerState();
}

class _WidgetLaunchHandlerState extends ConsumerState<WidgetLaunchHandler> {
  /// The launch link stays on the activity, so it is handled once per run
  /// (not again after signing out and in).
  static var _initialLaunchHandled = false;

  StreamSubscription<Uri?>? _launches;

  @override
  void initState() {
    super.initState();
    final store = ref.read(weatherWidgetStoreProvider);
    _launches = store.launches.listen(_open);
    if (!_initialLaunchHandled) {
      _initialLaunchHandled = true;
      unawaited(store.initialLaunchUri().then(_open));
    }
  }

  void _open(Uri? uri) {
    if (uri?.host == 'weather' && mounted) context.pushWeather();
  }

  @override
  void dispose() {
    unawaited(_launches?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
