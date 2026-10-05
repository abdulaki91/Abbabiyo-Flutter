import 'dart:async';

import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/farms/providers/farms_providers.dart';
import 'package:abbabiyo_f/features/home/data/recommendations_repository.dart';
import 'package:abbabiyo_f/features/home/models/farm_recommendations.dart';
import 'package:abbabiyo_f/features/home/widgets/recommendations_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/farms/fake_farms_repository.dart';
import '../../helpers/pump_app.dart';

/// Recommendations that arrive only when [response] completes.
final class _SlowRecommendations implements RecommendationsRepository {
  final response = Completer<FarmRecommendations>();

  @override
  Future<FarmRecommendations> fetch({
    required int farmerId,
    required int farmId,
    required String languageCode,
  }) => response.future;
}

void main() {
  testWidgets('adding the first farm shows loading, then the tips', (
    tester,
  ) async {
    final recommendations = _SlowRecommendations();
    await pumpApp(
      tester,
      const Scaffold(
        body: SingleChildScrollView(child: RecommendationsSection()),
      ),
      repositories: fakeRepositoryOverrides(
        farms: FakeFarmsRepository(const []),
        recommendations: recommendations,
      ),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.homeRecommendationsNoFarm), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(RecommendationsSection)),
    );
    await container
        .read(farmsProvider.notifier)
        .add(name: 'River plot', lat: 8.5, lon: 39.2);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The AI request is still running: no stale "add a farm" prompt.
    expect(find.text(enL10n.homeRecommendationsNoFarm), findsNothing);

    recommendations.response.complete(
      const FarmRecommendations(tips: ['Harvest maize on dry days.']),
    );
    await tester.pumpAndSettle();
    expect(find.text('Harvest maize on dry days.'), findsOneWidget);
  });
}
