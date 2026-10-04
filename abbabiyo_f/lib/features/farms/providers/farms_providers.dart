import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/key_value_store.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/farms_api_repository.dart';
import '../data/farms_mock_repository.dart';
import '../data/farms_repository.dart';
import '../data/location_service.dart';
import '../models/farm_location.dart';

final farmsRepositoryProvider = Provider<FarmsRepository>((ref) {
  return ref.watch(appConfigProvider).useMockData
      ? MockFarmsRepository()
      : ApiFarmsRepository(ref.watch(apiClientProvider));
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return ref.watch(appConfigProvider).useMockData
      ? const MockLocationService()
      : const GeolocatorLocationService();
});

/// The signed-in user's farms (newest first).
final class FarmsNotifier extends AsyncNotifier<List<FarmLocation>> {
  FarmsRepository get _repository => ref.read(farmsRepositoryProvider);

  int? get _userId => ref.read(currentUserIdProvider);

  @override
  Future<List<FarmLocation>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];
    return ref.watch(farmsRepositoryProvider).fetchFarms(userId);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future.catchError((_) => const <FarmLocation>[]);
  }

  /// Adds a farm and returns it. Becomes the active farm when it is the
  /// first one.
  Future<FarmLocation> add({
    required String name,
    required double lat,
    required double lon,
  }) async {
    final previousIds = {...?state.value?.map((f) => f.id)};
    final farms = await _repository.addFarm(
      userId: _requireUser(),
      name: name,
      lat: lat,
      lon: lon,
    );
    final added = farms.firstWhere(
      (f) => !previousIds.contains(f.id),
      orElse: () => farms.first,
    );
    if (!ref.mounted) return added;
    state = AsyncData(farms);
    if (previousIds.isEmpty) {
      await ref.read(selectedFarmIdProvider.notifier).select(added.id);
    }
    return added;
  }

  Future<void> edit({
    required int farmId,
    required String name,
    required double lat,
    required double lon,
  }) async {
    final farms = await _repository.updateFarm(
      userId: _requireUser(),
      farmId: farmId,
      name: name,
      lat: lat,
      lon: lon,
    );
    if (ref.mounted) state = AsyncData(farms);
  }

  Future<void> remove(int farmId) async {
    final farms = await _repository.deleteFarm(
      userId: _requireUser(),
      farmId: farmId,
    );
    if (ref.mounted) state = AsyncData(farms);
  }

  int _requireUser() {
    final id = _userId;
    if (id == null) throw StateError('No signed-in user');
    return id;
  }
}

final farmsProvider = AsyncNotifierProvider<FarmsNotifier, List<FarmLocation>>(
  FarmsNotifier.new,
);

/// Id of the farm the user chose as active (persisted per user).
final class SelectedFarmIdNotifier extends Notifier<int?> {
  String? get _key {
    final userId = ref.read(currentUserIdProvider);
    return userId == null
        ? null
        : StorageKeys.forUser(StorageKeys.selectedFarmId, userId);
  }

  @override
  int? build() {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return null;
    return ref
        .watch(keyValueStoreProvider)
        .getInt(StorageKeys.forUser(StorageKeys.selectedFarmId, userId));
  }

  Future<void> select(int farmId) async {
    state = farmId;
    final key = _key;
    if (key != null) await ref.read(keyValueStoreProvider).setInt(key, farmId);
  }
}

final selectedFarmIdProvider = NotifierProvider<SelectedFarmIdNotifier, int?>(
  SelectedFarmIdNotifier.new,
);

/// The active farm: the selected one, else the newest, else null when the
/// user has no farms. Used by weather, recommendations and the dashboard.
final selectedFarmProvider = FutureProvider<FarmLocation?>((ref) async {
  final farms = await ref.watch(farmsProvider.future);
  if (farms.isEmpty) return null;
  final selectedId = ref.watch(selectedFarmIdProvider);
  for (final farm in farms) {
    if (farm.id == selectedId) return farm;
  }
  return farms.first;
});

/// A single farm by id (for the edit form).
final farmByIdProvider = Provider.family<AsyncValue<FarmLocation?>, int>((
  ref,
  id,
) {
  return ref.watch(farmsProvider).whenData((farms) {
    for (final farm in farms) {
      if (farm.id == id) return farm;
    }
    return null;
  });
});
