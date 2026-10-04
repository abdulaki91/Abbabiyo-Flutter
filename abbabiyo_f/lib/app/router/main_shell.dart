import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/notifications/providers/notifications_providers.dart';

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
    final destinations = [
      (l10n.navHome, Icons.home_outlined, Icons.home_rounded),
      (l10n.navDiagnose, Icons.center_focus_weak, Icons.center_focus_strong),
      (
        l10n.navChat,
        Icons.chat_bubble_outline_rounded,
        Icons.chat_bubble_rounded,
      ),
      (l10n.navCommunity, Icons.groups_outlined, Icons.groups_rounded),
      (l10n.navProfile, Icons.person_outline_rounded, Icons.person_rounded),
    ];
    final width = MediaQuery.sizeOf(context).width;

    if (width >= AppBreakpoints.medium) {
      return Scaffold(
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
                destinations: [
                  for (final (label, icon, selected) in destinations)
                    NavigationRailDestination(
                      icon: Icon(icon),
                      selectedIcon: Icon(selected),
                      label: Text(label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: shell),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _select,
        destinations: [
          for (final (label, icon, selected) in destinations)
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selected),
              label: label,
              tooltip: '',
            ),
        ],
      ),
    );
  }
}
