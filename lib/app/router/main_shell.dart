import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/images.dart';
import '../../features/notifications/providers/notifications_providers.dart';
import '../../features/weather_widget/widgets/widget_launch_handler.dart';
import 'app_navigation_bar.dart';

/// Bottom navigation (phones) / navigation rail (tablets) around the five
/// main tabs. Each tab keeps its own navigation stack.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _select(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fills the notifications inbox from app events while signed in.
    ref.watch(notificationGeneratorProvider);
    final l10n = context.l10n;
    final destinations = <AppNavDestination>[
      (
        label: l10n.navHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      (
        label: l10n.navDiagnose,
        icon: Icons.center_focus_weak,
        selectedIcon: Icons.center_focus_strong,
      ),
      (
        label: l10n.navChat,
        icon: Icons.chat_bubble_outline_rounded,
        selectedIcon: Icons.chat_bubble_rounded,
      ),
      (
        label: l10n.navCommunity,
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups_rounded,
      ),
      (
        label: l10n.navProfile,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];
    final width = MediaQuery.sizeOf(context).width;

    // Taps on the home screen widget open the weather screen.
    return WidgetLaunchHandler(
      child: width >= AppBreakpoints.medium
          ? Scaffold(
              body: SafeArea(
                child: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: shell.currentIndex,
                      onDestinationSelected: _select,
                      extended: width >= AppBreakpoints.expanded,
                      labelType: width >= AppBreakpoints.expanded
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      leading: const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: BrandMark(size: 44),
                      ),
                      destinations: [
                        for (final d in destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selectedIcon),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                    Expanded(child: shell),
                  ],
                ),
              ),
            )
          : Scaffold(
              body: shell,
              bottomNavigationBar: AppNavigationBar(
                destinations: destinations,
                selectedIndex: shell.currentIndex,
                onSelected: _select,
              ),
            ),
    );
  }
}
