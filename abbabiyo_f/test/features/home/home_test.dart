import 'package:abbabiyo_f/features/auth/data/mock/auth_mock_data.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/home/models/farm_recommendations.dart';
import 'package:abbabiyo_f/features/home/screens/home_screen.dart';
import 'package:abbabiyo_f/core/utils/ethiopian_calendar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FarmRecommendations', () {
    test('extracts list items and drops the intro line', () {
      final tips = FarmRecommendations.parseTips(
        'Here are 5 recommendations:\n'
        '1. **Plant early** with the rains.\n'
        '2. Weed teff in the first weeks.\n'
        '- Store grain dry.',
      );
      expect(tips, [
        'Plant early with the rains.',
        'Weed teff in the first weeks.',
        'Store grain dry.',
      ]);
    });

    test('falls back to plain lines', () {
      expect(FarmRecommendations.parseTips('Plant now.\n\nIrrigate weekly.'), [
        'Plant now.',
        'Irrigate weekly.',
      ]);
    });

    test('parses the backend season text', () {
      final r = FarmRecommendations.fromJson({
        'season': 'Kiremt (main rainy season)',
        'recommendations': '1. A\n2. B',
      });
      expect(r.season, EthiopianSeason.kiremt);
      expect(r.tips, ['A', 'B']);
    });
  });

  testWidgets('home dashboard shows greeting, weather and advice', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await pumpApp(
      tester,
      const HomeScreen(),
      overrides: [
        currentUserProvider.overrideWithValue(AuthMockData.demoUser),
        currentUserIdProvider.overrideWithValue(AuthMockData.demoUser.id),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Chaltu'), findsOneWidget);
    expect(find.text(enL10n.homeQuickActions), findsOneWidget);
    // Active farm from the mock farms.
    expect(find.text('Teff field, Bishoftu'), findsOneWidget);
    await tester.scrollUntilVisible(find.text(enL10n.homeRecommendations), 300);
    expect(find.textContaining('Heavy rain is expected'), findsOneWidget);
  });
}
