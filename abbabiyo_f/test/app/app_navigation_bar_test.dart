import 'package:abbabiyo_f/app/router/app_navigation_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

const _destinations = <AppNavDestination>[
  (label: 'Mana', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
  (
    label: 'Qorannoo',
    icon: Icons.center_focus_weak,
    selectedIcon: Icons.center_focus_strong,
  ),
  (
    label: 'Profaayilii',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

void main() {
  testWidgets('shows every label, marks the selected tab and reports taps', (
    tester,
  ) async {
    final taps = <int>[];
    // A narrow phone, so long labels have to shrink to fit.
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpApp(
      tester,
      Scaffold(
        bottomNavigationBar: AppNavigationBar(
          destinations: _destinations,
          selectedIndex: 0,
          onSelected: taps.add,
        ),
      ),
    );

    for (final d in _destinations) {
      expect(find.text(d.label), findsOneWidget);
    }
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Mana')),
      isSemantics(isButton: true, isSelected: true, label: 'Mana'),
    );

    await tester.tap(find.text('Profaayilii'));
    await tester.pumpAndSettle();
    expect(taps, [2]);
    expect(tester.takeException(), isNull);
  });
}
