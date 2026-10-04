import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'state_views.dart';

/// Temporary body for screens that are not implemented yet.
class FeaturePlaceholder extends StatelessWidget {
  const FeaturePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyView(
        icon: Icons.construction_rounded,
        title: context.l10n.commonComingSoon,
      ),
    );
  }
}
