import 'package:abbabiyo_f/core/network/api_client.dart';
import 'package:abbabiyo_f/core/storage/session_store.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/farms/data/farms_api_repository.dart';
import 'package:abbabiyo_f/features/farms/data/farms_mock_repository.dart';
import 'package:abbabiyo_f/features/farms/models/farm_location.dart';
import 'package:abbabiyo_f/features/farms/providers/farms_providers.dart';
import 'package:abbabiyo_f/features/farms/screens/farms_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

void main() {
  test('FarmLocation parses numeric and string coordinates', () {
    final fromList = FarmLocation.fromJson({
      'id': 5,
      'userId': 1,
      'name': 'Main farm',
      'lat': 8.54,
      'lon': 39.27,
      'createdAt': '2025-03-01T10:00:00.000Z',
    });
    final fromProfile = FarmLocation.fromJson({
      'id': 3,
      'name': 'Main farm',
      'lat': '8.54000000',
      'lon': '39.27000000',
    });
    expect(fromList.lat, 8.54);
    expect(fromProfile.lon, 39.27);
    expect(fromProfile.userId, isNull);
  });

  test('ApiFarmsRepository uses the backend paths and parses lists', () async {
    final farm = {
      'id': 7,
      'userId': 1,
      'name': 'Teff',
      'lat': 8.7,
      'lon': 38.9,
    };
    final adapter = FakeHttpAdapter({
      'GET /farm-locations/1': FakeResponse.ok({
        'farmLocations': [farm],
      }),
      'POST /farm-locations': FakeResponse.ok({
        'farmLocation': farm,
        'farmLocations': [farm],
      }),
      'DELETE /farm-locations/1/7': FakeResponse.ok({
        'farmLocations': <Object>[],
      }),
    });
    final repository = ApiFarmsRepository(
      ApiClient(dio: fakeDio(adapter), tokens: TokenHolder()),
    );

    expect((await repository.fetchFarms(1)).single.name, 'Teff');
    await repository.addFarm(userId: 1, name: 'Teff', lat: 8.7, lon: 38.9);
    expect(adapter.requests.last.data, {
      'userId': 1,
      'name': 'Teff',
      'lat': 8.7,
      'lon': 38.9,
    });
    expect(await repository.deleteFarm(userId: 1, farmId: 7), isEmpty);
  });

  test('adding the first farm makes it the active farm', () async {
    final container = ProviderContainer(
      overrides: [
        ...baseOverrides(),
        currentUserIdProvider.overrideWithValue(1),
        farmsRepositoryProvider.overrideWithValue(
          MockFarmsRepository(const []),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(await container.read(farmsProvider.future), isEmpty);
    final farm = await container
        .read(farmsProvider.notifier)
        .add(name: 'River plot', lat: 8.5, lon: 39.2);

    expect(container.read(selectedFarmIdProvider), farm.id);
    expect(
      (await container.read(selectedFarmProvider.future))?.name,
      'River plot',
    );
  });

  testWidgets('farms screen lists farms and the active badge', (tester) async {
    await pumpApp(
      tester,
      const FarmsScreen(),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();

    expect(find.text('Maize farm, Adama'), findsOneWidget);
    expect(find.text('Teff field, Bishoftu'), findsOneWidget);
    expect(find.text(enL10n.farmsActiveBadge), findsOneWidget);
  });

  testWidgets('farms screen shows the empty state', (tester) async {
    await pumpApp(
      tester,
      const FarmsScreen(),
      overrides: [
        currentUserIdProvider.overrideWithValue(1),
        farmsRepositoryProvider.overrideWithValue(
          MockFarmsRepository(const []),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.farmsEmptyTitle), findsOneWidget);
  });
}
